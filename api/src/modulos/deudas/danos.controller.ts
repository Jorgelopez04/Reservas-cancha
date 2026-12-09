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
import { UsuarioActual } from '../auth/decoradores.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { CualquierUsuario, RequierePermiso } from '../permisos/decoradores.js';
import {
  type ConsultaDanos,
  consultaDanosSchema,
  idSchema,
  type PedirSubida,
  pedirSubidaSchema,
  type ReportarDano,
  reportarDanoSchema,
  type ValorarDano,
  valorarDanoSchema,
} from './danos.schemas.js';
import { DanosService } from './danos.service.js';

@ApiTags('daños')
@ApiBearerAuth()
@Controller('danos')
export class DanosController {
  constructor(private readonly danos: DanosService) {}

  /** El coordinador reporta un daño cuando termina el turno (hasta 24 h). */
  @Post()
  @RequierePermiso('danos:reportar')
  reportar(
    @Body({ schema: reportarDanoSchema }) pedido: ReportarDano,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.danos.reportar(usuario, pedido);
  }

  /** El admin ve todos los reportes; el coordinador, los suyos. */
  @Get()
  @CualquierUsuario()
  listar(
    @Query({ schema: consultaDanosSchema }) consulta: ConsultaDanos,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.danos.listar(usuario, consulta.estado);
  }

  @Get(':id')
  @CualquierUsuario()
  obtener(
    @Param('id', { schema: idSchema }) id: string,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.danos.obtener(usuario, id);
  }

  /**
   * Pide una URL firmada para subir una foto (máximo 5, de 5 MB). La app
   * hace el PUT directo a Storage y después llama a `confirmar`.
   */
  @Post(':id/fotos')
  @RequierePermiso('danos:reportar')
  pedirSubida(
    @Param('id', { schema: idSchema }) id: string,
    @Body({ schema: pedirSubidaSchema }) pedido: PedirSubida,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.danos.pedirSubida(usuario, id, pedido);
  }

  @Post(':id/fotos/:fotoId/confirmar')
  @HttpCode(200)
  @RequierePermiso('danos:reportar')
  confirmarFoto(
    @Param('id', { schema: idSchema }) id: string,
    @Param('fotoId', { schema: idSchema }) fotoId: string,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.danos.confirmarFoto(usuario, id, fotoId);
  }

  /** El admin pone el valor: nace una deuda que vence en 72 horas. */
  @Post(':id/valorar')
  @HttpCode(200)
  @RequierePermiso('danos:valorar')
  valorar(
    @Param('id', { schema: idSchema }) id: string,
    @Body({ schema: valorarDanoSchema }) pedido: ValorarDano,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.danos.valorar(usuario, id, pedido.valor);
  }

  @Post(':id/descartar')
  @HttpCode(200)
  @RequierePermiso('danos:valorar')
  descartar(
    @Param('id', { schema: idSchema }) id: string,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.danos.descartar(usuario, id);
  }
}
