import { z } from 'zod';
import { ROLES } from '../../database/esquema.js';

export const cambiarRolSchema = z.strictObject({ rol: z.enum(ROLES) });
export type CambiarRol = z.infer<typeof cambiarRolSchema>;

export const idUsuarioSchema = z.uuid();
