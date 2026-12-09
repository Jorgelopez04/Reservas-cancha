import { z } from 'zod';
import { pedirCotizacionSchema } from '../disponibilidad/disponibilidad.schemas.js';

/** Una reserva se pide igual que una cotización. */
export const crearReservaSchema = pedirCotizacionSchema;
export type CrearReserva = z.infer<typeof crearReservaSchema>;

export const idReservaSchema = z.uuid();
