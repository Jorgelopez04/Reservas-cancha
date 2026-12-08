import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Entorno } from '../../config/entorno.js';
import { FestivosController } from './festivos.controller.js';
import { FestivosRepositorio } from './festivos.repositorio.js';
import { FestivosService } from './festivos.service.js';
import { ClienteNagerDate, FUENTE_FESTIVOS } from './fuente-festivos.js';
import { SincronizacionFestivos } from './sincronizacion-festivos.js';

/**
 * Festivos de Colombia (API Nager.Date) guardados en la base de datos.
 * El cálculo de precios (paso 5) usa `FestivosService.esFestivo`.
 */
@Module({
  controllers: [FestivosController],
  providers: [
    FestivosRepositorio,
    FestivosService,
    SincronizacionFestivos,
    {
      provide: FUENTE_FESTIVOS,
      inject: [ConfigService],
      useFactory: (config: ConfigService<Entorno, true>) =>
        new ClienteNagerDate(config.get('NAGER_DATE_URL', { infer: true })),
    },
  ],
  exports: [FestivosService],
})
export class FestivosModule {}
