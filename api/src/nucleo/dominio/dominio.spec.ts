import { desglosar } from './cotizacion.js';
import { estadoDeBloques } from './disponibilidad.js';
import { RegistroDeNegocios } from './registro-de-negocios.js';
import type { ReglasDeNegocio } from './reglas-de-negocio.js';
import {
  diaDeLaSemana,
  fechaLocal,
  instanteLocal,
  sumarDias,
} from './tiempo.js';
import { tipoDeDia } from './tipo-de-dia.js';

const BOGOTA = 'America/Bogota';

describe('tiempo local de la sede', () => {
  it('convierte una hora de Bogotá a UTC (UTC-5)', () => {
    expect(instanteLocal('2027-03-10', 6 * 60, BOGOTA).toISOString()).toBe(
      '2027-03-10T11:00:00.000Z',
    );
    expect(instanteLocal('2027-03-10', 23 * 60, BOGOTA).toISOString()).toBe(
      '2027-03-11T04:00:00.000Z',
    );
  });

  it('respeta el horario de verano en zonas que lo tienen', () => {
    // Madrid: UTC+1 en invierno, UTC+2 en verano.
    expect(
      instanteLocal('2027-01-15', 10 * 60, 'Europe/Madrid').toISOString(),
    ).toBe('2027-01-15T09:00:00.000Z');
    expect(
      instanteLocal('2027-07-15', 10 * 60, 'Europe/Madrid').toISOString(),
    ).toBe('2027-07-15T08:00:00.000Z');
  });

  it('da la fecha local de un instante', () => {
    expect(fechaLocal(new Date('2027-03-11T03:00:00Z'), BOGOTA)).toBe(
      '2027-03-10',
    );
  });

  it('suma días cruzando meses y años', () => {
    expect(sumarDias('2027-03-10', 30)).toBe('2027-04-09');
    expect(sumarDias('2027-12-20', 30)).toBe('2028-01-19');
  });

  it('sabe el día de la semana', () => {
    expect(diaDeLaSemana('2027-03-13')).toBe(6); // sábado
    expect(diaDeLaSemana('2027-03-14')).toBe(0); // domingo
  });
});

describe('tipo de día', () => {
  it('entre semana, fin de semana y festivo', () => {
    expect(tipoDeDia('2027-03-11', false)).toBe('entre_semana');
    expect(tipoDeDia('2027-03-13', false)).toBe('fin_de_semana_festivo');
    expect(tipoDeDia('2027-03-22', true)).toBe('fin_de_semana_festivo');
  });
});

describe('estado de los bloques', () => {
  const bloque = (hora: number) => ({
    hora: `${hora}:00`,
    inicio: new Date(Date.UTC(2027, 2, 10, hora)),
    fin: new Date(Date.UTC(2027, 2, 10, hora + 1)),
  });

  it('marca pasado, ocupado y libre', () => {
    const ahora = new Date(Date.UTC(2027, 2, 10, 12, 30));
    const ocupacion = {
      inicio: new Date(Date.UTC(2027, 2, 10, 14)),
      fin: new Date(Date.UTC(2027, 2, 10, 16)),
    };

    const estados = estadoDeBloques(
      [12, 13, 14, 15, 16].map(bloque),
      [ocupacion],
      ahora,
    ).map((b) => b.estado);

    expect(estados).toEqual(['pasado', 'libre', 'ocupado', 'ocupado', 'libre']);
  });
});

describe('desglose de precio', () => {
  it('suma recurso y alquileres por reserva', () => {
    const desglose = desglosar(300000, [
      { codigo: 'balon', nombre: 'Balón', cantidad: 2, precioUnitario: 10000 },
      { codigo: 'petos', nombre: 'Petos', cantidad: 1, precioUnitario: 5000 },
    ]);

    expect(desglose.precioAlquileres).toBe(25000);
    expect(desglose.precioTotal).toBe(325000);
    expect(desglose.alquileres[0].subtotal).toBe(20000);
  });
});

describe('registro de negocios', () => {
  it('elige la estrategia por negocio y falla si no existe', () => {
    const canchas = { negocio: 'canchas' } as ReglasDeNegocio;
    const registro = new RegistroDeNegocios([canchas]);

    expect(registro.para('canchas')).toBe(canchas);
    expect(() => registro.para('parqueaderos')).toThrow(/parqueaderos/);
  });
});
