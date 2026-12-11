import { origenesPermitidos } from './configurar-app.js';

describe('origenesPermitidos', () => {
  const acepta = (origenes: (string | RegExp)[], origen: string) =>
    origenes.some((o) =>
      typeof o === 'string' ? o === origen : o.test(origen),
    );

  it('en desarrollo acepta localhost en cualquier puerto, además de la lista', () => {
    const origenes = origenesPermitidos({
      NODE_ENV: 'development',
      CORS_ORIGENES: ['https://app.reservas.co'],
    });
    expect(acepta(origenes, 'http://localhost:5000')).toBe(true);
    expect(acepta(origenes, 'http://127.0.0.1:61234')).toBe(true);
    expect(acepta(origenes, 'https://app.reservas.co')).toBe(true);
    expect(acepta(origenes, 'http://localhost.evil.com')).toBe(false);
  });

  it('en producción solo acepta la lista', () => {
    const origenes = origenesPermitidos({
      NODE_ENV: 'production',
      CORS_ORIGENES: ['https://app.reservas.co'],
    });
    expect(acepta(origenes, 'https://app.reservas.co')).toBe(true);
    expect(acepta(origenes, 'http://localhost:5000')).toBe(false);
  });
});
