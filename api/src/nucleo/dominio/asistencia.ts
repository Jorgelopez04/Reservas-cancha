import type { EstadoReserva } from '../../database/esquema.js';
import { ReglaIncumplida } from './errores.js';
import type { Intervalo } from './reglas-de-negocio.js';

export interface ReservaAMarcar extends Intervalo {
  estado: EstadoReserva;
}

/**
 * Valida que la asistencia se pueda marcar `ahora`. Lanza `ReglaIncumplida`.
 *
 * - Solo en reservas pagadas (`confirmada`), o ya marcadas: dentro de la
 *   ventana se puede corregir.
 * - La ventana es el turno: desde el inicio hasta el fin. Cuando termina,
 *   lo no marcado queda como `asistio`.
 * - "Llegó" se marca desde el inicio; "no llegó", solo cuando pasó la
 *   tolerancia de llegada.
 */
export function validarMarcaDeAsistencia(
  reserva: ReservaAMarcar,
  asistio: boolean,
  ahora: Date,
  toleranciaMs: number,
): void {
  if (!['confirmada', 'asistio', 'no_asistio'].includes(reserva.estado)) {
    throw new ReglaIncumplida(
      'no_marcable',
      'Solo se marca la asistencia de una reserva pagada',
    );
  }
  if (ahora < reserva.inicio) {
    throw new ReglaIncumplida(
      'turno_no_empieza',
      'La asistencia se marca cuando empieza el turno',
    );
  }
  if (ahora >= reserva.fin) {
    throw new ReglaIncumplida(
      'turno_terminado',
      'El turno ya terminó: la asistencia ya no se puede cambiar',
    );
  }
  const minutos = Math.round(toleranciaMs / 60_000);
  if (!asistio && ahora.getTime() < reserva.inicio.getTime() + toleranciaMs) {
    throw new ReglaIncumplida(
      'tolerancia',
      `El cliente tiene ${minutos} minutos de tolerancia para llegar`,
    );
  }
}

/** Qué puede marcar el coordinador `ahora` en una reserva. */
export function marcasPosibles(
  reserva: ReservaAMarcar,
  ahora: Date,
  toleranciaMs: number,
) {
  const puede = (asistio: boolean) => {
    try {
      validarMarcaDeAsistencia(reserva, asistio, ahora, toleranciaMs);
      return true;
    } catch {
      return false;
    }
  };
  return { llego: puede(true), noLlego: puede(false) };
}
