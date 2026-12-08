import { Body, Controller, Get, HttpCode, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { RequierePermiso } from '../../modulos/permisos/decoradores.js';
import {
  type ConsultaDisponibilidad,
  consultaDisponibilidadSchema,
  type PedirCotizacion,
  pedirCotizacionSchema,
} from './disponibilidad.schemas.js';
import { DisponibilidadService } from './disponibilidad.service.js';

@ApiTags('disponibilidad')
@ApiBearerAuth()
@Controller()
export class DisponibilidadController {
  constructor(private readonly disponibilidad: DisponibilidadService) {}

  /**
   * Canchas de un deporte y el estado de cada turno de un día (de hoy a
   * 30 días). Solo dice libre, ocupado o pasado, nunca quién reservó.
   */
  @Get('disponibilidad')
  @RequierePermiso('disponibilidad:ver')
  consultar(
    @Query({ schema: consultaDisponibilidadSchema })
    consulta: ConsultaDisponibilidad,
  ) {
    return this.disponibilidad.consultar(consulta.fecha, consulta.tipo);
  }

  /** Precio de una reserva antes de hacerla. No reserva nada. */
  @Post('cotizaciones')
  @HttpCode(200)
  @RequierePermiso('disponibilidad:ver')
  cotizar(@Body({ schema: pedirCotizacionSchema }) pedido: PedirCotizacion) {
    return this.disponibilidad.cotizar(pedido);
  }
}
