import { decidirConfirmacion, estadoDePago } from './decision-de-pago.js';

describe('estadoDePago', () => {
  it('traduce los estados de la pasarela', () => {
    expect(estadoDePago('APPROVED')).toBe('aprobado');
    expect(estadoDePago('DECLINED')).toBe('rechazado');
    expect(estadoDePago('ERROR')).toBe('rechazado');
    expect(estadoDePago('VOIDED')).toBe('anulado');
    expect(estadoDePago('PENDING')).toBeNull();
  });
});

describe('decidirConfirmacion', () => {
  const ahora = new Date('2027-03-10T15:00:00Z');
  const futuro = new Date('2027-03-13T23:00:00Z');
  const reserva = (cambios: object = {}) => ({
    estado: 'pendiente_pago' as const,
    inicio: futuro,
    recursoActivo: true,
    ...cambios,
  });

  it('confirma una pendiente, aunque su plazo haya vencido', () => {
    expect(decidirConfirmacion(reserva(), ahora)).toEqual({
      accion: 'confirmar',
    });
    expect(decidirConfirmacion(reserva({ estado: 'expirada' }), ahora)).toEqual(
      { accion: 'confirmar' },
    );
  });

  it('reembolsa si la reserva ya estaba pagada', () => {
    for (const estado of ['confirmada', 'asistio', 'no_asistio']) {
      expect(decidirConfirmacion(reserva({ estado }), ahora)).toEqual({
        accion: 'reembolsar',
        motivo: 'ya_pagada',
      });
    }
  });

  it('reembolsa una reserva cancelada, que ya empezó o en una cancha inactiva', () => {
    const noPagable = { accion: 'reembolsar', motivo: 'reserva_no_pagable' };
    expect(
      decidirConfirmacion(reserva({ estado: 'cancelada' }), ahora),
    ).toEqual(noPagable);
    expect(decidirConfirmacion(reserva({ inicio: ahora }), ahora)).toEqual(
      noPagable,
    );
    expect(
      decidirConfirmacion(reserva({ recursoActivo: false }), ahora),
    ).toEqual(noPagable);
  });
});
