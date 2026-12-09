import { Module } from '@nestjs/common';
import { DisponibilidadModule } from '../disponibilidad/disponibilidad.module.js';
import { AsistenciaAutomatica } from './asistencia-automatica.js';
import { AsistenciaController } from './asistencia.controller.js';
import { AsistenciaRepositorio } from './asistencia.repositorio.js';
import { AsistenciaService } from './asistencia.service.js';

/**
 * Núcleo genérico: agenda del día y asistencia a las reservas.
 */
@Module({
  imports: [DisponibilidadModule],
  controllers: [AsistenciaController],
  providers: [AsistenciaRepositorio, AsistenciaService, AsistenciaAutomatica],
  exports: [AsistenciaRepositorio],
})
export class AsistenciaModule {}
