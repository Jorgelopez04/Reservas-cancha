import {
  Injectable,
  Logger,
  type OnApplicationBootstrap,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Cron } from '@nestjs/schedule';
import { anioActual } from '../../comun/fechas.js';
import { type Entorno, ZONA_HORARIA_NEGOCIO } from '../../config/entorno.js';
import { FestivosService } from './festivos.service.js';

/**
 * Mantiene los festivos al día sin que nadie tenga que acordarse:
 * - al arrancar, descarga el año actual y el siguiente si faltan;
 * - cada 1 de diciembre, vuelve a descargar ambos (así el año nuevo ya está
 *   cuando se abren las reservas a 30 días).
 * Si Nager falla, se registra y la API sigue funcionando; el año se intenta
 * de nuevo la próxima vez que se necesite.
 */
@Injectable()
export class SincronizacionFestivos implements OnApplicationBootstrap {
  private readonly logger = new Logger(SincronizacionFestivos.name);

  constructor(
    private readonly festivos: FestivosService,
    private readonly config: ConfigService<Entorno, true>,
  ) {}

  onApplicationBootstrap() {
    if (!this.config.get('FESTIVOS_SINCRONIZAR_AL_ARRANCAR', { infer: true })) {
      return;
    }
    // No se espera: el arranque no depende de que Nager responda.
    void this.paraCadaAnio((anio) => this.festivos.asegurarAnio(anio));
  }

  @Cron('0 3 1 12 *', {
    name: 'festivos-anuales',
    timeZone: ZONA_HORARIA_NEGOCIO,
  })
  async sincronizacionAnual() {
    await this.paraCadaAnio((anio) => this.festivos.sincronizar(anio));
  }

  private async paraCadaAnio(accion: (anio: number) => Promise<unknown>) {
    const actual = anioActual();
    for (const anio of [actual, actual + 1]) {
      try {
        await accion(anio);
      } catch {
        this.logger.warn(`Los festivos de ${anio} quedan pendientes`);
      }
    }
  }
}
