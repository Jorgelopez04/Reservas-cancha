import { ReglaIncumplida } from '../../nucleo/dominio/errores.js';
import type {
  HorarioSede,
  Solicitud,
} from '../../nucleo/dominio/reglas-de-negocio.js';
import { ReglasCanchas } from './reglas-canchas.js';

const horario: HorarioSede = {
  zonaHoraria: 'America/Bogota',
  apertura: '06:00',
  cierre: '23:00',
};
// Miércoles 10 de marzo de 2027, 10:00 en Bogotá.
const ahora = new Date('2027-03-10T15:00:00Z');
const reglas = new ReglasCanchas();

function reglaIncumplida(solicitud: Solicitud): string | null {
  try {
    reglas.intervaloDe(solicitud, horario, ahora);
    return null;
  } catch (error) {
    if (error instanceof ReglaIncumplida) return error.regla;
    throw error;
  }
}

describe('Reglas de las canchas', () => {
  it('un día tiene 17 turnos de 1 hora, de 06:00 a 22:00', () => {
    const bloques = reglas.bloquesDelDia('2027-03-11', horario);

    expect(bloques).toHaveLength(17);
    expect(bloques[0].hora).toBe('06:00');
    expect(bloques[0].inicio.toISOString()).toBe('2027-03-11T11:00:00.000Z');
    expect(bloques.at(-1)?.hora).toBe('22:00');
    expect(bloques.at(-1)?.fin.toISOString()).toBe('2027-03-12T04:00:00.000Z');
  });

  it('los turnos siguen el horario de la sede', () => {
    const corto = { ...horario, apertura: '08:00', cierre: '12:00' };

    expect(
      reglas.bloquesDelDia('2027-03-11', corto).map((b) => b.hora),
    ).toEqual(['08:00', '09:00', '10:00', '11:00']);
  });

  it('acepta de 1 a 3 horas en hora en punto dentro del horario', () => {
    const intervalo = reglas.intervaloDe(
      { fecha: '2027-03-11', hora: '20:00', horas: 3 },
      horario,
      ahora,
    );

    expect(intervalo.inicio.toISOString()).toBe('2027-03-12T01:00:00.000Z');
    expect(intervalo.fin.toISOString()).toBe('2027-03-12T04:00:00.000Z');
  });

  it.each([
    [{ fecha: '2027-03-11', hora: '18:30', horas: 1 }, 'hora_en_punto'],
    [{ fecha: '2027-03-11', hora: '18:00', horas: 4 }, 'duracion'],
    [{ fecha: '2027-03-11', hora: '18:00', horas: 0 }, 'duracion'],
    [{ fecha: '2027-03-11', hora: '05:00', horas: 1 }, 'fuera_de_horario'],
    [{ fecha: '2027-03-11', hora: '22:00', horas: 2 }, 'fuera_de_horario'],
    [{ fecha: '2027-03-09', hora: '18:00', horas: 1 }, 'fecha_pasada'],
    [{ fecha: '2027-04-10', hora: '18:00', horas: 1 }, 'fuera_de_antelacion'],
    [{ fecha: '2027-03-10', hora: '10:00', horas: 1 }, 'ya_empezo'],
  ])('rechaza %o por %s', (solicitud, regla) => {
    expect(reglaIncumplida(solicitud)).toBe(regla);
  });

  it('permite hoy si el turno no ha empezado, y hasta 30 días después', () => {
    expect(
      reglaIncumplida({ fecha: '2027-03-10', hora: '11:00', horas: 1 }),
    ).toBeNull();
    expect(
      reglaIncumplida({ fecha: '2027-04-09', hora: '22:00', horas: 1 }),
    ).toBeNull();
  });

  describe('plazo de pago', () => {
    const turno = (inicio: string) => ({
      inicio: new Date(inicio),
      fin: new Date(new Date(inicio).getTime() + 3600_000),
    });

    it('con más de 2 horas de anticipación, vence 2 horas antes del turno', () => {
      expect(
        reglas
          .vencimientoDelPago(turno('2027-03-12T23:00:00Z'), ahora)
          .toISOString(),
      ).toBe('2027-03-12T21:00:00.000Z');
    });

    it('con menos de 2 horas, da 10 minutos para pagar', () => {
      // Ahora son las 10:00; el turno es a las 11:00 (Bogotá).
      expect(
        reglas
          .vencimientoDelPago(turno('2027-03-10T16:00:00Z'), ahora)
          .toISOString(),
      ).toBe('2027-03-10T15:10:00.000Z');
    });

    it('el apartado nunca pasa del inicio del turno', () => {
      const casiYa = new Date('2027-03-10T15:55:00Z');

      expect(
        reglas
          .vencimientoDelPago(turno('2027-03-10T16:00:00Z'), casiYa)
          .toISOString(),
      ).toBe('2027-03-10T16:00:00.000Z');
    });
  });

  it('cobra la tarifa por hora por cada hora', () => {
    expect(
      reglas.precioRecurso(130000, {
        fecha: '2027-03-13',
        hora: '18:00',
        horas: 2,
      }),
    ).toBe(260000);
  });

  describe('devolución al cancelar', () => {
    const reglas = new ReglasCanchas();
    const inicio = new Date('2027-03-12T23:00:00Z');
    const horasAntes = (h: number) =>
      new Date(inicio.getTime() - h * 3_600_000);

    it('devuelve todo con 5 horas o más de anticipación', () => {
      expect(reglas.devuelveAlCancelar(inicio, horasAntes(24))).toBe(true);
      expect(reglas.devuelveAlCancelar(inicio, horasAntes(5))).toBe(true);
    });

    it('no devuelve nada con menos de 5 horas', () => {
      expect(reglas.devuelveAlCancelar(inicio, horasAntes(4.99))).toBe(false);
      expect(reglas.devuelveAlCancelar(inicio, horasAntes(0))).toBe(false);
    });
  });
});
