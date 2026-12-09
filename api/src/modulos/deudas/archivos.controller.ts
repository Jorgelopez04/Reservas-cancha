import { Controller, Get, HttpCode, Put, Req, Res } from '@nestjs/common';
import { ApiExcludeController } from '@nestjs/swagger';
import { receiveSignedUpload, serveSignedUrl, Storage } from '@nestjs/storage';
import type { Request, Response } from 'express';
import { DISCO_EVIDENCIAS } from '../../config/almacenamiento.js';
import { Public } from '../auth/decoradores.js';

/**
 * Solo con el almacén local (desarrollo y pruebas): recibe y sirve las
 * fotos de las URLs firmadas. La firma es la autorización: vale para un
 * archivo, un método, un tipo y un tamaño, y vence en minutos. Con Supabase
 * Storage las URLs apuntan al bucket y estas rutas responden 404.
 */
@ApiExcludeController()
@Public()
@Controller('archivos/evidencias')
export class ArchivosController {
  constructor(private readonly storage: Storage) {}

  @Put()
  @HttpCode(200)
  async subir(
    @Req() peticion: Request,
    @Res({ passthrough: true }) respuesta: Response,
  ) {
    const { key, size } = await receiveSignedUpload(
      this.storage.disk(DISCO_EVIDENCIAS),
      { req: peticion, res: respuesta },
    );
    return { key, size };
  }

  @Get()
  descargar(
    @Req() peticion: Request,
    @Res({ passthrough: true }) respuesta: Response,
  ) {
    return serveSignedUrl(this.storage.disk(DISCO_EVIDENCIAS), {
      req: peticion,
      res: respuesta,
    });
  }
}
