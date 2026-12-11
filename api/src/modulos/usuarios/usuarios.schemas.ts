import { z } from 'zod';
import { ROLES } from '../../database/esquema.js';

export const cambiarRolSchema = z.strictObject({ rol: z.enum(ROLES) });
export type CambiarRol = z.infer<typeof cambiarRolSchema>;

export const idUsuarioSchema = z.uuid();

export const consultaUsuariosSchema = z.strictObject({
  /** Parte del nombre o del correo. */
  buscar: z.string().trim().min(2).max(80).optional(),
  rol: z.enum(ROLES).optional(),
});
export type ConsultaUsuarios = z.infer<typeof consultaUsuariosSchema>;
