import programacion from './programacion.json' with { type: 'json' };

/**
 * Cuándo dispara EventBridge Scheduler las tareas del servicio de
 * notificaciones en Lambda. Terraform la lee de programacion.json
 * (infra/notificaciones.tf).
 *
 * - `encolar-recordatorios`: el `@Interval` de cada minuto que toma los
 *   recordatorios que tocan.
 * - `enviar-correos`: el relay del outbox del servicio, que en un servidor
 *   revisa la cola continuamente. Después de un evento recibido por webhook
 *   no hace falta esperarlo: la petición misma ya despierta al relay.
 */
export const PROGRAMACION: Readonly<typeof programacion> = programacion;

export type NombreTarea = keyof typeof programacion;
