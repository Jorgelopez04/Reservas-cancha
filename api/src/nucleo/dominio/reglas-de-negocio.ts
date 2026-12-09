/**
 * Contrato que cumple cada tipo de negocio (patrón Strategy). El núcleo
 * genérico sabe de recursos, reservas, tarifas y disponibilidad; las reglas
 * concretas (bloques de 1 hora, de 1 a 3 horas, 30 días de antelación)
 * viven en la implementación de cada negocio, por ejemplo `ReglasCanchas`.
 */

export type TipoDia = 'entre_semana' | 'fin_de_semana_festivo';

export interface Intervalo {
  inicio: Date;
  fin: Date;
}

/** Horario de atención de la sede, con horas 'HH:MM' locales. */
export interface HorarioSede {
  zonaHoraria: string;
  apertura: string;
  cierre: string;
}

/** Un turno reservable de un día. */
export interface Bloque extends Intervalo {
  /** Hora local de inicio, 'HH:MM'. */
  hora: string;
}

/** Lo que pide el cliente: un día, una hora de inicio y cuántas horas. */
export interface Solicitud {
  fecha: string;
  hora: string;
  horas: number;
}

export interface ReglasDeNegocio {
  /** Valor de `tipos_recurso.negocio` que atiende esta estrategia. */
  readonly negocio: string;

  /** Turnos reservables de un día según el horario de la sede. */
  bloquesDelDia(fecha: string, horario: HorarioSede): Bloque[];

  /** Lanza `ReglaIncumplida` si ese día no se puede consultar ni reservar. */
  validarFecha(fecha: string, horario: HorarioSede, ahora: Date): void;

  /** Valida la solicitud y devuelve su intervalo. Lanza `ReglaIncumplida`. */
  intervaloDe(
    solicitud: Solicitud,
    horario: HorarioSede,
    ahora: Date,
  ): Intervalo;

  /** Precio del recurso (sin alquileres) a partir de la tarifa del día. */
  precioRecurso(precioHora: number, solicitud: Solicitud): number;

  /** Cuántas reservas sin pagar puede tener un cliente a la vez. */
  readonly pendientesPorCliente: number;

  /** Hasta cuándo se puede pagar una reserva creada `ahora`. */
  vencimientoDelPago(intervalo: Intervalo, ahora: Date): Date;

  /**
   * Si el cliente que cancela `ahora` recibe la devolución total. Si no, la
   * reserva se cancela igual (el turno se libera) pero sin devolución.
   */
  devuelveAlCancelar(inicio: Date, ahora: Date): boolean;

  /**
   * Cuánto puede tardar el cliente en llegar desde el inicio del turno.
   * Antes de que pase, no se puede marcar que no llegó.
   */
  readonly toleranciaDeLlegadaMs: number;
}
