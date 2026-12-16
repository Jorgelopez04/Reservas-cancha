import type { Devolucion } from '../../nucleo/dominio/devoluciones.js';

export type { Devolucion };

/**
 * Contrato de los eventos que el núcleo publica para notificaciones. Viajan
 * como webhooks firmados (Standard Webhooks) al servicio de notificaciones,
 * que corre en su propio proceso. Cada
 * evento lleva los datos del momento en que ocurrió, no solo ids: quien lo
 * recibe no necesita leer las tablas del núcleo, y por eso notificaciones
 * se puede separar como servicio. Las fechas van como texto ISO 8601, que
 * es como viajan en JSON.
 *
 * Es un contrato publicado: cambiar la forma de un evento obliga a que el
 * que lo produce y el que lo consume se actualicen juntos. Agregar un campo
 * opcional no rompe a nadie.
 */
export const TEMAS = {
  reservaCreada: 'reserva.creada',
  reservaConfirmada: 'reserva.confirmada',
  reservaCancelada: 'reserva.cancelada',
  reembolsoTerminado: 'reembolso.terminado',
  deudaCreada: 'deuda.creada',
  multaAplicada: 'deuda.multa',
  deudaPagada: 'deuda.pagada',
} as const;

/** A quién avisar. Sin correo (una cuenta rara de Auth), no se envía. */
export interface Contacto {
  nombre: string;
  email: string | null;
}

/** Una reserva vista desde fuera del núcleo. */
export interface ReservaEnEvento {
  cancha: string;
  deporte: string;
  inicio: string;
  fin: string;
  total: number;
  /** Zona horaria de la sede, para mostrar las horas. */
  zona: string;
  creadaEn: string;
  pagoVenceEn: string | null;
}

/** Una deuda vista desde fuera del núcleo. */
export interface DeudaEnEvento {
  descripcion: string;
  cancha: string;
  monto: number;
  multa: number;
  venceEn: string;
  zona: string;
}

/** La reserva que se devolvió, si el reembolso fue de una reserva. */
export interface ReservaReembolsada {
  cancha: string;
  inicio: string;
  zona: string;
}

export type Evento =
  | {
      tema: typeof TEMAS.reservaCreada;
      reservaId: string;
      cliente: Contacto;
      reserva: ReservaEnEvento;
    }
  | {
      tema: typeof TEMAS.reservaConfirmada;
      reservaId: string;
      cliente: Contacto;
      reserva: ReservaEnEvento;
    }
  | {
      tema: typeof TEMAS.reservaCancelada;
      reservaId: string;
      cliente: Contacto;
      reserva: ReservaEnEvento;
      devolucion: Devolucion;
      /** Solo cuando cancela el administrador. */
      motivo: string | null;
    }
  | {
      tema: typeof TEMAS.reembolsoTerminado;
      reembolsoId: string;
      cliente: Contacto;
      monto: number;
      aprobado: boolean;
      reserva: ReservaReembolsada | null;
      esDeuda: boolean;
    }
  | {
      tema: typeof TEMAS.deudaCreada;
      deudaId: string;
      cliente: Contacto;
      deuda: DeudaEnEvento;
    }
  | {
      tema: typeof TEMAS.multaAplicada;
      deudaId: string;
      cliente: Contacto;
      deuda: DeudaEnEvento;
    }
  | { tema: typeof TEMAS.deudaPagada; deudaId: string };

export type PayloadDe<T extends Evento['tema']> = Omit<
  Extract<Evento, { tema: T }>,
  'tema'
>;

/** Todos los tipos de evento del contrato. */
export const TIPOS_DE_EVENTO: readonly Evento['tema'][] = Object.values(TEMAS);

export function esTipoDeEvento(tipo: unknown): tipo is Evento['tema'] {
  return TIPOS_DE_EVENTO.includes(tipo as Evento['tema']);
}

/**
 * La reserva, deuda o reembolso del evento. Notificaciones lo usa como
 * clave del outbox: los eventos de una misma reserva se procesan en orden.
 */
export function claveDe(payload: object): string | null {
  const { reservaId, deudaId, reembolsoId } = payload as Record<
    string,
    unknown
  >;
  const id = reservaId ?? deudaId ?? reembolsoId;
  return typeof id === 'string' ? id : null;
}

/** El cuerpo de cada webhook, en el formato de Standard Webhooks. */
export interface CuerpoDelEvento {
  type: string;
  timestamp: string;
  data: unknown;
}
