import { z } from 'zod';

export interface Festivo {
  fecha: string;
  nombre: string;
}

/** De dónde salen los festivos oficiales. En las pruebas se reemplaza. */
export interface FuenteFestivos {
  festivosDe(anio: number, signal?: AbortSignal): Promise<Festivo[]>;
}

export const FUENTE_FESTIVOS = Symbol('FUENTE_FESTIVOS');

/**
 * La fuente respondió con un estado HTTP de error. La propiedad `status`
 * le dice a @nestjs/resilience si reintentar: un 4xx no se repite, un 5xx sí.
 */
export class ErrorFuenteFestivos extends Error {
  constructor(readonly status: number) {
    super(`La fuente de festivos respondió con estado ${status}`);
  }
}

const respuestaNager = z.array(
  z.object({
    date: z.iso.date(),
    localName: z.string().min(1),
    global: z.boolean().nullish(),
  }),
);

/**
 * Cliente de Nager.Date (https://date.nager.at): API pública y gratuita,
 * sin clave, que devuelve los festivos oficiales de un país y un año.
 * Para Colombia ya trae los festivos trasladados al lunes (Ley Emiliani).
 */
export class ClienteNagerDate implements FuenteFestivos {
  constructor(
    private readonly urlBase: string,
    private readonly pais = 'CO',
  ) {}

  async festivosDe(anio: number, signal?: AbortSignal): Promise<Festivo[]> {
    const url = new URL(
      `/api/v3/PublicHolidays/${anio}/${this.pais}`,
      this.urlBase,
    );
    const respuesta = await fetch(url, {
      signal,
      headers: { accept: 'application/json' },
    });
    if (!respuesta.ok) {
      throw new ErrorFuenteFestivos(respuesta.status);
    }

    const festivos = respuestaNager.parse(await respuesta.json());
    return festivos
      .filter((festivo) => festivo.global !== false)
      .map((festivo) => ({ fecha: festivo.date, nombre: festivo.localName }));
  }
}
