import { Module } from '@nestjs/common';
import { FestivosModule } from '../../modulos/festivos/festivos.module.js';
import { CanchasModule } from '../../negocios/canchas/canchas.module.js';
import { ReglasCanchas } from '../../negocios/canchas/reglas-canchas.js';
import { RegistroDeNegocios } from '../dominio/registro-de-negocios.js';
import { CatalogoDrizzle } from './adaptadores/catalogo.drizzle.js';
import { OcupacionesDrizzle } from './adaptadores/ocupaciones.drizzle.js';
import {
  CalendarioFestivosAdaptador,
  RelojDelSistema,
} from './adaptadores/otros.js';
import { DisponibilidadController } from './disponibilidad.controller.js';
import { DisponibilidadService } from './disponibilidad.service.js';
import {
  CALENDARIO_FESTIVOS,
  CATALOGO_RESERVAS,
  OCUPACIONES_RESERVAS,
  REGISTRO_DE_NEGOCIOS,
  RELOJ,
} from './puertos.js';

/**
 * Núcleo genérico: turnos libres de un día y cotización de una reserva.
 * Aquí se conectan los puertos con sus adaptadores y se registran las
 * estrategias de cada negocio.
 */
@Module({
  imports: [FestivosModule, CanchasModule],
  controllers: [DisponibilidadController],
  providers: [
    DisponibilidadService,
    { provide: CATALOGO_RESERVAS, useClass: CatalogoDrizzle },
    { provide: OCUPACIONES_RESERVAS, useClass: OcupacionesDrizzle },
    { provide: CALENDARIO_FESTIVOS, useClass: CalendarioFestivosAdaptador },
    { provide: RELOJ, useClass: RelojDelSistema },
    {
      provide: REGISTRO_DE_NEGOCIOS,
      inject: [ReglasCanchas],
      useFactory: (canchas: ReglasCanchas) => new RegistroDeNegocios([canchas]),
    },
  ],
  exports: [
    DisponibilidadService,
    CATALOGO_RESERVAS,
    OCUPACIONES_RESERVAS,
    RELOJ,
    REGISTRO_DE_NEGOCIOS,
  ],
})
export class DisponibilidadModule {}
