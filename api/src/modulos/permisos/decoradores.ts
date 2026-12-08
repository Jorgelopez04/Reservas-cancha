import { SetMetadata } from '@nestjs/common';
import type { Permiso } from './permisos.js';

export const PERMISOS_REQUERIDOS = 'permisos:requeridos';
export const CUALQUIER_USUARIO = 'permisos:cualquier_usuario';

/**
 * La ruta exige todos los permisos indicados. Una ruta sin
 * `@RequierePermiso()`, `@CualquierUsuario()` ni `@Public()` responde 403.
 */
export const RequierePermiso = (...permisos: [Permiso, ...Permiso[]]) =>
  SetMetadata(PERMISOS_REQUERIDOS, permisos);

/** La ruta admite a cualquier usuario con sesión, sin un permiso concreto. */
export const CualquierUsuario = () => SetMetadata(CUALQUIER_USUARIO, true);
