import { ZONA_HORARIA_NEGOCIO } from '../config/entorno.js';

const formatoFecha = new Intl.DateTimeFormat('en-CA', {
  timeZone: ZONA_HORARIA_NEGOCIO,
  year: 'numeric',
  month: '2-digit',
  day: '2-digit',
});

/** Fecha calendario (AAAA-MM-DD) de un instante, en la zona del negocio. */
export function fechaEnZonaNegocio(instante: Date): string {
  return formatoFecha.format(instante);
}

/** Año en curso en la zona del negocio (en Bogotá el año cambia 5 h después que en UTC). */
export function anioActual(ahora: Date = new Date()): number {
  return Number(fechaEnZonaNegocio(ahora).slice(0, 4));
}

/** PostgreSQL devuelve las columnas `time` como '06:00:00'; la API usa '06:00'. */
export function horaCorta(hora: string): string {
  return hora.slice(0, 5);
}
