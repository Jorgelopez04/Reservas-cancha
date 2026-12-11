import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, desc, eq, isNull, lte, sql } from 'drizzle-orm';
import type {
  BaseDeDatos,
  Ejecutor,
  Transaccion,
} from '../../database/base-de-datos.js';
import {
  deudas,
  pagos,
  perfiles,
  recursos,
  reportesDano,
  reservas,
} from '../../database/esquema.js';
import { PORCENTAJE_MULTA } from './reglas-deudas.js';

const columnasDeuda = {
  id: deudas.id,
  clienteId: deudas.clienteId,
  monto: deudas.monto,
  multa: deudas.multa,
  venceEn: deudas.venceEn,
  multaAplicadaEn: deudas.multaAplicadaEn,
  pagadaEn: deudas.pagadaEn,
  creadoEn: deudas.creadoEn,
  // El nombre del cliente lo necesita el admin al cobrar en efectivo.
  cliente: { id: perfiles.id, nombre: perfiles.nombre },
  reporte: { id: reportesDano.id, descripcion: reportesDano.descripcion },
  reserva: {
    id: reservas.id,
    inicio: reservas.inicio,
    recurso: recursos.nombre,
  },
};

export type DeudaConDetalle = Awaited<
  ReturnType<DeudasRepositorio['listar']>
>[number];

@Injectable()
export class DeudasRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  enTransaccion<T>(trabajo: (tx: Transaccion) => Promise<T>): Promise<T> {
    return this.db.transaction(trabajo);
  }

  private consulta() {
    return this.db
      .select(columnasDeuda)
      .from(deudas)
      .innerJoin(perfiles, eq(perfiles.id, deudas.clienteId))
      .innerJoin(reportesDano, eq(reportesDano.id, deudas.reporteDanoId))
      .innerJoin(reservas, eq(reservas.id, reportesDano.reservaId))
      .innerJoin(recursos, eq(recursos.id, reservas.recursoId))
      .$dynamic();
  }

  listar(filtro: { clienteId?: string } = {}) {
    return this.consulta()
      .where(
        filtro.clienteId ? eq(deudas.clienteId, filtro.clienteId) : undefined,
      )
      .orderBy(desc(deudas.creadoEn));
  }

  async buscar(id: string) {
    const [deuda] = await this.consulta().where(eq(deudas.id, id));
    return deuda ?? null;
  }

  async bloquear(tx: Ejecutor, id: string) {
    const [deuda] = await tx
      .select({
        id: deudas.id,
        monto: deudas.monto,
        multa: deudas.multa,
        venceEn: deudas.venceEn,
        pagadaEn: deudas.pagadaEn,
      })
      .from(deudas)
      .where(eq(deudas.id, id))
      .for('update');
    return deuda ?? null;
  }

  /**
   * Pago en efectivo en la sede: queda como un cobro aprobado con quién lo
   * registró, la deuda se salda y sus cobros pendientes en la pasarela se
   * anulan. Si uno de ellos se aprueba después, se reembolsa.
   */
  async registrarEfectivo(
    tx: Ejecutor,
    datos: { deudaId: string; monto: number; porId: string; ahora: Date },
  ) {
    await tx
      .update(pagos)
      .set({ estado: 'anulado' })
      .where(
        and(
          eq(pagos.deudaId, datos.deudaId),
          eq(pagos.tipo, 'cobro'),
          eq(pagos.estado, 'pendiente'),
        ),
      );
    await tx.insert(pagos).values({
      deudaId: datos.deudaId,
      tipo: 'cobro',
      monto: datos.monto,
      estado: 'aprobado',
      proveedor: 'efectivo',
      referencia: `E-${randomUUID()}`,
      registradoPor: datos.porId,
    });
    await tx
      .update(deudas)
      .set({ pagadaEn: datos.ahora })
      .where(eq(deudas.id, datos.deudaId));
  }

  /**
   * Suma la multa a las deudas vencidas sin pagar. Una sola sentencia,
   * idempotente: una deuda con multa ya no cumple la condición.
   */
  async aplicarMultas(tx: Ejecutor, ahora: Date): Promise<string[]> {
    const filas = await tx
      .update(deudas)
      .set({
        multa: sql`greatest(1, round(${deudas.monto} * ${PORCENTAJE_MULTA} / 100.0))::integer`,
        multaAplicadaEn: ahora,
      })
      .where(
        and(
          isNull(deudas.pagadaEn),
          isNull(deudas.multaAplicadaEn),
          lte(deudas.venceEn, ahora),
        ),
      )
      .returning({ id: deudas.id });
    return filas.map((f) => f.id);
  }
}
