import type { EstadoReserva, MotivoReembolso } from '../../database/esquema.js';
import { ReglaIncumplida } from '../../nucleo/dominio/errores.js';

const HORA_MS = 60 * 60 * 1000;

/** Hasta cuánto después del fin del turno se puede reportar un daño. */
export const PLAZO_REPORTE_DANO_MS = 24 * HORA_MS;
/** Plazo para pagar una deuda antes de la multa. */
export const PLAZO_DEUDA_MS = 72 * HORA_MS;
/** Multa sobre el valor del daño cuando la deuda vence. */
export const PORCENTAJE_MULTA = 20;

/** Fotos de evidencia: cuántas, de qué tipo y de qué tamaño. */
export const MAXIMO_FOTOS = 5;
export const TAMANO_MAXIMO_FOTO = 5 * 1024 * 1024;
export const TIPOS_FOTO = ['image/jpeg', 'image/png', 'image/webp'] as const;
export type TipoFoto = (typeof TIPOS_FOTO)[number];
/** Cuánto dura una URL firmada para subir o ver una foto. */
export const VIGENCIA_URL_FOTO = '10m';
/**
 * Una foto pendiente que nadie confirma en este tiempo se borra. Es más que
 * las 2 horas que dura una URL de subida de Supabase: después nadie puede
 * subirla y dejar un archivo huérfano.
 */
export const LIMPIEZA_FOTOS_MS = 3 * 60 * 60 * 1000;

export function multaDe(monto: number): number {
  return Math.max(1, Math.round((monto * PORCENTAJE_MULTA) / 100));
}

export interface ReservaAReportar {
  estado: EstadoReserva;
  fin: Date;
}

/**
 * Un daño se reporta cuando termina el turno, para no confundirlo con el
 * del cliente siguiente, y hasta 24 horas después. Solo en reservas en las
 * que el cliente llegó: una confirmada cuyo turno terminó cuenta como
 * `asistio` (la tarea aún no la marcó).
 */
export function validarReporteDeDano(
  reserva: ReservaAReportar,
  ahora: Date,
): void {
  if (reserva.estado === 'no_asistio') {
    throw new ReglaIncumplida(
      'no_asistio',
      'El cliente no llegó: no se le puede cobrar un daño',
    );
  }
  if (!['asistio', 'confirmada'].includes(reserva.estado)) {
    throw new ReglaIncumplida(
      'no_reportable',
      `No se reportan daños de una reserva ${reserva.estado}`,
    );
  }
  if (ahora < reserva.fin) {
    throw new ReglaIncumplida(
      'turno_en_curso',
      'El daño se reporta cuando termina el turno',
    );
  }
  if (ahora.getTime() >= reserva.fin.getTime() + PLAZO_REPORTE_DANO_MS) {
    throw new ReglaIncumplida(
      'plazo_vencido',
      'Pasaron más de 24 horas desde el fin del turno',
    );
  }
}

export interface DeudaACobrar {
  monto: number;
  multa: number;
  venceEn: Date;
  pagadaEn: Date | null;
}

export type EstadoDeuda = 'pendiente' | 'vencida' | 'pagada';

export function estadoDeDeuda(deuda: DeudaACobrar, ahora: Date): EstadoDeuda {
  if (deuda.pagadaEn) return 'pagada';
  return deuda.venceEn <= ahora ? 'vencida' : 'pendiente';
}

export const totalDeDeuda = (deuda: DeudaACobrar) => deuda.monto + deuda.multa;

export type DecisionDeuda =
  | { accion: 'saldar'; quitarMulta: boolean }
  | { accion: 'reembolsar'; motivo: MotivoReembolso };

/**
 * Qué hacer con una deuda cuando se aprueba uno de sus cobros.
 *
 * - Ya pagada (en efectivo o con otro cobro): se reembolsa este.
 * - El cobro cubre el total: se salda.
 * - El cobro es menor porque la multa llegó mientras pagaba: si lo empezó
 *   antes del vencimiento, pagó a tiempo, así que se salda y se quita la
 *   multa. Si no, se reembolsa y debe pagar el total.
 */
export function decidirPagoDeDeuda(
  deuda: DeudaACobrar,
  cobro: { monto: number; creadoEn: Date },
): DecisionDeuda {
  if (deuda.pagadaEn)
    return { accion: 'reembolsar', motivo: 'deuda_ya_pagada' };
  if (cobro.monto >= totalDeDeuda(deuda)) {
    return { accion: 'saldar', quitarMulta: false };
  }
  if (cobro.monto >= deuda.monto && cobro.creadoEn < deuda.venceEn) {
    return { accion: 'saldar', quitarMulta: true };
  }
  return { accion: 'reembolsar', motivo: 'monto_desactualizado' };
}
