import { Module } from '@nestjs/common';
import { DisponibilidadModule } from '../../nucleo/disponibilidad/disponibilidad.module.js';
import { RecursosModule } from '../../nucleo/recursos/recursos.module.js';
import { ReservasModule } from '../../nucleo/reservas/reservas.module.js';
import { TarifasModule } from '../../nucleo/tarifas/tarifas.module.js';
import { FestivosModule } from '../festivos/festivos.module.js';
import { AsistenteController } from './asistente.controller.js';
import { AsistenteRepositorio } from './asistente.repositorio.js';
import { AsistenteService } from './asistente.service.js';
import { EjecutorDeHerramientas } from './herramientas.js';
import { MODELO_ASISTENTE, ModeloClaude } from './modelo.js';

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
  ],
  controllers: [AsistenteController],
  providers: [
    AsistenteRepositorio,
    AsistenteService,
    EjecutorDeHerramientas,
    { provide: MODELO_ASISTENTE, useClass: ModeloClaude },
  ],
})
export class AsistenteModule {}
