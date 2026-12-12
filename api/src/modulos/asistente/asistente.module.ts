import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { McpModule } from '@nestjs/mcp';
import type { Entorno } from '../../config/entorno.js';
import { DisponibilidadModule } from '../../nucleo/disponibilidad/disponibilidad.module.js';
import { RecursosModule } from '../../nucleo/recursos/recursos.module.js';
import { ReservasModule } from '../../nucleo/reservas/reservas.module.js';
import { TarifasModule } from '../../nucleo/tarifas/tarifas.module.js';
import { AuthModule } from '../auth/auth.module.js';
import { Public } from '../auth/decoradores.js';
import { PerfilesRepositorio } from '../auth/perfiles.repositorio.js';
import {
  VERIFICADOR_TOKENS,
  type VerificadorTokens,
} from '../auth/verificador-tokens.js';
import { FestivosModule } from '../festivos/festivos.module.js';
import { AsistenteController } from './asistente.controller.js';
import { AsistenteRepositorio } from './asistente.repositorio.js';
import { AsistenteService } from './asistente.service.js';
import { EjecutorDeHerramientas } from './herramientas.js';
import { HerramientasMcp } from './herramientas-mcp.js';
import { MODELO_ASISTENTE, ModeloClaude } from './modelo.js';
import { VerificadorMcp } from './verificador-mcp.js';

const INSTRUCCIONES_MCP = `Herramientas de reservas de una sede deportiva, en nombre del cliente dueño del token.
Empieza con ver_sede: trae la fecha y la hora de la sede, los deportes con su código y sus precios.
Todas solo consultan: ninguna reserva, paga ni cancela. Para reservar o cancelar, el cliente confirma en la app.`;

/**
 * Asistente de IA del cliente (Claude). Solo consulta y propone: usa los
 * servicios del núcleo en modo lectura y nunca reserva ni cancela.
 */
@Module({
  imports: [
    DisponibilidadModule,
    ReservasModule,
    RecursosModule,
    TarifasModule,
    FestivosModule,
    // Servidor MCP en /api/mcp: las mismas herramientas para Claude Code o
    // Claude Desktop. La ruta es pública para los guards HTTP; el módulo
    // verifica el token y los guards corren de nuevo en cada herramienta.
    McpModule.forRootAsync({
      decorators: [Public()],
      imports: [AuthModule],
      inject: [VERIFICADOR_TOKENS, PerfilesRepositorio, ConfigService],
      useFactory: (
        tokens: VerificadorTokens,
        perfiles: PerfilesRepositorio,
        config: ConfigService<Entorno, true>,
      ) => {
        const base =
          config.get('API_URL_PUBLICA', { infer: true }) ??
          `http://localhost:${config.get('PORT', { infer: true })}`;
        const recurso = new URL('/api/mcp', base);
        return {
          name: 'reservas-cancha',
          title: 'Reservas de cancha',
          version: '1.0.0',
          instructions: INSTRUCCIONES_MCP,
          auth: {
            verifier: new VerificadorMcp(tokens, perfiles, recurso),
            resource: recurso.href,
            authorizationServers: [
              new URL('/auth/v1', config.get('SUPABASE_URL', { infer: true }))
                .href,
            ],
            requiredScopes: ['asistente:usar'],
            resourceName: 'Reservas de cancha',
          },
        };
      },
    }),
  ],
  controllers: [AsistenteController],
  providers: [
    AsistenteRepositorio,
    AsistenteService,
    EjecutorDeHerramientas,
    HerramientasMcp,
    { provide: MODELO_ASISTENTE, useClass: ModeloClaude },
  ],
})
export class AsistenteModule {}
