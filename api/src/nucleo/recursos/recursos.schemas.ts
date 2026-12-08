import { z } from 'zod';

const algoQueCambiar = (cambios: object) => Object.keys(cambios).length > 0;
const mensajeSinCambios = { message: 'Envía al menos un campo para cambiar' };

/** Las reservas empiezan en hora en punto, así que el horario también. */
const horaEnPunto = z
  .string()
  .regex(/^([01]\d|2[0-3]):00$/, 'Usa una hora en punto, por ejemplo 06:00');

export const actualizarSedeSchema = z
  .strictObject({
    nombre: z.string().trim().min(2).max(80).optional(),
    direccion: z.string().trim().max(160).optional(),
    horaApertura: horaEnPunto.optional(),
    horaCierre: horaEnPunto.optional(),
  })
  .refine(algoQueCambiar, mensajeSinCambios);
export type ActualizarSede = z.infer<typeof actualizarSedeSchema>;

export const idRecursoSchema = z.uuid();

const codigoTipo = z.string().regex(/^[a-z0-9_]+$/, 'Código de tipo inválido');

export const consultaRecursosSchema = z.strictObject({
  tipo: codigoTipo.optional(),
  incluirInactivos: z.stringbool().optional(),
});
export type ConsultaRecursos = z.infer<typeof consultaRecursosSchema>;

export const crearRecursoSchema = z.strictObject({
  nombre: z.string().trim().min(2).max(60),
  tipo: codigoTipo,
  ubicacion: z.string().trim().max(120).optional(),
});
export type CrearRecurso = z.infer<typeof crearRecursoSchema>;

/** El tipo de una cancha no cambia: sus reservas y precios dependen de él. */
export const actualizarRecursoSchema = z
  .strictObject({
    nombre: z.string().trim().min(2).max(60).optional(),
    ubicacion: z.string().trim().max(120).optional(),
  })
  .refine(algoQueCambiar, mensajeSinCambios);
export type ActualizarRecurso = z.infer<typeof actualizarRecursoSchema>;
