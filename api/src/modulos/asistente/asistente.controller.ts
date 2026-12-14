import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Throttle } from '@nestjs/throttler';
import { UsuarioActual } from '../auth/decoradores.js';
import type { UsuarioAutenticado } from '../auth/usuario-autenticado.js';
import { RequierePermiso } from '../permisos/decoradores.js';
import {
  type MensajeAsistente,
  mensajeAsistenteSchema,
} from './asistente.schemas.js';
import { AsistenteService } from './asistente.service.js';

@ApiTags('asistente')
@ApiBearerAuth()
@Controller('asistente')
export class AsistenteController {
  constructor(private readonly asistente: AsistenteService) {}

  /**
   * Un mensaje del cliente al asistente. Responde con el texto y las
   * propuestas (reservas o cancelaciones) que el cliente puede confirmar.
   */
  @Post('mensajes')
  // Cada mensaje llama a un modelo de lenguaje: más estricto que el resto,
  // además del límite diario (ASISTENTE_MENSAJES_POR_DIA).
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @HttpCode(200)
  @RequierePermiso('asistente:usar')
  enviar(
    @Body({ schema: mensajeAsistenteSchema }) mensaje: MensajeAsistente,
    @UsuarioActual() usuario: UsuarioAutenticado,
  ) {
    return this.asistente.responder(usuario, mensaje);
  }
}
