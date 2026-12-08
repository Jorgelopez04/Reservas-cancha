import { Module } from '@nestjs/common';
import {
  AlquileresController,
  TarifasController,
} from './tarifas.controller.js';
import { TarifasRepositorio } from './tarifas.repositorio.js';
import { TarifasService } from './tarifas.service.js';

/**
 * Núcleo genérico: tarifas por tipo de recurso y tipo de día, y alquileres.
 * El cálculo del precio de una reserva llega en el paso 5.
 */
@Module({
  controllers: [TarifasController, AlquileresController],
  providers: [TarifasRepositorio, TarifasService],
  exports: [TarifasService],
})
export class TarifasModule {}
