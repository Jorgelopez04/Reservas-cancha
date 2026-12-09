import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, eq, gt, inArray, isNull, lte, sql, type SQL } from 'drizzle-orm';
import { alias, pgSchema, text, uuid } from 'drizzle-orm/pg-core';
import type { BaseDeDatos, Transaccion } from '../../database/base-de-datos.js';
import {
  deudas,
  pagos,
  perfiles,
  recursos,
  reportesDano,
  reservas,
  sedes,
  tiposRecurso,
} from '../../database/esquema.js';

/** `auth.users` de Supabase: de aquí sale el correo del cliente. */
const usuariosAuth = pgSchema('auth').table('users', {
  id: uuid('id').primaryKey(),
  email: text('email'),
});

const cobro = alias(pagos, 'cobro');

/** Anticipación de cada recordatorio. */
export const AVISO_PAGO_MS = 15 * 60 * 1000;
export const AVISO_TURNO_MS = 2 * 60 * 60 * 1000;
export const AVISO_DEUDA_MS = 24 * 60 * 60 * 1000;

export interface RecordatoriosTomados {
  pagos: string[];
  turnos: string[];
  deudas: string[];
}

/** Lecturas para armar los correos y las marcas de los recordatorios. */
@Injectable()
export class NotificacionesRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  enTransaccion<T>(trabajo: (tx: Transaccion) => Promise<T>): Promise<T> {
    return this.db.transaction(trabajo);
  }

  async reserva(id: string) {
    const [fila] = await this.db
      .select({
        estado: reservas.estado,
        inicio: reservas.inicio,
        fin: reservas.fin,
        total: reservas.precioTotal,
        pagoVenceEn: reservas.pagoVenceEn,
        motivoCancelacion: reservas.motivoCancelacion,
        cancha: recursos.nombre,
        deporte: tiposRecurso.nombre,
        zona: sedes.zonaHoraria,
        nombre: perfiles.nombre,
        email: usuariosAuth.email,
      })
      .from(reservas)
      .innerJoin(recursos, eq(recursos.id, reservas.recursoId))
      .innerJoin(tiposRecurso, eq(tiposRecurso.id, recursos.tipoRecursoId))
      .innerJoin(sedes, eq(sedes.id, recursos.sedeId))
      .innerJoin(perfiles, eq(perfiles.id, reservas.clienteId))
      .leftJoin(usuariosAuth, eq(usuariosAuth.id, reservas.clienteId))
      .where(eq(reservas.id, id));
    return fila ?? null;
  }

  async deuda(id: string) {
    const [fila] = await this.db
      .select({
        monto: deudas.monto,
        multa: deudas.multa,
        venceEn: deudas.venceEn,
        pagadaEn: deudas.pagadaEn,
        multaAplicadaEn: deudas.multaAplicadaEn,
        descripcion: reportesDano.descripcion,
        cancha: recursos.nombre,
        zona: sedes.zonaHoraria,
        nombre: perfiles.nombre,
        email: usuariosAuth.email,
      })
      .from(deudas)
      .innerJoin(reportesDano, eq(reportesDano.id, deudas.reporteDanoId))
      .innerJoin(reservas, eq(reservas.id, reportesDano.reservaId))
      .innerJoin(recursos, eq(recursos.id, reservas.recursoId))
      .innerJoin(sedes, eq(sedes.id, recursos.sedeId))
      .innerJoin(perfiles, eq(perfiles.id, deudas.clienteId))
      .leftJoin(usuariosAuth, eq(usuariosAuth.id, deudas.clienteId))
      .where(eq(deudas.id, id));
    return fila ?? null;
  }

  /** El reembolso, lo que devuelve (reserva o deuda) y a quién. */
  async reembolso(id: string) {
    const clienteId = sql`coalesce(${reservas.clienteId}, ${deudas.clienteId})`;
    const [fila] = await this.db
      .select({
        monto: pagos.monto,
        estado: pagos.estado,
        inicio: reservas.inicio,
        cancha: recursos.nombre,
        zona: sedes.zonaHoraria,
        esDeuda: sql<boolean>`${cobro.deudaId} is not null`,
        nombre: perfiles.nombre,
        email: usuariosAuth.email,
      })
      .from(pagos)
      .innerJoin(cobro, eq(cobro.id, pagos.pagoOriginalId))
      .leftJoin(reservas, eq(reservas.id, cobro.reservaId))
      .leftJoin(deudas, eq(deudas.id, cobro.deudaId))
      .leftJoin(recursos, eq(recursos.id, reservas.recursoId))
      .leftJoin(sedes, eq(sedes.id, recursos.sedeId))
      .innerJoin(perfiles, eq(perfiles.id, clienteId))
      .leftJoin(usuariosAuth, eq(usuariosAuth.id, clienteId))
      .where(and(eq(pagos.id, id), eq(pagos.tipo, 'reembolso')));
    return fila ?? null;
  }

  /**
   * Marca los recordatorios que tocan y devuelve sus ids, dentro de la
   * transacción donde se encolan los correos. `skip locked`: lo que otra
   * transacción tiene tomado (un pago, una cancelación) queda para la
   * siguiente pasada, y dos instancias nunca toman el mismo recordatorio.
   *
   * Un recordatorio solo sale si hubo tiempo de avisar: una reserva hecha
   * 10 minutos antes de vencer no recibe "vence en 15 minutos".
   */
  async tomarRecordatorios(
    tx: Transaccion,
    ahora: Date,
  ): Promise<RecordatoriosTomados> {
    const en = (ms: number) => new Date(ahora.getTime() + ms);

    const porPagar = and(
      eq(reservas.estado, 'pendiente_pago'),
      isNull(reservas.recordatorioPagoEn),
      gt(reservas.pagoVenceEn, ahora),
      lte(reservas.pagoVenceEn, en(AVISO_PAGO_MS)),
      sql`${reservas.creadoEn} < ${reservas.pagoVenceEn} - ${AVISO_PAGO_MS} * interval '1 millisecond'`,
    )!;
    const porJugar = and(
      eq(reservas.estado, 'confirmada'),
      isNull(reservas.recordatorioTurnoEn),
      gt(reservas.inicio, ahora),
      lte(reservas.inicio, en(AVISO_TURNO_MS)),
      sql`${reservas.creadoEn} < ${reservas.inicio} - ${AVISO_TURNO_MS} * interval '1 millisecond'`,
    )!;
    const porVencer = and(
      isNull(deudas.pagadaEn),
      isNull(deudas.multaAplicadaEn),
      isNull(deudas.recordatorioEn),
      gt(deudas.venceEn, ahora),
      lte(deudas.venceEn, en(AVISO_DEUDA_MS)),
    )!;

    const reservasPor = (condicion: SQL) =>
      tx
        .select({ id: reservas.id })
        .from(reservas)
        .where(condicion)
        .for('update', { skipLocked: true });

    const pagosTomados = await tx
      .update(reservas)
      .set({ recordatorioPagoEn: ahora })
      .where(and(inArray(reservas.id, reservasPor(porPagar)), porPagar))
      .returning({ id: reservas.id });
    const turnos = await tx
      .update(reservas)
      .set({ recordatorioTurnoEn: ahora })
      .where(and(inArray(reservas.id, reservasPor(porJugar)), porJugar))
      .returning({ id: reservas.id });
    const deudasTomadas = await tx
      .update(deudas)
      .set({ recordatorioEn: ahora })
      .where(
        and(
          inArray(
            deudas.id,
            tx
              .select({ id: deudas.id })
              .from(deudas)
              .where(porVencer)
              .for('update', { skipLocked: true }),
          ),
          porVencer,
        ),
      )
      .returning({ id: deudas.id });
    const ids = (filas: { id: string }[]) => filas.map((f) => f.id);
    return {
      pagos: ids(pagosTomados),
      turnos: ids(turnos),
      deudas: ids(deudasTomadas),
    };
  }
}
