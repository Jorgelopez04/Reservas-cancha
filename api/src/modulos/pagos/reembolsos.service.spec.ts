import { ErrorPasarela } from './pasarela.js';
import {
  esFalloDefinitivo,
  esperaTrasFallo,
  estadoDeReembolso,
} from './reembolsos.service.js';

describe('Política de reembolsos', () => {
  it('solo APPROVED cuenta como devuelto; PENDING y PROCESSING siguen en curso', () => {
    expect(estadoDeReembolso('APPROVED')).toBe('aprobado');
    for (const estado of ['DECLINED', 'CANCELLED', 'ERROR'] as const) {
      expect(estadoDeReembolso(estado)).toBe('rechazado');
    }
    expect(estadoDeReembolso('PENDING')).toBeNull();
    expect(estadoDeReembolso('PROCESSING')).toBeNull();
  });

  it('reintenta los fallos de red, los 5xx y el 422 de un reembolso en proceso', () => {
    expect(esFalloDefinitivo(new Error('socket hang up'))).toBe(false);
    expect(esFalloDefinitivo(new ErrorPasarela(503))).toBe(false);
    expect(esFalloDefinitivo(new ErrorPasarela(422))).toBe(false);
    expect(esFalloDefinitivo(new ErrorPasarela(429))).toBe(false);
    expect(esFalloDefinitivo(new ErrorPasarela(400))).toBe(true);
    expect(esFalloDefinitivo(new ErrorPasarela(401))).toBe(true);
  });

  it('espera 1, 2, 4… minutos entre intentos, hasta una hora', () => {
    expect(esperaTrasFallo(1)).toBe(60_000);
    expect(esperaTrasFallo(2)).toBe(120_000);
    expect(esperaTrasFallo(4)).toBe(480_000);
    expect(esperaTrasFallo(20)).toBe(3_600_000);
  });
});
