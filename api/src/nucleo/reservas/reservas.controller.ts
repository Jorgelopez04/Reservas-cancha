import { Body, Controller, Get, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { CualquierUsuario } from '../../modulos/permisos/decoradores.js';
import { UsuarioActual } from '../../modulos/auth/decoradores.js';
import type { UsuarioAutenticado } from '../../modulos/auth/usuario-autenticado.js';
import { RequierePermiso } from '../../modulos/permisos/decoradores.js';
import {
  type CrearReserva,
  crearReservaSchema,
  idReservaSchema,
} from './reservas.schemas.js';
import { ReservasService } from './reservas.service.js';

@ApiTags('reservas')
@ApiBearerAuth()
@Controller('reservas')
export class ReservasController {
  constructor(private readonly reservas: ReservasService) {}

  /**
   * Aparta un turno en `pendiente_pago`. 409 si otra persona lo tomó primero;
   * 422 si incumple una regla (deuda vencida, demasiadas pendientes…).
   */
  @Post()
  @RequierePermiso('reservas:crear')
  crear(
    @Body({ schema: crearReservaSchema }) pedido: CrearReserva,
    @UsuarioActual() cliente: UsuarioAutenticado,
  ) {
    return this.reservas.crear(cliente, pedido);
  }

  @Get('mias')
  @RequierePermiso('reservas:ver_propias')
  mias(@UsuarioActual() cliente: UsuarioAutenticado) {
    return this.reservas.mias(cliente);
  }

  /** El servicio decide: la propia, o cualquiera con `reservas:ver_todas`. */
  @Get(':id')
  @CualquierUsuario()
  obtener(
    @Param('id', { schema: idReservaSchema }) id: string,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.reservas.obtener(usuario, id);
  }
}
