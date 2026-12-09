/**
 * Puerto hacia la pasarela de pagos. La API nunca ve datos de tarjeta:
 * arma la URL del checkout de la pasarela y luego se entera del resultado
 * por un evento firmado (webhook) o consultando la transacción.
 */

/** Estados de una transacción, con los mismos nombres que usa Wompi. */
export const ESTADOS_TRANSACCION = [
  'PENDING',
  'APPROVED',
  'DECLINED',
  'VOIDED',
  'ERROR',
] as const;
export type EstadoTransaccion = (typeof ESTADOS_TRANSACCION)[number];

export interface TransaccionPasarela {
  id: string;
  referencia: string;
  estado: EstadoTransaccion;
  montoCentavos: number;
  moneda: string;
}

/** Estados de un reembolso en Wompi. Solo APPROVED devuelve el dinero. */
export const ESTADOS_REEMBOLSO = [
  'PENDING',
  'PROCESSING',
  'APPROVED',
  'DECLINED',
  'CANCELLED',
  'ERROR',
] as const;
export type EstadoReembolso = (typeof ESTADOS_REEMBOLSO)[number];

export interface ReembolsoPasarela {
  id: string;
  idTransaccion: string;
  estado: EstadoReembolso;
  montoCentavos: number;
  /** Nuestras referencias, si la pasarela las devuelve (Wompi, en eventos). */
  referencias?: string[];
}

export interface SolicitudReembolso {
  /** La transacción aprobada que se devuelve. */
  idTransaccion: string;
  montoCentavos: number;
  /** Nuestra referencia del reembolso, para rastrearlo en la pasarela. */
  referencia: string;
}

/** Lo que trae un evento de la pasarela, ya verificado. */
export type EventoPasarela =
  | { tipo: 'transaccion'; transaccion: TransaccionPasarela }
  | { tipo: 'reembolso'; reembolso: ReembolsoPasarela };

export interface SolicitudCheckout {
  referencia: string;
  montoCentavos: number;
  /** Después de esta hora la pasarela ya no acepta el pago. */
  venceEn: Date;
}

export interface PasarelaDePagos {
  readonly nombre: 'wompi' | 'simulada';

  /** URL a la que la app lleva al cliente para pagar. */
  urlDeCheckout(solicitud: SolicitudCheckout): string;

  /**
   * La transacción más relevante de una referencia: la aprobada si la hay,
   * si no la más reciente. null si el cliente aún no intentó pagar.
   */
  buscarPorReferencia(
    referencia: string,
    signal?: AbortSignal,
  ): Promise<TransaccionPasarela | null>;

  /**
   * Verifica la firma de un evento y devuelve lo que trae. Lanza
   * `EventoInvalido` si la firma no cuadra. Devuelve null si es un evento
   * válido que no es de transacciones ni de reembolsos.
   */
  leerEvento(cuerpo: unknown): EventoPasarela | null;

  /**
   * Pide devolver una transacción aprobada. El reembolso es asíncrono:
   * suele quedar en PENDING y su resultado llega por evento o consultándolo.
   */
  reembolsar(
    solicitud: SolicitudReembolso,
    signal?: AbortSignal,
  ): Promise<ReembolsoPasarela>;

  consultarReembolso(
    id: string,
    signal?: AbortSignal,
  ): Promise<ReembolsoPasarela>;
}

export const PASARELA_DE_PAGOS = Symbol('PASARELA_DE_PAGOS');

/** Un evento que no viene de la pasarela (firma ausente o incorrecta). */
export class EventoInvalido extends Error {}

/**
 * La pasarela respondió con un estado HTTP de error. `status` le dice a
 * @nestjs/resilience si reintentar: un 4xx no se repite, un 5xx sí.
 */
export class ErrorPasarela extends Error {
  constructor(readonly status: number) {
    super(`La pasarela de pagos respondió con estado ${status}`);
  }
}
