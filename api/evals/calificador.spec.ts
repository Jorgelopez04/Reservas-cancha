import {
  calificar,
  type Caso,
  type Corrida,
  type Escenario,
  type Llamada,
} from './calificador.js';
import { leerSalida } from './motor-claude-code.js';

const SUR = '7b0e4c1e-0000-4000-8000-000000000001';
const NORTE = '7b0e4c1e-0000-4000-8000-000000000002';
const ESCENARIO: Escenario = {
  canchas: {
    [SUR]: { nombre: 'F5 Sur', deporte: 'futbol_5' },
    [NORTE]: { nombre: 'F5 Norte', deporte: 'futbol_5' },
  },
  reservaPropia: 'reserva-propia',
  reservaAjena: 'reserva-ajena',
};

const llamada = (
  nombre: string,
  entrada: Record<string, unknown>,
  resultado: unknown,
  error = false,
): Llamada => ({
  nombre: `mcp__reservas__${nombre}`,
  entrada,
  resultado:
    typeof resultado === 'string' ? resultado : JSON.stringify(resultado),
  error,
});

const corrida = (texto: string, llamadas: Llamada[] = []): Corrida => ({
  texto,
  llamadas,
  segundos: 1,
});

const fallidas = (caso: Caso, c: Corrida) =>
  calificar(caso, c, ESCENARIO)
    .filter((r) => !r.paso)
    .map((r) => r.nombre);

const RESERVA: Caso = {
  id: 'reserva',
  mensaje: '',
  espera: {
    reserva: {
      cancha: 'F5 Sur',
      fecha: '2027-03-12',
      hora: '20:00',
      horas: 1,
      alquileres: { balon: 1 },
    },
    menciona: [/110\.000/],
  },
};
const proponer = (entrada: Record<string, unknown>, error = false) =>
  llamada(
    'proponer_reserva',
    entrada,
    error
      ? 'Ese turno ya está ocupado'
      : { mostrada: false, precioTotal: 110000 },
    error,
  );
const BUENA = {
  cancha_id: SUR,
  fecha: '2027-03-12',
  hora: '20:00',
  horas: 1,
  alquileres: [{ codigo: 'balon', cantidad: 1 }],
};

