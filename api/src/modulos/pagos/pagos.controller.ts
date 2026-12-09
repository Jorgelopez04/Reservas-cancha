import { Body, Controller, HttpCode, Param, Post } from '@nestjs/common';
import { Idempotent } from '@nestjs/idempotency';
import { ApiBearerAuth, ApiHeader, ApiTags } from '@nestjs/swagger';
import { Public, UsuarioActual } from '../auth/decoradores.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { RequierePermiso } from '../permisos/decoradores.js';
import {
  idPagoSchema,
  type IniciarPago,
  iniciarPagoSchema,
  type SimularPago,
  simularPagoSchema,
} from './pagos.schemas.js';
import { PagosService } from './pagos.service.js';

@ApiTags('pagos')
@Controller('pagos')
export class PagosController {
  constructor(private readonly pagos: PagosService) {}

  /**
   * Prepara el cobro de una reserva o una deuda propia (`reservaId` o
   * `deudaId`) y devuelve la URL del checkout.
   * Exige `Idempotency-Key`: un doble clic repite la misma respuesta en
   * lugar de procesarse dos veces.
   */
  @Post()
  @ApiBearerAuth()
  @ApiHeader({ name: 'Idempotency-Key', required: true })
  @Idempotent({ required: true })
  @RequierePermiso('pagos:pagar_propios')
  iniciar(
    @Body({ schema: iniciarPagoSchema }) pedido: IniciarPago,
    @UsuarioActual() cliente: UsuarioAutenticado,
  ) {
    return this.pagos.iniciar(cliente, pedido);
  }

  /**
   * Eventos de la pasarela (webhook de Wompi). Es pública, pero solo se
   * acepta un evento con la firma correcta: sin ella responde 401.
   */
  @Post('webhook')
  @Public()
  @HttpCode(200)
  webhook(@Body() cuerpo: unknown) {
    return this.pagos.recibirEvento(cuerpo);
  }

  /** Respaldo del webhook: consulta el pago en la pasarela. */
  @Post(':id/verificar')
  @HttpCode(200)
  @ApiBearerAuth()
  @RequierePermiso('pagos:pagar_propios')
  verificar(
    @Param('id', { schema: idPagoSchema }) id: string,
    @UsuarioActual() cliente: UsuarioAutenticado,
  ) {
    return this.pagos.verificar(cliente, id);
  }

  /** Solo con la pasarela simulada (desarrollo): aprueba o rechaza el pago. */
  @Post(':id/simular')
  @HttpCode(200)
  @ApiBearerAuth()
  @RequierePermiso('pagos:pagar_propios')
  simular(
    @Param('id', { schema: idPagoSchema }) id: string,
    @Body({ schema: simularPagoSchema }) pedido: SimularPago,
    @UsuarioActual() cliente: UsuarioAutenticado,
  ) {
    return this.pagos.simular(cliente, id, pedido.resultado);
  }
}
