import programacion from './programacion.json' with { type: 'json' };

/**
 * Cuándo dispara EventBridge Scheduler cada tarea programada de la API, con
 * la misma frecuencia que su `@Interval` o `@Cron` cuando corre en un
 * servidor. Las expresiones se evalúan en hora de Colombia.
 *
 * La lista vive en programacion.json porque Terraform la lee de ahí para
 * crear un horario por tarea (infra/tareas.tf). Aparte de los `@Interval`:
 * `sincronizar-festivos` es el `@Cron` del 1 de diciembre a las 3:00, y
 * `enviar-correos` corre el relay del outbox, que en un servidor revisa la
 * cola continuamente. Lo que hace cada tarea está en tareas.ts.
 */
export const PROGRAMACION: Readonly<typeof programacion> = programacion;

export type NombreTarea = keyof typeof programacion;

export function esTarea(nombre: unknown): nombre is NombreTarea {
  return typeof nombre === 'string' && Object.hasOwn(PROGRAMACION, nombre);
}
