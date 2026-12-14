import { and, eq, inArray, sql } from 'drizzle-orm';
import { alias, pgSchema, text, uuid } from 'drizzle-orm/pg-core';
import type {
  Contacto,
  DeudaEnEvento,
  ReservaEnEvento,
  ReservaReembolsada,
} from '../comun/avisos/contrato.js';
import type { Ejecutor } from './base-de-datos.js';
import {
  deudas,
  pagos,
  perfiles,
  recursos,
  reportesDano,
  reservas,
  sedes,
  tiposRecurso,
} from './esquema.js';

/**
 * Los datos que lleva cada evento para notificaciones, leídos dentro de la
 * transacción que produce el hecho: el evento cuenta lo que esa
 * transacción dejó escrito.
 */

/** `auth.users` de Supabase: de aquí sale el correo del cliente. */
const usuariosAuth = pgSchema('auth').table('users', {
  id: uuid('id').primaryKey(),
  email: text('email'),
});

const cobro = alias(pagos, 'cobro');
const iso = (fecha: Date) => fecha.toISOString();

export async function datosDeReserva(
  tx: Ejecutor,
  reservaId: string,
): Promise<{ cliente: Contacto; reserva: ReservaEnEvento }> {
  const [fila] = await tx
    .select({
      inicio: reservas.inicio,
      fin: reservas.fin,
      total: reservas.precioTotal,
      creadaEn: reservas.creadoEn,
      pagoVenceEn: reservas.pagoVenceEn,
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
    .where(eq(reservas.id, reservaId));
  if (!fila) throw new Error(`La reserva ${reservaId} no existe`);
  return {
    cliente: { nombre: fila.nombre, email: fila.email },
    reserva: {
      cancha: fila.cancha,
      deporte: fila.deporte,
      inicio: iso(fila.inicio),
      fin: iso(fila.fin),
      total: fila.total ?? 0,
      zona: fila.zona,
      creadaEn: iso(fila.creadaEn),
      pagoVenceEn: fila.pagoVenceEn && iso(fila.pagoVenceEn),
    },
  };
}

/** Varias deudas en una consulta (las multas se aplican en lote). */
export async function datosDeDeudas(
  tx: Ejecutor,
  deudaIds: string[],
): Promise<{ deudaId: string; cliente: Contacto; deuda: DeudaEnEvento }[]> {
  if (deudaIds.length === 0) return [];
  const filas = await tx
    .select({
      deudaId: deudas.id,
      monto: deudas.monto,
      multa: deudas.multa,
      venceEn: deudas.venceEn,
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
    .where(inArray(deudas.id, deudaIds));
  return filas.map((fila) => ({
    deudaId: fila.deudaId,
    cliente: { nombre: fila.nombre, email: fila.email },
    deuda: {
      descripcion: fila.descripcion,
      cancha: fila.cancha,
      monto: fila.monto,
      multa: fila.multa,
      venceEn: iso(fila.venceEn),
      zona: fila.zona,
    },
  }));
}

/** El reembolso, lo que devuelve (reserva o deuda) y a quién. */
export async function datosDeReembolso(
  tx: Ejecutor,
  reembolsoId: string,
): Promise<{
  cliente: Contacto;
  monto: number;
  estado: string;
  reserva: ReservaReembolsada | null;
  esDeuda: boolean;
}> {
  const clienteId = sql`coalesce(${reservas.clienteId}, ${deudas.clienteId})`;
  const [fila] = await tx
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
    .where(and(eq(pagos.id, reembolsoId), eq(pagos.tipo, 'reembolso')));
  if (!fila) throw new Error(`El reembolso ${reembolsoId} no existe`);
  return {
    cliente: { nombre: fila.nombre, email: fila.email },
    monto: fila.monto,
    estado: fila.estado,
    reserva:
      fila.inicio && fila.cancha && fila.zona
        ? { cancha: fila.cancha, inicio: iso(fila.inicio), zona: fila.zona }
        : null,
    esDeuda: fila.esDeuda,
  };
}
