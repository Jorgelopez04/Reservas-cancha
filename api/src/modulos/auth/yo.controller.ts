import {
  Body,
  Controller,
  Get,
  NotFoundException,
  Patch,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { CualquierUsuario } from '../permisos/decoradores.js';
import { permisosDe } from '../permisos/permisos.js';
import { UsuarioActual } from './decoradores.js';
import { PerfilesRepositorio } from './perfiles.repositorio.js';
import type { UsuarioAutenticado } from './usuario-autenticado.js';
import { type ActualizarPerfil, actualizarPerfilSchema } from './yo.schemas.js';

@ApiTags('sesión')
@ApiBearerAuth()
@Controller('yo')
export class YoController {
  constructor(private readonly perfiles: PerfilesRepositorio) {}

  /** Quién soy, mis datos y qué puedo hacer. La app arma su menú con esto. */
  @Get()
  @CualquierUsuario()
  async yo(@UsuarioActual() usuario: UsuarioAutenticado) {
    const perfil = await this.perfiles.perfilCompleto(usuario.id);
    if (!perfil) throw new NotFoundException('No encontramos tu perfil');
    return { ...perfil, permisos: permisosDe(perfil.rol) };
  }

  /** Cada usuario edita su nombre, su celular y su fecha de nacimiento. */
  @Patch()
  @CualquierUsuario()
  async actualizar(
    @UsuarioActual() usuario: UsuarioAutenticado,
    @Body({ schema: actualizarPerfilSchema }) cambios: ActualizarPerfil,
  ) {
    const perfil = await this.perfiles.actualizar(usuario.id, cambios);
    if (!perfil) throw new NotFoundException('No encontramos tu perfil');
    return { ...perfil, permisos: permisosDe(perfil.rol) };
  }
}
