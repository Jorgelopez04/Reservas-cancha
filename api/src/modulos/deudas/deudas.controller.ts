import { Controller, Get, HttpCode, Param, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { UsuarioActual } from '../auth/decoradores.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { CualquierUsuario, RequierePermiso } from '../permisos/decoradores.js';
import {
  type ConsultaDeudas,
  consultaDeudasSchema,
  idDeudaSchema,
} from './deudas.schemas.js';
import { DeudasService } from './deudas.service.js';

@ApiTags('deudas')
@ApiBearerAuth()
@Controller('deudas')
export class DeudasController {
  constructor(private readonly deudas: DeudasService) {}

  @Get('mias')
  @RequierePermiso('deudas:ver_propias')
  mias(@UsuarioActual() usuario: UsuarioAutenticado) {
    return this.deudas.mias(usuario);
  }

  @Get()
  @RequierePermiso('deudas:ver_todas')
  listar(@Query({ schema: consultaDeudasSchema }) consulta: ConsultaDeudas) {
    return this.deudas.listar(consulta.estado);
  }

  @Get(':id')
  @CualquierUsuario()
  obtener(
    @Param('id', { schema: idDeudaSchema }) id: string,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.deudas.obtener(usuario, id);
  }

  /** El cliente pagó en efectivo en la sede: se salda por el total. */
  @Post(':id/pago-efectivo')
  @HttpCode(200)
  @RequierePermiso('deudas:registrar_pagos')
  pagarEnEfectivo(
    @Param('id', { schema: idDeudaSchema }) id: string,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.deudas.pagarEnEfectivo(usuario, id);
  }
}
