import { marcasPosibles, validarMarcaDeAsistencia } from './asistencia.js';
import { ReglaIncumplida } from './errores.js';

const TOLERANCIA = 15 * 60_000;
const inicio = new Date('2027-03-10T23:00:00Z');
const fin = new Date('2027-03-11T00:00:00Z');
const minuto = (m: number) => new Date(inicio.getTime() + m * 60_000);
const confirmada = { estado: 'confirmada' as const, inicio, fin };

function reglaDe(accion: () => void): string | null {
  try {
    accion();
    return null;
  } catch (error) {
    if (error instanceof ReglaIncumplida) return error.regla;
    throw error;
  }
}

describe('Marca de asistencia', () => {
  it('"llegó" se marca desde el inicio hasta antes del fin', () => {
    expect(
      reglaDe(() =>
        validarMarcaDeAsistencia(confirmada, true, minuto(0), TOLERANCIA),
      ),
    ).toBeNull();
    expect(
      reglaDe(() =>
        validarMarcaDeAsistencia(confirmada, true, minuto(59), TOLERANCIA),
      ),
    ).toBeNull();
    expect(
      reglaDe(() =>
        validarMarcaDeAsistencia(confirmada, true, minuto(-1), TOLERANCIA),
      ),
    ).toBe('turno_no_empieza');
    expect(
      reglaDe(() =>
        validarMarcaDeAsistencia(confirmada, true, minuto(60), TOLERANCIA),
      ),
    ).toBe('turno_terminado');
  });

  it('"no llegó" solo cuando pasan los 15 minutos de tolerancia', () => {
    expect(
      reglaDe(() =>
        validarMarcaDeAsistencia(confirmada, false, minuto(14), TOLERANCIA),
      ),
    ).toBe('tolerancia');
    expect(
      reglaDe(() =>
        validarMarcaDeAsistencia(confirmada, false, minuto(15), TOLERANCIA),
      ),
    ).toBeNull();
  });

  it('se corrige dentro del turno, pero no se marca una reserva sin pagar o cancelada', () => {
    for (const estado of ['asistio', 'no_asistio'] as const) {
      expect(
        reglaDe(() =>
          validarMarcaDeAsistencia(
            { ...confirmada, estado },
            estado === 'no_asistio',
            minuto(20),
            TOLERANCIA,
          ),
        ),
      ).toBeNull();
    }
    for (const estado of ['pendiente_pago', 'cancelada', 'expirada'] as const) {
      expect(
        reglaDe(() =>
          validarMarcaDeAsistencia(
            { ...confirmada, estado },
            true,
            minuto(5),
            TOLERANCIA,
          ),
        ),
      ).toBe('no_marcable');
    }
  });

  it('resume qué puede marcar el coordinador en cada momento', () => {
    expect(marcasPosibles(confirmada, minuto(-5), TOLERANCIA)).toEqual({
      llego: false,
      noLlego: false,
    });
    expect(marcasPosibles(confirmada, minuto(5), TOLERANCIA)).toEqual({
      llego: true,
      noLlego: false,
    });
    expect(marcasPosibles(confirmada, minuto(30), TOLERANCIA)).toEqual({
      llego: true,
      noLlego: true,
    });
  });
});
