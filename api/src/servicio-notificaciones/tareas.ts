import { OutboxRelay } from '@nestjs/outbox';
import { hastaVaciar, type Tarea } from '../lambda/entradas.js';
import { Recordatorios } from '../modulos/notificaciones/index.js';
import type { NombreTarea } from './programacion.js';

/** Las tareas programadas del servicio, para correrlas en AWS Lambda. */
export const TAREAS: Record<NombreTarea, Tarea> = {
  'encolar-recordatorios': (app) => app.get(Recordatorios).encolar(),
  'enviar-correos': (app) =>
    hastaVaciar(async () => (await app.get(OutboxRelay).runOnce()).claimed),
};
