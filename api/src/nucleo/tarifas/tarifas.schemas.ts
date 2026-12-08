import { z } from 'zod';

const algoQueCambiar = (cambios: object) => Object.keys(cambios).length > 0;
const mensajeSinCambios = { message: 'Envía al menos un campo para cambiar' };

/** Pesos colombianos, sin decimales. */
const pesos = z.int().positive().max(10_000_000);

export const codigoSchema = z.string().regex(/^[a-z0-9_]+$/, 'Código inválido');

export const actualizarTarifasSchema = z
  .strictObject({
    entreSemana: pesos.optional(),
    finDeSemanaFestivo: pesos.optional(),
  })
  .refine(algoQueCambiar, mensajeSinCambios);
export type ActualizarTarifas = z.infer<typeof actualizarTarifasSchema>;

export const consultaAlquileresSchema = z.strictObject({
  incluirInactivos: z.stringbool().optional(),
});
export type ConsultaAlquileres = z.infer<typeof consultaAlquileresSchema>;

export const actualizarAlquilerSchema = z
  .strictObject({
    nombre: z.string().trim().min(2).max(60).optional(),
    precio: pesos.optional(),
    activo: z.boolean().optional(),
  })
  .refine(algoQueCambiar, mensajeSinCambios);
export type ActualizarAlquiler = z.infer<typeof actualizarAlquilerSchema>;
