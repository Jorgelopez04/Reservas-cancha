import { PROGRAMACION } from './lambda/programacion.js';
import { puntosDeEntrada } from './lambda/entradas.js';

/**
 * Puntos de entrada del monolito en AWS Lambda (ver lambda/entradas.ts):
 * `http` atiende la API completa y `tareas` corre sus tareas programadas
 * (lambda/programacion.ts). La app se importa después de traer los
 * secretos de SSM.
 */
export const { http, tareas } = puntosDeEntrada(
  PROGRAMACION,
  () => import('./lambda/aplicacion.js'),
);
