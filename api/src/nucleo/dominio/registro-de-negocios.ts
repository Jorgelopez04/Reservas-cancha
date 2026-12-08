import type { ReglasDeNegocio } from './reglas-de-negocio.js';

/** Elige la estrategia según el negocio del tipo de recurso. */
export class RegistroDeNegocios {
  private readonly porNegocio: Map<string, ReglasDeNegocio>;

  constructor(estrategias: ReglasDeNegocio[]) {
    this.porNegocio = new Map(estrategias.map((e) => [e.negocio, e]));
  }

  para(negocio: string): ReglasDeNegocio {
    const reglas = this.porNegocio.get(negocio);
    if (!reglas) {
      throw new Error(`No hay reglas registradas para el negocio "${negocio}"`);
    }
    return reglas;
  }
}
