import { describe, expect, it } from 'vitest';
import {
  ESQUEMAS_DE_EVENTO,
  leerEvento,
  type PayloadDe,
  TEMAS,
  TIPOS_DE_EVENTO,
} from './contrato.js';

const RESERVA_ID = '7d1c2c3e-58f4-4a39-9a43-2f7c1b3c6c11';

function reservaCreada(): PayloadDe<typeof TEMAS.reservaCreada> {
  return {
    reservaId: RESERVA_ID,
    cliente: { nombre: 'Ana', email: 'ana@prueba.co' },
    reserva: {
      cancha: 'Fútbol 5 - Norte',
      deporte: 'futbol',
      inicio: '2027-03-10T23:00:00.000Z',
      fin: '2027-03-11T00:00:00.000Z',
      total: 120_000,
      zona: 'America/Bogota',
      creadaEn: '2027-03-10T15:00:00.000Z',
      pagoVenceEn: null,
    },
  };
}

describe('contrato de eventos', () => {
  it('tiene un esquema por cada tipo de evento, y nada más', () => {
    const alfabetico = (a: string, b: string) => a.localeCompare(b);
    expect(Object.keys(ESQUEMAS_DE_EVENTO).toSorted(alfabetico)).toEqual(
      TIPOS_DE_EVENTO.toSorted(alfabetico),
    );
  });

  it('acepta un evento que cumple y devuelve sus datos', () => {
    expect(leerEvento(TEMAS.reservaCreada, reservaCreada())).toEqual({
      valido: true,
      tema: TEMAS.reservaCreada,
      datos: reservaCreada(),
    });
  });

  it('descarta los campos que no conoce: agregar uno no rompe al lector', () => {
    const leido = leerEvento(TEMAS.reservaCreada, {
      ...reservaCreada(),
      sede: 'Norte',
    });
    expect(leido).toMatchObject({ valido: true, datos: reservaCreada() });
  });

  it('nombra los campos con problemas, sin sus valores', () => {
    const evento = reservaCreada();
    const leido = leerEvento(TEMAS.reservaCreada, {
      ...evento,
      reservaId: 'no-es-un-uuid',
      cliente: { nombre: 'Ana', email: 'ana@prueba.co' },
      reserva: { ...evento.reserva, total: -1, inicio: '10/03/2027' },
    });
    expect(leido).toEqual({
      valido: false,
      problemas: [
        'reservaId: invalid_format',
        'reserva.inicio: invalid_format',
        'reserva.total: too_small',
      ],
    });
    expect(JSON.stringify(leido)).not.toContain('10/03/2027');
  });

  it('rechaza un tipo desconocido y datos que no son un objeto', () => {
    expect(leerEvento('reserva.inventada', {})).toEqual({
      valido: false,
      problemas: ['tipo de evento desconocido'],
    });
    expect(leerEvento(TEMAS.deudaPagada, null)).toEqual({
      valido: false,
      problemas: ['(datos): invalid_type'],
    });
  });

  it('la devolución sin pago siempre es de 0', () => {
    const cancelada = (devolucion: unknown) =>
      leerEvento(TEMAS.reservaCancelada, {
        ...reservaCreada(),
        devolucion,
        motivo: null,
      }).valido;

    expect(cancelada({ tipo: 'total', monto: 120_000 })).toBe(true);
    expect(cancelada({ tipo: 'sin_pago', monto: 0 })).toBe(true);
    expect(cancelada({ tipo: 'sin_pago', monto: 120_000 })).toBe(false);
    expect(cancelada({ tipo: 'parcial', monto: 60_000 })).toBe(false);
  });
});
