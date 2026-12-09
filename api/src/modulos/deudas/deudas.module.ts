import { Module } from '@nestjs/common';
import { DisponibilidadModule } from '../../nucleo/disponibilidad/disponibilidad.module.js';
import { ArchivosController } from './archivos.controller.js';
import { DanosController } from './danos.controller.js';
import { DanosRepositorio } from './danos.repositorio.js';
import { DanosService } from './danos.service.js';
import { DeudasController } from './deudas.controller.js';
import { DeudasRepositorio } from './deudas.repositorio.js';
import { DeudasService } from './deudas.service.js';
import { TareasDeudas } from './tareas-deudas.js';

/**
 * Daños con fotos de evidencia, deudas, multas y bloqueo de clientes. El
 * bloqueo (no reservar con una deuda vencida) lo aplica el núcleo de
 * reservas; el pago con la pasarela, el módulo de pagos.
 */
@Module({
  imports: [DisponibilidadModule],
  controllers: [DanosController, DeudasController, ArchivosController],
  providers: [
    DanosRepositorio,
    DanosService,
    DeudasRepositorio,
    DeudasService,
    TareasDeudas,
  ],
})
export class DeudasModule {}
