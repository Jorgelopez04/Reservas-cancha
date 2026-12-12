/**
 * Cuándo dispara EventBridge Scheduler cada tarea programada de la API, con
 * la misma frecuencia que su `@Interval` o `@Cron` cuando corre en un
 * servidor. Las expresiones se evalúan en hora de Colombia.
 *
 * Este archivo no importa nada: el empaquetado lo convierte en
 * .lambda/programacion.json, que Terraform lee para crear un horario por
 * tarea. Lo que hace cada tarea está en tareas.ts.
 */
export const PROGRAMACION = {
  'expirar-reservas': 'rate(5 minutes)',
  'marcar-asistencia': 'rate(1 minute)',
  'ejecutar-reembolsos': 'rate(1 minute)',
  'encolar-recordatorios': 'rate(1 minute)',
  'aplicar-multas': 'rate(5 minutes)',
  'limpiar-fotos': 'rate(15 minutes)',
  'purgar-idempotencia': 'rate(1 hour)',
  // 1 de diciembre a las 3:00, como su @Cron.
  'sincronizar-festivos': 'cron(0 3 1 12 ? *)',
  // En un servidor, el relay del outbox revisa la cola continuamente.
  'enviar-correos': 'rate(1 minute)',
} as const;

export type NombreTarea = keyof typeof PROGRAMACION;

export function esTarea(nombre: unknown): nombre is NombreTarea {
  return typeof nombre === 'string' && Object.hasOwn(PROGRAMACION, nombre);
}
