import type { TipoDia } from './reglas-de-negocio.js';
import { diaDeLaSemana } from './tiempo.js';

/** Sábado, domingo y festivos usan la tarifa de fin de semana. */
export function tipoDeDia(fecha: string, esFestivo: boolean): TipoDia {
  const dia = diaDeLaSemana(fecha);
  return esFestivo || dia === 0 || dia === 6
    ? 'fin_de_semana_festivo'
    : 'entre_semana';
}
