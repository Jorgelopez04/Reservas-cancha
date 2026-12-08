import { Body, Controller, Param, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { UsuarioActual } from '../auth/decoradores.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { RequierePermiso } from '../permisos/decoradores.js';
import {
  type CambiarRol,
  cambiarRolSchema,
  idUsuarioSchema,
} from './usuarios.schemas.js';
import { UsuariosService } from './usuarios.service.js';

@ApiTags('usuarios')
@ApiBearerAuth()
@Controller('usuarios')
export class UsuariosController {
  constructor(private readonly usuarios: UsuariosService) {}

  /** El administrador asigna roles (por ejemplo, nombra coordinadores). */
  @Patch(':id/rol')
  @RequierePermiso('usuarios:gestionar_roles')
  cambiarRol(
    @Param('id', { schema: idUsuarioSchema }) id: string,
    @Body({ schema: cambiarRolSchema }) cuerpo: CambiarRol,
    @UsuarioActual() admin: UsuarioAutenticado,
  ) {
    return this.usuarios.cambiarRol(admin, id, cuerpo.rol);
  }
}
