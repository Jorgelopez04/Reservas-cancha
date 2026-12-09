/**
 * Puertos de las reservas (arquitectura hexagonal). El caso de uso decide
 * qué verificar y en qué orden; el adaptador solo sabe ejecutar cada
 * operación dentro de una misma transacción.
 */
import type { EstadoReserva } from '../../database/esquema.js';
import type { Intervalo } from '../dominio/reglas-de-negocio.js';

export interface NuevaReserva extends Intervalo {
  clienteId: string;
  recursoId: string;
  precioRecurso: number;
  precioAlquileres: number;
  pagoVenceEn: Date;
  alquileres: { codigo: string; cantidad: number; precioUnitario: number }[];
}

export interface ReservaGuardada extends Intervalo {
  id: string;
  clienteId: string;
  estado: EstadoReserva;
  precioRecurso: number;
  precioAlquileres: number;
  precioTotal: number;
  pagoVenceEn: Date | null;
  canceladaEn: Date | null;
  motivoCancelacion: string | null;
  creadoEn: Date;
  recurso: {
    id: string;
    nombre: string;
    tipo: { codigo: string; nombre: string };
  };
  alquileres: {
    codigo: string;
    nombre: string;
    cantidad: number;
    precioUnitario: number;
  }[];
}

/** Lo que se necesita saber de una reserva para cancelarla. */
export interface ReservaACancelar extends Intervalo {
  id: string;
  clienteId: string;
  estado: EstadoReserva;
  pagoVenceEn: Date | null;
  /** `tipos_recurso.negocio`, para elegir sus reglas. */
  negocio: string;
}

export type MotivoDevolucion = 'cancelada_por_cliente' | 'cancelada_por_admin';

/** Lo que se le devuelve al cliente al cancelar. */
export type Devolucion =
  { tipo: 'total'; monto: number } | { tipo: 'ninguna' | 'sin_pago'; monto: 0 };

/** Operaciones que solo tienen sentido dentro de la transacción de reserva. */
export interface OperacionesReserva {
  /**
   * Bloquea al cliente hasta el fin de la transacción: dos reservas
   * simultáneas del mismo cliente se atienden una después de la otra, así
   * el conteo de pendientes no se puede saltar.
   */
  bloquearCliente(clienteId: string): Promise<void>;
  /**
   * Bloquea la cancha hasta el fin de la transacción y dice si sigue activa.
   * Las reservas de una misma cancha se atienden una después de la otra
   * (las de canchas distintas siguen en paralelo), y nadie la desactiva
   * mientras tanto.
   */
  bloquearRecurso(recursoId: string): Promise<boolean>;
  tieneDeudaVencida(clienteId: string, ahora: Date): Promise<boolean>;
  contarPendientesVigentes(clienteId: string, ahora: Date): Promise<number>;
  /** Marca como `expirada` las pendientes vencidas que cruzan el intervalo. */
  expirarPendientesVencidas(
    recursoId: string,
    intervalo: Intervalo,
    ahora: Date,
  ): Promise<void>;
  /** Inserta la reserva. Lanza `TurnoOcupado` si choca con otra vigente. */
  insertar(reserva: NuevaReserva): Promise<string>;

  /**
   * Bloquea la reserva hasta el fin de la transacción: dos cancelaciones, o
   * una cancelación y un pago, se atienden una después de la otra.
   */
  bloquearReserva(id: string): Promise<ReservaACancelar | null>;
  cancelar(
    id: string,
    datos: { porId: string; motivo: string | null; ahora: Date },
  ): Promise<void>;
  /** Anula los cobros que la reserva tenía pendientes en la pasarela. */
  anularCobrosPendientes(reservaId: string): Promise<void>;
  /**
   * Deja en cola el reembolso de lo que la reserva tenía pagado, en esta
   * misma transacción. Devuelve el monto que se va a devolver.
   */
  encolarReembolsos(
    reservaId: string,
    motivo: MotivoDevolucion,
    ahora: Date,
  ): Promise<number>;
  /** Deja en cola el correo de la cancelación, en esta misma transacción. */
  avisarCancelacion(
    reservaId: string,
    datos: { devolucion: Devolucion; porAdmin: boolean },
  ): Promise<void>;
}

export interface AlmacenReservas {
  enTransaccion<T>(
    trabajo: (operaciones: OperacionesReserva) => Promise<T>,
  ): Promise<T>;
  buscar(id: string): Promise<ReservaGuardada | null>;
  delCliente(clienteId: string): Promise<ReservaGuardada[]>;
  /**
   * Marca como `expirada` las pendientes cuyo plazo de pago ya venció y
   * devuelve cuántas cambió.
   */
  expirarVencidas(ahora: Date): Promise<number>;
}

export const ALMACEN_RESERVAS = Symbol('ALMACEN_RESERVAS');
