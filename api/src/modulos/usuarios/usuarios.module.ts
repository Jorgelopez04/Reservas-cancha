import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/index.js';
import { UsuariosController } from './usuarios.controller.js';
import { UsuariosService } from './usuarios.service.js';
import { YoController } from './yo.controller.js';

/** El perfil propio (`/yo`) y la gestión de usuarios por el administrador. */
@Module({
  imports: [AuthModule],
  controllers: [YoController, UsuariosController],
  providers: [UsuariosService],
})
export class UsuariosModule {}
