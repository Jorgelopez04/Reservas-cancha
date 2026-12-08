import {
  type CanActivate,
  type ExecutionContext,
  ForbiddenException,
  Injectable,
  Logger,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { ES_PUBLICA } from '../auth/decoradores.js';
import type { PeticionConUsuario } from '../auth/usuario-autenticado.js';
import { CUALQUIER_USUARIO, PERMISOS_REQUERIDOS } from './decoradores.js';
import { type Permiso, tienePermiso } from './permisos.js';

/**
 * Segundo guard global, después del de autenticación. Niega por defecto:
 * si una ruta no declara qué permiso exige, responde 403. Así, olvidar
 * proteger una ruta la deja cerrada, no abierta.
 */
@Injectable()
export class PermisosGuard implements CanActivate {
  private readonly logger = new Logger(PermisosGuard.name);

  constructor(private readonly reflector: Reflector) {}

  canActivate(contexto: ExecutionContext): boolean {
    const objetivos = [contexto.getHandler(), contexto.getClass()];

    if (this.reflector.getAllAndOverride<boolean>(ES_PUBLICA, objetivos)) {
      return true;
    }

    const usuario = contexto
      .switchToHttp()
      .getRequest<PeticionConUsuario>().usuario;
    if (!usuario) {
      throw new UnauthorizedException();
    }

    if (
      this.reflector.getAllAndOverride<boolean>(CUALQUIER_USUARIO, objetivos)
    ) {
      return true;
    }

    const requeridos = this.reflector.getAllAndOverride<Permiso[] | undefined>(
      PERMISOS_REQUERIDOS,
      objetivos,
    );
    if (!requeridos?.length) {
      this.logger.warn('Ruta sin permiso declarado: se niega por defecto', {
        ruta: `${contexto.getClass().name}.${contexto.getHandler().name}`,
      });
      throw new ForbiddenException('No tienes permiso para esta acción');
    }

    if (!requeridos.every((permiso) => tienePermiso(usuario.rol, permiso))) {
      throw new ForbiddenException('No tienes permiso para esta acción');
    }

    return true;
  }
}
