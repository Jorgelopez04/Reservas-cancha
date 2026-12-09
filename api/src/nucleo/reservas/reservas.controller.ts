import { Body, Controller, Get, HttpCode, Param, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { CualquierUsuario } from '../../modulos/permisos/decoradores.js';
import { UsuarioActual } from '../../modulos/auth/decoradores.js';
import type { UsuarioAutenticado } from '../../modulos/auth/usuario-autenticado.js';
import { RequierePermiso } from '../../modulos/permisos/decoradores.js';
import {
  type CancelarReserva,
  cancelarReservaSchema,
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

  /**
   * Cancela una reserva. La dueña: devolución total con 5 horas o más de
   * anticipación, si no sin devolución. El admin: cualquiera, siempre con
   * devolución total y con `motivo`. El reembolso queda en cola.
   */
  @Post(':id/cancelar')
  @HttpCode(200)
  @CualquierUsuario()
  cancelar(
    @Param('id', { schema: idReservaSchema }) id: string,
    @Body({ schema: cancelarReservaSchema }) pedido: CancelarReserva,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.reservas.cancelar(usuario, id, pedido.motivo ?? null);
  }
}
