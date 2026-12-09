import type {
  EstadoPago,
  EstadoReserva,
  MotivoReembolso,
} from '../../database/esquema.js';
import type { EstadoTransaccion } from './pasarela.js';

/** Estado del pago según el de la transacción; null si sigue en curso. */
export function estadoDePago(estado: EstadoTransaccion): EstadoPago | null {
  switch (estado) {
    case 'APPROVED':
      return 'aprobado';
    case 'DECLINED':
    case 'ERROR':
      return 'rechazado';
    case 'VOIDED':
      return 'anulado';
    case 'PENDING':
      return null;
  }
}

export interface ReservaAPagar {
  estado: EstadoReserva;
  inicio: Date;
  recursoActivo: boolean;
}

export type Decision =
  { accion: 'confirmar' } | { accion: 'reembolsar'; motivo: MotivoReembolso };

/**
 * Qué hacer con la reserva cuando su pago queda aprobado.
 *
 * Una pendiente cuyo plazo venció, o ya marcada como expirada, se intenta
 * confirmar igual (pago tardío): si nadie tomó el turno, el cliente lo
 * conserva. Si otro lo tomó, la restricción EXCLUDE lo impide y el pago
 * pasa a reembolso con motivo `turno_ocupado`; eso lo decide la base de
 * datos, no esta función.
 */
export function decidirConfirmacion(
  reserva: ReservaAPagar,
  ahora: Date,
): Decision {
  if (['confirmada', 'asistio', 'no_asistio'].includes(reserva.estado)) {
    return { accion: 'reembolsar', motivo: 'ya_pagada' };
  }
  if (reserva.estado === 'cancelada') {
    return { accion: 'reembolsar', motivo: 'reserva_no_pagable' };
  }
  // Un turno que ya empezó no se puede usar, y una cancha desactivada no
  // recibe reservas.
  if (reserva.inicio <= ahora || !reserva.recursoActivo) {
    return { accion: 'reembolsar', motivo: 'reserva_no_pagable' };
  }
  return { accion: 'confirmar' };
}
