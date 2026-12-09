import { Controller, Get, HttpCode, Param, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { ESTADOS_PAGO } from '../../database/esquema.js';
import { RequierePermiso } from '../permisos/decoradores.js';
import { ReembolsosService } from './reembolsos.service.js';

const filtroReembolsosSchema = z.strictObject({
  estado: z.enum(ESTADOS_PAGO).optional(),
});

@ApiTags('pagos')
@ApiBearerAuth()
@Controller('pagos/reembolsos')
export class ReembolsosController {
  constructor(private readonly reembolsos: ReembolsosService) {}

  /** Reembolsos con su motivo, intentos y último error (`?estado=rechazado`). */
  @Get()
  @RequierePermiso('pagos:gestionar_reembolsos')
  listar(
    @Query({ schema: filtroReembolsosSchema })
    filtro: z.infer<typeof filtroReembolsosSchema>,
  ) {
    return this.reembolsos.listar(filtro.estado);
  }

  /** Vuelve a poner en cola un reembolso rechazado (409 si no lo está). */
  @Post(':id/reintentar')
  @HttpCode(200)
  @RequierePermiso('pagos:gestionar_reembolsos')
  reintentar(@Param('id', { schema: z.uuid() }) id: string) {
    return this.reembolsos.reintentar(id);
  }
}
