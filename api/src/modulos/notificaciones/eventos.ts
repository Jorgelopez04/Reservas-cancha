import type { Devolucion } from '../../nucleo/dominio/devoluciones.js';

export type { Devolucion };

/**
 * Hechos que generan un correo. Cada uno se guarda en el outbox dentro de
 * la transacción que lo produce, y un handler envía el correo después. El
 * payload lleva solo ids: el handler lee los datos frescos al enviar.
 */
export const TEMAS = {
  reservaConfirmada: 'reserva.confirmada',
  reservaCancelada: 'reserva.cancelada',
  recordatorioPago: 'reserva.recordatorio_pago',
  recordatorioTurno: 'reserva.recordatorio_turno',
  reembolsoTerminado: 'reembolso.terminado',
  deudaCreada: 'deuda.creada',
  recordatorioDeuda: 'deuda.recordatorio',
  multaAplicada: 'deuda.multa',
} as const;

export type Evento =
  | { tema: typeof TEMAS.reservaConfirmada; reservaId: string }
  | {
      tema: typeof TEMAS.reservaCancelada;
      reservaId: string;
      devolucion: Devolucion;
      porAdmin: boolean;
    }
  | { tema: typeof TEMAS.recordatorioPago; reservaId: string }
  | { tema: typeof TEMAS.recordatorioTurno; reservaId: string }
  | { tema: typeof TEMAS.reembolsoTerminado; reembolsoId: string }
  | { tema: typeof TEMAS.deudaCreada; deudaId: string }
  | { tema: typeof TEMAS.recordatorioDeuda; deudaId: string }
  | { tema: typeof TEMAS.multaAplicada; deudaId: string };

export type PayloadDe<T extends Evento['tema']> = Omit<
  Extract<Evento, { tema: T }>,
  'tema'
>;
