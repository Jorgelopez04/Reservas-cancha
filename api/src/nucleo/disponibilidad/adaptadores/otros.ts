import { Injectable } from '@nestjs/common';
import { FestivosService } from '../../../modulos/festivos/index.js';
import type { CalendarioFestivos } from '../puertos.js';

/** Los festivos salen del módulo de festivos (Nager.Date guardado en la base). */
@Injectable()
export class CalendarioFestivosAdaptador implements CalendarioFestivos {
  constructor(private readonly festivos: FestivosService) {}

  esFestivo(fecha: string): Promise<boolean> {
    return this.festivos.esFestivo(fecha);
  }
}
