/**
 * Una solicitud que incumple una regla del negocio (por ejemplo, reservar
 * 4 horas o a las 6:30). La API la responde con 422 y el código de la regla.
 */
export class ReglaIncumplida extends Error {
  constructor(
    readonly regla: string,
    mensaje: string,
  ) {
    super(mensaje);
    this.name = 'ReglaIncumplida';
  }
}

/**
 * Otra reserva vigente ya ocupa ese turno. Lo detecta la restricción
 * EXCLUDE de PostgreSQL aunque las dos peticiones lleguen a la vez.
 */
export class TurnoOcupado extends Error {
  constructor() {
    super('Ese turno acaba de ser reservado');
    this.name = 'TurnoOcupado';
  }
}
