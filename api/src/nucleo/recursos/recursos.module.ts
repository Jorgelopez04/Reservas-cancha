import { Module } from '@nestjs/common';
import { RecursosController } from './recursos.controller.js';
import { RecursosRepositorio } from './recursos.repositorio.js';
import { RecursosService } from './recursos.service.js';
import { SedeController } from './sede.controller.js';
import { SedeRepositorio } from './sede.repositorio.js';
import { SedeService } from './sede.service.js';

/**
 * Núcleo genérico: recursos reservables (en este negocio, las canchas) y su sede.
 */
@Module({
  controllers: [SedeController, RecursosController],
  providers: [
    SedeRepositorio,
    SedeService,
    RecursosRepositorio,
    RecursosService,
  ],
  exports: [SedeService, RecursosService],
})
export class RecursosModule {}
