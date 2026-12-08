import type { Bloque, Intervalo } from './reglas-de-negocio.js';

/**
 * - libre: se puede reservar.
 * - ocupado: lo cruza una reserva vigente.
 * - pasado: ya empezó o terminó; no se reserva.
 */
export type EstadoBloque = 'libre' | 'ocupado' | 'pasado';

export function seSolapan(a: Intervalo, b: Intervalo): boolean {
  return a.inicio < b.fin && b.inicio < a.fin;
}

export function estadoDeBloques(
  bloques: Bloque[],
  ocupaciones: Intervalo[],
  ahora: Date,
): (Bloque & { estado: EstadoBloque })[] {
  return bloques.map((bloque) => {
    let estado: EstadoBloque = 'libre';
    if (bloque.inicio <= ahora) estado = 'pasado';
    else if (ocupaciones.some((o) => seSolapan(bloque, o))) estado = 'ocupado';
    return { ...bloque, estado };
  });
}
