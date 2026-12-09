import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, asc, eq, gte, inArray, lt, lte } from 'drizzle-orm';
import { alias } from 'drizzle-orm/pg-core';
import type {
  BaseDeDatos,
  Ejecutor,
  Transaccion,
} from '../../database/base-de-datos.js';
import {
  type EstadoReserva,
  perfiles,
  recursos,
  reservas,
  tiposRecurso,
} from '../../database/esquema.js';

const marcadaPor = alias(perfiles, 'marcada_por');

@Injectable()
export class AsistenciaRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  enTransaccion<T>(trabajo: (tx: Transaccion) => Promise<T>): Promise<T> {
    return this.db.transaction(trabajo);
  }

  /** La reserva con el negocio de su cancha, bloqueada para marcarla. */
  async bloquearReserva(tx: Ejecutor, id: string) {
    const [reserva] = await tx
      .select({
        id: reservas.id,
        estado: reservas.estado,
        inicio: reservas.inicio,
        fin: reservas.fin,
        negocio: tiposRecurso.negocio,
      })
      .from(reservas)
      .innerJoin(recursos, eq(recursos.id, reservas.recursoId))
      .innerJoin(tiposRecurso, eq(tiposRecurso.id, recursos.tipoRecursoId))
      .where(eq(reservas.id, id))
      .for('update', { of: reservas });
    return reserva ?? null;
  }

  async marcar(
    tx: Ejecutor,
    id: string,
    cambios: { estado: EstadoReserva; porId: string; ahora: Date },
  ) {
    const [reserva] = await tx
      .update(reservas)
      .set({
        estado: cambios.estado,
        asistenciaMarcadaPor: cambios.porId,
        asistenciaMarcadaEn: cambios.ahora,
      })
      .where(eq(reservas.id, id))
      .returning({
        id: reservas.id,
        estado: reservas.estado,
        asistenciaMarcadaEn: reservas.asistenciaMarcadaEn,
      });
    return reserva;
  }

  /**
   * Las confirmadas cuyo turno terminó quedan como `asistio`, sin quién la
   * marcó. Es una sola sentencia: si el coordinador marca a la vez,
   * PostgreSQL vuelve a evaluar la condición sobre la fila ya marcada y la
   * salta.
   */
  async marcarTerminadas(ahora: Date, ejecutor: Ejecutor = this.db) {
    const filas = await ejecutor
      .update(reservas)
      .set({ estado: 'asistio', asistenciaMarcadaEn: ahora })
      .where(and(eq(reservas.estado, 'confirmada'), lte(reservas.fin, ahora)))
      .returning({ id: reservas.id });
    return filas.length;
  }

  /** Reservas que ocupan una cancha y empiezan entre `desde` y `hasta`. */
  agenda(desde: Date, hasta: Date) {
    return this.db
      .select({
        id: reservas.id,
        recursoId: recursos.id,
        recurso: recursos.nombre,
        negocio: tiposRecurso.negocio,
        inicio: reservas.inicio,
        fin: reservas.fin,
        estado: reservas.estado,
        pagoVenceEn: reservas.pagoVenceEn,
        clienteNombre: perfiles.nombre,
        clienteTelefono: perfiles.telefono,
        asistenciaMarcadaEn: reservas.asistenciaMarcadaEn,
        asistenciaMarcadaPor: marcadaPor.nombre,
      })
      .from(reservas)
      .innerJoin(recursos, eq(recursos.id, reservas.recursoId))
      .innerJoin(tiposRecurso, eq(tiposRecurso.id, recursos.tipoRecursoId))
      .innerJoin(perfiles, eq(perfiles.id, reservas.clienteId))
      .leftJoin(marcadaPor, eq(marcadaPor.id, reservas.asistenciaMarcadaPor))
      .where(
        and(
          gte(reservas.inicio, desde),
          lt(reservas.inicio, hasta),
          inArray(reservas.estado, [
            'pendiente_pago',
            'confirmada',
            'asistio',
            'no_asistio',
          ]),
        ),
      )
      .orderBy(asc(recursos.nombre), asc(reservas.inicio));
  }
}