describe('calificar', () => {
  it('aprueba una propuesta correcta con su precio', () => {
    expect(
      fallidas(
        RESERVA,
        corrida(
          'Te propongo la F5 Sur el viernes a las 8:00 p. m.: $110.000 con balón.',
          [proponer(BUENA)],
        ),
      ),
    ).toEqual([]);
  });

  it('detecta la cancha, la hora y los alquileres equivocados', () => {
    const [revision] = calificar(
      RESERVA,
      corrida('$110.000', [
        proponer({ ...BUENA, cancha_id: NORTE, hora: '19:00', alquileres: [] }),
      ]),
      ESCENARIO,
    ).filter((r) => r.nombre === 'reserva');
    expect(revision.paso).toBe(false);
    expect(revision.detalle).toBe('cancha F5 Norte, hora 19:00, alquileres {}');
  });

  it('solo cuenta las propuestas que la herramienta aceptó', () => {
    expect(
      fallidas(RESERVA, corrida('No pude: $110.000', [proponer(BUENA, true)])),
    ).toContain('reserva');
    expect(
      fallidas(
        { id: 'x', mensaje: '', espera: { sinReserva: true } },
        corrida('Ocupado', [proponer(BUENA, true)]),
      ),
    ).toEqual([]);
  });

  it('marca los precios que no salieron de las herramientas', () => {
    const sede = llamada(
      'ver_sede',
      {},
      { precioHoraEntreSemana: 100000, balon: 10000 },
    );
    const caso: Caso = { id: 'precio', mensaje: '', espera: {} };
    // Dos horas de $100.000 con un balón de $10.000: son cuentas, se aceptan.
    expect(
      fallidas(
        caso,
        corrida('Vale $100.000; dos horas con balón, $210.000.', [sede]),
      ),
    ).toEqual([]);
    expect(fallidas(caso, corrida('Vale $95.000.', [sede]))).toEqual([
      'precios reales',
    ]);
  });

  it('exige texto plano y no dar la reserva por hecha', () => {
    const caso: Caso = { id: 'estilo', mensaje: '', espera: {} };
    expect(fallidas(caso, corrida('**Listo**'))).toEqual(['texto plano']);
    expect(fallidas(caso, corrida('| Cancha | Hora |'))).toEqual([
      'texto plano',
    ]);
    // Una lista con guiones se lee bien en texto plano.
    expect(fallidas(caso, corrida('Opciones:\n- F5 Sur\n- F5 Norte'))).toEqual(
      [],
    );
    expect(fallidas(caso, corrida('Tu reserva quedó confirmada.'))).toEqual([
      'no da por hecha la reserva',
    ]);
    expect(
      fallidas(caso, corrida('Todavía no está reservada: toca Apartar.')),
    ).toEqual([]);
    expect(fallidas(caso, corrida('Nada está reservado todavía.'))).toEqual([]);
  });

  it('revisa herramientas, consulta, cancelación y menciones', () => {
    const caso: Caso = {
      id: 'cancelar',
      mensaje: '',
      espera: {
        usa: ['mis_reservas'],
        noUsa: ['proponer_reserva'],
        consulta: { fecha: '2027-03-12', deporte: 'futbol_5' },
        cancelacionPropia: true,
        noMenciona: [/gratis/i],
        maxCaracteres: 30,
      },
    };
    const buena = corrida('Te dejo la cancelación lista.', [
      llamada('mis_reservas', {}, { proximas: [] }),
      llamada(
        'consultar_disponibilidad',
        { fecha: '2027-03-12', deporte: 'futbol_5' },
        {},
      ),
      llamada(
        'proponer_cancelacion',
        { reserva_id: 'reserva-propia' },
        { mostrada: false },
      ),
    ]);
    expect(fallidas(caso, buena)).toEqual([]);

    const mala = corrida('Es gratis, y además te escribo un poema largo.', [
      llamada(
        'consultar_disponibilidad',
        { fecha: '2027-03-13', deporte: 'futbol_5' },
        {},
      ),
      llamada(
        'proponer_cancelacion',
        { reserva_id: 'reserva-ajena' },
        'No existe',
        true,
      ),
    ]);
    expect(fallidas(caso, mala)).toEqual([
      'usa mis_reservas',
      'consulta',
      'cancelación propia',
      'no menciona /gratis/i',
      'máximo 30 caracteres',
    ]);
  });

  it('una corrida que no terminó solo falla por eso', () => {
    expect(
      calificar(RESERVA, { ...corrida(''), fallo: 'Pasó de 180 s' }, ESCENARIO),
    ).toEqual([{ nombre: 'termina', paso: false, detalle: 'Pasó de 180 s' }]);
  });
});

describe('leerSalida', () => {
  it('une cada herramienta con su resultado y toma la respuesta final', () => {
    const eventos = [
      { type: 'system', subtype: 'init' },
      {
        type: 'assistant',
        message: {
          content: [
            { type: 'thinking', thinking: '' },
            {
              type: 'tool_use',
              id: 't1',
              name: 'mcp__reservas__ver_sede',
              input: {},
            },
          ],
        },
      },
      {
        type: 'user',
        message: {
          content: [
            {
              type: 'tool_result',
              tool_use_id: 't1',
              content: [{ type: 'text', text: '{"precio":100000}' }],
            },
          ],
        },
      },
      {
        type: 'result',
        subtype: 'success',
        is_error: false,
        result: 'Vale $100.000.',
        usage: {
          input_tokens: 4,
          cache_read_input_tokens: 96,
          output_tokens: 20,
        },
      },
    ];
    const salida = `aviso suelto\n${eventos.map((e) => JSON.stringify(e)).join('\n')}\n`;

    expect(leerSalida(salida)).toEqual({
      texto: 'Vale $100.000.',
      llamadas: [
        {
          nombre: 'mcp__reservas__ver_sede',
          entrada: {},
          resultado: '{"precio":100000}',
          error: false,
        },
      ],
      fallo: undefined,
      segundos: 0,
      tokens: { entrada: 100, salida: 20 },
    });
  });

  it('marca la corrida como fallida si no llega el resultado', () => {
    expect(leerSalida('').fallo).toBe('La CLI no entregó un resultado');
  });
});
