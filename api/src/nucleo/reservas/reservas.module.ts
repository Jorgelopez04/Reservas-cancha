import { Module } from '@nestjs/common';
import { DisponibilidadModule } from '../disponibilidad/disponibilidad.module.js';
import { AlmacenReservasDrizzle } from './adaptadores/almacen.drizzle.js';
import { ExpiracionReservas } from './expiracion-reservas.js';
import { ALMACEN_RESERVAS } from './puertos.js';
import { ReservasController } from './reservas.controller.js';
import { ReservasService } from './reservas.service.js';

/**
 * Núcleo genérico: crear y consultar reservas sin solapes.
 */
@Module({
  imports: [DisponibilidadModule],
  controllers: [ReservasController],
  providers: [
    ReservasService,
    ExpiracionReservas,
    { provide: ALMACEN_RESERVAS, useClass: AlmacenReservasDrizzle },
  ],
  exports: [ReservasService],
})
export class ReservasModule {}
