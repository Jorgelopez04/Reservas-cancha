import { anioActual, fechaEnZonaNegocio, horaCorta } from './fechas.js';

describe('fechas en la zona del negocio', () => {
  it('usa la fecha de Bogotá, no la de UTC', () => {
    // 1 de enero a las 03:00 UTC sigue siendo 31 de diciembre en Bogotá.
    const instante = new Date('2027-01-01T03:00:00Z');

    expect(fechaEnZonaNegocio(instante)).toBe('2026-12-31');
    expect(anioActual(instante)).toBe(2026);
  });

  it('recorta los segundos de una hora', () => {
    expect(horaCorta('06:00:00')).toBe('06:00');
  });
});
