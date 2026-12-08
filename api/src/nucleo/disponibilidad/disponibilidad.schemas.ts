import { z } from 'zod';

const codigo = z.string().regex(/^[a-z0-9_]+$/, 'Código inválido');

export const consultaDisponibilidadSchema = z.strictObject({
  fecha: z.iso.date(),
  tipo: codigo,
});
export type ConsultaDisponibilidad = z.infer<
  typeof consultaDisponibilidadSchema
>;

export const pedirCotizacionSchema = z.strictObject({
  recursoId: z.uuid(),
  fecha: z.iso.date(),
  hora: z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/, 'Usa el formato HH:MM'),
  horas: z.int().positive(),
  alquileres: z
    .array(z.strictObject({ codigo, cantidad: z.int().min(1).max(20) }))
    .max(10)
    .refine(
      (lista) => new Set(lista.map((a) => a.codigo)).size === lista.length,
      'No repitas un implemento; usa la cantidad',
    )
    .optional(),
});
export type PedirCotizacion = z.infer<typeof pedirCotizacionSchema>;
