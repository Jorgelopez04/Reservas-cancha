import { z } from 'zod';
import { pedirCotizacionSchema } from '../disponibilidad/disponibilidad.schemas.js';

/** Una reserva se pide igual que una cotización. */
export const crearReservaSchema = pedirCotizacionSchema;
export type CrearReserva = z.infer<typeof crearReservaSchema>;

export const idReservaSchema = z.uuid();

/** El admin debe indicar el motivo; la dueña puede omitirlo. */
export const cancelarReservaSchema = z.strictObject({
  motivo: z.string().trim().min(3).max(300).optional(),
});
export type CancelarReserva = z.infer<typeof cancelarReservaSchema>;
