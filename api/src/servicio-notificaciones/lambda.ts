import { puntosDeEntrada } from '../lambda/entradas.js';
import { PROGRAMACION } from './programacion.js';

/**
 * Puntos de entrada del servicio de notificaciones en AWS Lambda, con el
 * mismo paquete que el monolito: `http` recibe los eventos firmados
 * (`POST /eventos`) y `tareas` corre los recordatorios y el relay de su
 * outbox.
 */
export const { http, tareas } = puntosDeEntrada(
  PROGRAMACION,
  () => import('./aplicacion.js'),
);
