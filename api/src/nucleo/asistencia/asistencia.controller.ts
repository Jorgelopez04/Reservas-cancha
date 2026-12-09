import {
  Body,
  Controller,
  Get,
  HttpCode,
  Param,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { UsuarioActual } from '../../modulos/auth/decoradores.js';
import type { UsuarioAutenticado } from '../../modulos/auth/usuario-autenticado.js';
import { RequierePermiso } from '../../modulos/permisos/decoradores.js';
import {
  type ConsultaAgenda,
  consultaAgendaSchema,
  idReservaSchema,
  type MarcarAsistencia,
  marcarAsistenciaSchema,
} from './asistencia.schemas.js';
import { AsistenciaService } from './asistencia.service.js';

@ApiTags('asistencia')
@ApiBearerAuth()
@Controller()
export class AsistenciaController {
  constructor(private readonly asistencia: AsistenciaService) {}

  /** Reservas del día (hoy por defecto) con el cliente de cada cancha. */
  @Get('agenda')
  @RequierePermiso('agenda:ver')
  agenda(@Query({ schema: consultaAgendaSchema }) consulta: ConsultaAgenda) {
    return this.asistencia.agenda(consulta.fecha);
  }

  /**
   * Marca si el cliente llegó. Solo durante el turno; "no llegó", después de
   * los 15 minutos de tolerancia. Se puede corregir hasta que termine.
   */
  @Post('reservas/:id/asistencia')
  @HttpCode(200)
  @RequierePermiso('asistencia:marcar')
  marcar(
    @Param('id', { schema: idReservaSchema }) id: string,
    @Body({ schema: marcarAsistenciaSchema }) pedido: MarcarAsistencia,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.asistencia.marcar(usuario, id, pedido.asistio);
  }
}
