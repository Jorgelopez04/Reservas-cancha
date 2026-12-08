import {
  type ArgumentsHost,
  Catch,
  type ExceptionFilter,
  HttpStatus,
} from '@nestjs/common';
import type { Response } from 'express';
import { ReglaIncumplida } from '../nucleo/dominio/errores.js';

/**
 * El dominio no sabe de HTTP: lanza `ReglaIncumplida`. Este filtro la
 * convierte en 422 con el código de la regla, para que la app pueda
 * mostrar un mensaje claro.
 */
@Catch(ReglaIncumplida)
export class FiltroReglasIncumplidas implements ExceptionFilter {
  catch(error: ReglaIncumplida, host: ArgumentsHost) {
    host
      .switchToHttp()
      .getResponse<Response>()
      .status(HttpStatus.UNPROCESSABLE_ENTITY)
      .json({
        statusCode: HttpStatus.UNPROCESSABLE_ENTITY,
        error: 'Unprocessable Entity',
        message: error.message,
        regla: error.regla,
      });
  }
}
