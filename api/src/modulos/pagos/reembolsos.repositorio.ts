import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { alias } from 'drizzle-orm/pg-core';
import { and, asc, desc, eq, inArray, lte, sql } from 'drizzle-orm';
import type { BaseDeDatos, Transaccion } from '../../database/base-de-datos.js';
import { type EstadoPago, pagos } from '../../database/esquema.js';

const cobro = alias(pagos, 'cobro');

/** Un reembolso tomado por la tarea, con la transacción que devuelve. */
export interface ReembolsoEnCola {
  id: string;
  monto: number;
  referencia: string;
  intentos: number;
  idReembolsoProveedor: string | null;
  idTransaccionCobro: string | null;
}

@Injectable()
export class ReembolsosRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  /**
   * Toma hasta `limite` reembolsos listos y les corre `proximo_intento_en`
   * por `arriendoMs`: mientras esta instancia los procesa, otra no los
   * toma (`skip locked` + arriendo). Si esta instancia se cae, el
   * arriendo vence y otra los retoma.
   */
  async tomar(ahora: Date, limite: number, arriendoMs: number) {
    const listos = this.db
      .select({ id: pagos.id })
      .from(pagos)
      .where(
        and(
          eq(pagos.tipo, 'reembolso'),
          eq(pagos.estado, 'pendiente'),
          lte(pagos.proximoIntentoEn, ahora),
        ),
      )
      .orderBy(asc(pagos.proximoIntentoEn))
      .limit(limite)
      .for('update', { skipLocked: true });
    const tomados = await this.db
      .update(pagos)
      .set({ proximoIntentoEn: new Date(ahora.getTime() + arriendoMs) })
      .where(inArray(pagos.id, listos))
      .returning({ id: pagos.id });
    if (tomados.length === 0) return [];

    return this.db
      .select({
        id: pagos.id,
        monto: pagos.monto,
        referencia: pagos.referencia,
        intentos: pagos.intentos,
        idReembolsoProveedor: pagos.idTransaccionProveedor,
        idTransaccionCobro: cobro.idTransaccionProveedor,
      })
      .from(pagos)
      .innerJoin(cobro, eq(cobro.id, pagos.pagoOriginalId))
      .where(
        inArray(
          pagos.id,
          tomados.map((t) => t.id),
        ),
      ) as Promise<ReembolsoEnCola[]>;
  }

  /**
   * Guarda lo que respondió la pasarela. Solo cambia reembolsos que siguen
   * pendientes: un evento y la tarea pueden llegar a la vez sin pisarse.
   * `siCambio` corre en la misma transacción, solo si este llamado fue el
   * que cambió el reembolso (para encolar su correo una sola vez).
   */
  async actualizar(
    id: string,
    cambios: {
      estado: EstadoPago;
      idReembolsoProveedor?: string;
      proximoIntentoEn: Date | null;
      intentos?: number;
      ultimoError?: string | null;
    },
    siCambio?: (tx: Transaccion) => Promise<void>,
  ): Promise<boolean> {
    return this.db.transaction(async (tx) => {
      const cambio = await this.cambiar(tx, id, cambios);
      if (cambio && siCambio) await siCambio(tx);
      return cambio;
    });
  }

  private async cambiar(
    tx: Transaccion,
    id: string,
    cambios: Parameters<ReembolsosRepositorio['actualizar']>[1],
  ): Promise<boolean> {
    const filas = await tx
      .update(pagos)
      .set({
        estado: cambios.estado,
        proximoIntentoEn: cambios.proximoIntentoEn,
        ...(cambios.idReembolsoProveedor && {
          idTransaccionProveedor: cambios.idReembolsoProveedor,
        }),
        ...(cambios.intentos !== undefined && { intentos: cambios.intentos }),
        ...(cambios.ultimoError !== undefined && {
          ultimoError: cambios.ultimoError,
        }),
      })
      .where(
        and(
          eq(pagos.id, id),
          eq(pagos.tipo, 'reembolso'),
          eq(pagos.estado, 'pendiente'),
        ),
      )
      .returning({ id: pagos.id });
    return filas.length === 1;
  }

  /** El reembolso al que se refiere un evento: por su id o por nuestra referencia. */
  async buscarParaEvento(idProveedor: string, referencias: string[]) {
    const condiciones = [eq(pagos.idTransaccionProveedor, idProveedor)];
    if (referencias.length > 0) {
      condiciones.push(inArray(pagos.referencia, referencias));
    }
    const [fila] = await this.db
      .select({ id: pagos.id, estado: pagos.estado })
      .from(pagos)
      .where(
        and(
          eq(pagos.tipo, 'reembolso'),
          sql`(${sql.join(condiciones, sql` or `)})`,
        ),
      );
    return fila ?? null;
  }

  async listar(estado?: EstadoPago) {
    return this.db
      .select({
        id: pagos.id,
        reservaId: pagos.reservaId,
        monto: pagos.monto,
        estado: pagos.estado,
        referencia: pagos.referencia,
        motivo: cobro.motivoReembolso,
        intentos: pagos.intentos,
        ultimoError: pagos.ultimoError,
        proximoIntentoEn: pagos.proximoIntentoEn,
        creadoEn: pagos.creadoEn,
      })
      .from(pagos)
      .innerJoin(cobro, eq(cobro.id, pagos.pagoOriginalId))
      .where(
        and(
          eq(pagos.tipo, 'reembolso'),
          estado ? eq(pagos.estado, estado) : undefined,
        ),
      )
      .orderBy(desc(pagos.creadoEn));
  }

  async estadoDe(id: string): Promise<EstadoPago | null> {
    const [fila] = await this.db
      .select({ estado: pagos.estado })
      .from(pagos)
      .where(and(eq(pagos.id, id), eq(pagos.tipo, 'reembolso')));
    return fila?.estado ?? null;
  }

  /**
   * Vuelve a poner en cola un reembolso rechazado. Se borra el id del
   * reembolso anterior: la pasarela creará uno nuevo.
   */
  async reintentar(id: string, ahora: Date): Promise<boolean> {
    const filas = await this.db
      .update(pagos)
      .set({
        estado: 'pendiente',
        intentos: 0,
        ultimoError: null,
        idTransaccionProveedor: null,
        proximoIntentoEn: ahora,
      })
      .where(
        and(
          eq(pagos.id, id),
          eq(pagos.tipo, 'reembolso'),
          eq(pagos.estado, 'rechazado'),
        ),
      )
      .returning({ id: pagos.id });
    return filas.length === 1;
  }
}
