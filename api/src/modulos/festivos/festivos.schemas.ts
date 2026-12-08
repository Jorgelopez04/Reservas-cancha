import { z } from 'zod';

const anio = z.int().min(2000).max(2100);

export const fechaSchema = z.iso.date();

export const consultaFestivosSchema = z.strictObject({
  anio: z.coerce.number().pipe(anio).optional(),
});
export type ConsultaFestivos = z.infer<typeof consultaFestivosSchema>;

export const crearFestivoSchema = z.strictObject({
  fecha: fechaSchema,
  nombre: z.string().trim().min(3).max(80),
});
export type CrearFestivo = z.infer<typeof crearFestivoSchema>;

export const sincronizarFestivosSchema = z.strictObject({ anio });
export type SincronizarFestivos = z.infer<typeof sincronizarFestivosSchema>;
