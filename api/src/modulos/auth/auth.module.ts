import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Entorno } from '../../config/entorno.js';
import { AutenticacionGuard } from './autenticacion.guard.js';
import { PerfilesRepositorio } from './perfiles.repositorio.js';
import {
  crearVerificadorSupabase,
  VERIFICADOR_TOKENS,
} from './verificador-tokens.js';
import { YoController } from './yo.controller.js';

/** Validación del JWT emitido por Supabase Auth y carga del perfil. */
@Module({
  controllers: [YoController],
  providers: [
    AutenticacionGuard,
    PerfilesRepositorio,
    {
      provide: VERIFICADOR_TOKENS,
      inject: [ConfigService],
      useFactory: (config: ConfigService<Entorno, true>) =>
        crearVerificadorSupabase(config.get('SUPABASE_URL', { infer: true })),
    },
  ],
  exports: [AutenticacionGuard, PerfilesRepositorio, VERIFICADOR_TOKENS],
})
export class AuthModule {}
