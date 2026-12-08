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
