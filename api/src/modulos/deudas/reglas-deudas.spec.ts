import { ReglaIncumplida } from '../../nucleo/dominio/errores.js';
import {
  decidirPagoDeDeuda,
  estadoDeDeuda,
  multaDe,
  validarReporteDeDano,
} from './reglas-deudas.js';

const fin = new Date('2027-03-10T23:00:00Z');
const horas = (h: number) => new Date(fin.getTime() + h * 3_600_000);

function reglaDe(accion: () => void): string | null {
  try {
    accion();
    return null;
  } catch (error) {
    if (error instanceof ReglaIncumplida) return error.regla;
    throw error;
  }
}

describe('Reglas de daños y deudas', () => {
  it('el daño se reporta desde el fin del turno y hasta 24 horas después', () => {
    const asistio = { estado: 'asistio' as const, fin };
    expect(reglaDe(() => validarReporteDeDano(asistio, horas(-0.1)))).toBe(
      'turno_en_curso',
    );
    expect(reglaDe(() => validarReporteDeDano(asistio, horas(0)))).toBeNull();
    expect(
      reglaDe(() => validarReporteDeDano(asistio, horas(23.9))),
    ).toBeNull();
    expect(reglaDe(() => validarReporteDeDano(asistio, horas(24)))).toBe(
      'plazo_vencido',
    );
  });

  it('solo en reservas donde el cliente llegó', () => {
    const en = (estado: 'confirmada' | 'no_asistio' | 'cancelada') =>
      reglaDe(() => validarReporteDeDano({ estado, fin }, horas(1)));
    // Una confirmada cuyo turno terminó cuenta como asistió.
    expect(en('confirmada')).toBeNull();
    expect(en('no_asistio')).toBe('no_asistio');
    expect(en('cancelada')).toBe('no_reportable');
  });

  it('la multa es el 20 % del daño', () => {
    expect(multaDe(150_000)).toBe(30_000);
    expect(multaDe(12_345)).toBe(2_469);
  });

  it('una deuda está pendiente hasta su vencimiento, y luego vencida', () => {
    const deuda = { monto: 1, multa: 0, venceEn: fin, pagadaEn: null };
    expect(estadoDeDeuda(deuda, horas(-1))).toBe('pendiente');
    expect(estadoDeDeuda(deuda, horas(0))).toBe('vencida');
    expect(estadoDeDeuda({ ...deuda, pagadaEn: horas(1) }, horas(2))).toBe(
      'pagada',
    );
  });

  describe('cobro aprobado de una deuda', () => {
    const deuda = { monto: 100_000, multa: 0, venceEn: fin, pagadaEn: null };
    const conMulta = { ...deuda, multa: 20_000 };

    it('salda la deuda si cubre el total', () => {
      expect(
        decidirPagoDeDeuda(conMulta, { monto: 120_000, creadoEn: horas(1) }),
      ).toEqual({ accion: 'saldar', quitarMulta: false });
    });

    it('si empezó a pagar antes del vencimiento, salda y quita la multa', () => {
      expect(
        decidirPagoDeDeuda(conMulta, { monto: 100_000, creadoEn: horas(-0.2) }),
      ).toEqual({ accion: 'saldar', quitarMulta: true });
    });

    it('reembolsa un cobro viejo sin la multa, o el de una deuda ya pagada', () => {
      expect(
        decidirPagoDeDeuda(conMulta, { monto: 100_000, creadoEn: horas(1) }),
      ).toEqual({ accion: 'reembolsar', motivo: 'monto_desactualizado' });
      expect(
        decidirPagoDeDeuda(
          { ...deuda, pagadaEn: horas(-1) },
          { monto: 100_000, creadoEn: horas(-2) },
        ),
      ).toEqual({ accion: 'reembolsar', motivo: 'deuda_ya_pagada' });
    });
  });
});
