import {
  createParamDecorator,
  type ExecutionContext,
  SetMetadata,
} from '@nestjs/common';
import type {
  PeticionConUsuario,
  UsuarioAutenticado,
} from './usuario-autenticado.js';

export const ES_PUBLICA = 'auth:es_publica';

/** La ruta no exige sesión (por ejemplo, /health). */
export const Public = () => SetMetadata(ES_PUBLICA, true);

/** El usuario autenticado de la petición. */
export const UsuarioActual = createParamDecorator(
  (_: unknown, contexto: ExecutionContext): UsuarioAutenticado | undefined =>
    contexto.switchToHttp().getRequest<PeticionConUsuario>().usuario,
);
