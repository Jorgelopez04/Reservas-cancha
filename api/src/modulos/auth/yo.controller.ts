import { Controller, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { CualquierUsuario } from '../permisos/decoradores.js';
import { permisosDe } from '../permisos/permisos.js';
import { UsuarioActual } from './decoradores.js';
import type { UsuarioAutenticado } from './usuario-autenticado.js';

@ApiTags('sesión')
@ApiBearerAuth()
@Controller('yo')
export class YoController {
  /** Quién soy y qué puedo hacer. Útil para que la app arme su menú. */
  @Get()
  @CualquierUsuario()
  yo(@UsuarioActual() usuario: UsuarioAutenticado) {
    return { ...usuario, permisos: permisosDe(usuario.rol) };
  }
}
