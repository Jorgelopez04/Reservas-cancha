import { Body, Controller, Get, Param, Patch, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { UsuarioActual } from '../auth/decoradores.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { RequierePermiso } from '../permisos/decoradores.js';
import {
  type CambiarRol,
  type ConsultaUsuarios,
  cambiarRolSchema,
  consultaUsuariosSchema,
  idUsuarioSchema,
} from './usuarios.schemas.js';
import { UsuariosService } from './usuarios.service.js';

@ApiTags('usuarios')
@ApiBearerAuth()
@Controller('usuarios')
export class UsuariosController {
  constructor(private readonly usuarios: UsuariosService) {}

  /** Usuarios por nombre o correo (`?buscar=ana`), hasta 30. */
  @Get()
  @RequierePermiso('usuarios:gestionar_roles')
  buscar(
    @Query({ schema: consultaUsuariosSchema }) consulta: ConsultaUsuarios,
  ) {
    return this.usuarios.buscar(consulta);
  }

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
