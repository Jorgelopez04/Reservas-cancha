export const ESTADOS_RESERVA = [
  'pendiente_pago',
  'confirmada',
  'cancelada',
  'expirada',
  'asistio',
  'no_asistio',
] as const;
export type EstadoReserva = (typeof ESTADOS_RESERVA)[number];
