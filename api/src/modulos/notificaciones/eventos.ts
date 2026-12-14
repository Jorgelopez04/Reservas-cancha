import type {
  Contacto,
  DeudaEnEvento,
  ReservaEnEvento,
} from '../../comun/avisos/contrato.js';
import type { TipoRecordatorio } from './esquema.js';

/**
 * Mensajes internos de notificaciones: los recordatorios que la tarea de
 * cada minuto deja en el outbox para que un handler envíe el correo. Los
 * eventos que llegan del núcleo están en `comun/avisos/contrato.ts`.
 */
export const TEMAS_RECORDATORIO = {
  pago: 'reserva.recordatorio_pago',
  turno: 'reserva.recordatorio_turno',
  deuda: 'deuda.recordatorio',
} as const satisfies Record<TipoRecordatorio, string>;

/** Lo que guarda un recordatorio y lleva su mensaje. */
export type DatosRecordatorio =
  | { tipo: 'pago' | 'turno'; reserva: ReservaEnEvento }
  | { tipo: 'deuda'; deuda: DeudaEnEvento };

export type MensajeRecordatorio = DatosRecordatorio & {
  referenciaId: string;
  cliente: Contacto;
};
