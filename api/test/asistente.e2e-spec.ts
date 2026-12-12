import type Anthropic from '@anthropic-ai/sdk';
import { ServiceUnavailableException } from '@nestjs/common';
import {
  type AppDePrueba,
  crearAppDePrueba,
  ModeloFalso,
} from './soporte/app-de-prueba.js';

/**
 * Paso 14: el asistente de IA, con un modelo falso que responde lo que cada
 * prueba encola. Reloj fijo el miércoles 10 de marzo de 2027 a las 10:00
 * (Bogotá). El viernes 12 es día entre semana: Fútbol 5 vale $100.000.
 */
const AHORA = new Date('2027-03-10T15:00:00Z');
const como = (token: string) => ({ Authorization: `Bearer ${token}` });

type Resultado = Anthropic.ToolResultBlockParam;

describe('Asistente de IA (e2e)', () => {
  let prueba: AppDePrueba;
  let cancha: string;
  const http = () => prueba.http();
  const enviar = (token: string, cuerpo: object) =>
    http().post('/api/asistente/mensajes').set(como(token)).send(cuerpo);

  /** Resultados de herramientas que recibió el modelo en la vuelta `n`. */
  const resultadosEnVuelta = (n: number): Resultado[] => {
    const ultimo = prueba.modelo.pedidos[n].messages.at(-1)!;
    return ultimo.content as Resultado[];
  };

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    prueba.festivos.porAnio.set(2027, [
      { fecha: '2027-03-22', nombre: 'Día de San José' },
    ]);
    const { rows } = await prueba.pg.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select (select id from sedes limit 1), id, 'F5 - Asistente'
       from tipos_recurso where codigo = 'futbol_5' returning id`,
    );
    cancha = rows[0].id;
  });

  beforeEach(() => {
    prueba.reloj.fijo = AHORA;
    prueba.modelo.respuestas.length = 0;
    prueba.modelo.pedidos.length = 0;
  });

  afterAll(() => prueba.cerrar());

  it('consulta, propone la reserva con su precio y no reserva nada', async () => {
    const cliente = await prueba.crearUsuario('Laura');
    prueba.modelo.respuestas.push(
      () =>
        ModeloFalso.herramienta('consultar_disponibilidad', {
          fecha: '2027-03-12',
          deporte: 'futbol_5',
        }),
      () =>
        ModeloFalso.herramienta('proponer_reserva', {
          cancha_id: cancha,
          fecha: '2027-03-12',
          hora: '19:00',
          horas: 1,
          alquileres: [{ codigo: 'balon', cantidad: 1 }],
        }),
      () => ModeloFalso.texto('Te dejé la reserva lista: toca "Apartar".'),
    );

    const { body } = await enviar(cliente.token, {
      texto: 'Quiero fútbol 5 el viernes a las 7 de la noche con balón',
    }).expect(200);

    expect(body.respuesta).toBe('Te dejé la reserva lista: toca "Apartar".');
    expect(body.propuestas).toEqual([
      expect.objectContaining({
        tipo: 'reserva',
        recursoId: cancha,
        cancha: 'F5 - Asistente',
        deporte: { codigo: 'futbol_5', nombre: 'Fútbol 5' },
        fecha: '2027-03-12',
        hora: '19:00',
        horas: 1,
        alquileres: [{ codigo: 'balon', nombre: 'Balón', cantidad: 1 }],
        precioTotal: 110000,
      }),
    ]);

    // El modelo recibe la fecha de la sede y el resultado de la herramienta.
    const primero = prueba.modelo.pedidos[0].messages[0];
    expect((primero.content as Anthropic.TextBlockParam[])[0].text).toMatch(
      /^\[Hoy es miércoles 2027-03-10, son las 10:00 en la sede\]\nQuiero/,
    );
    const [disponibilidad] = resultadosEnVuelta(1);
    expect(disponibilidad.is_error).toBeUndefined();
    const datos = JSON.parse(disponibilidad.content as string);
    expect(datos.precioHora).toBe(100000);
    expect(
      datos.canchas.find((c: { id: string }) => c.id === cancha).horasLibres,
    ).toContain('19:00');

    // Proponer no aparta el turno.
    const { rows } = await prueba.pg.query(
      'select id from reservas where cliente_id = $1',
      [cliente.id],
    );
    expect(rows).toHaveLength(0);

    // Se guarda el turno completo: pregunta, 2 herramientas y respuesta.
    const { rows: mensajes } = await prueba.pg.query<{ rol: string }>(
      `select rol from asistente_mensajes
       where conversacion_id = $1 order by id`,
      [body.conversacionId],
    );
    expect(mensajes.map((m) => m.rol)).toEqual([
      'user',
      'assistant',
      'user',
      'assistant',
      'user',
      'assistant',
    ]);
  });

  it('sigue la conversación con todo el historial, solo para su dueño', async () => {
    const cliente = await prueba.crearUsuario('Pedro');
    const otro = await prueba.crearUsuario('Ana');
    prueba.modelo.respuestas.push(
      () => ModeloFalso.herramienta('ver_sede', {}),
      () => ModeloFalso.texto('Abrimos de 6:00 a 22:00.'),
    );
    const { body: primero } = await enviar(cliente.token, {
      texto: '¿A qué hora abren?',
    }).expect(200);

    const { body: segundo } = await enviar(cliente.token, {
      conversacionId: primero.conversacionId,
      texto: 'Gracias',
    }).expect(200);

    expect(segundo.conversacionId).toBe(primero.conversacionId);
    const ultimo = prueba.modelo.pedidos.at(-1)!;
    // 4 mensajes del primer turno + el nuevo.
    expect(ultimo.messages).toHaveLength(5);
    expect(ultimo.messages[1].content).toEqual(
      expect.arrayContaining([expect.objectContaining({ name: 'ver_sede' })]),
    );

    await enviar(otro.token, {
      conversacionId: primero.conversacionId,
      texto: 'Hola',
    }).expect(404);
  });

  it('un turno ocupado o un argumento inválido vuelve al modelo como error', async () => {
    const dueno = await prueba.crearUsuario('Dueño del turno');
    await http()
      .post('/api/reservas')
      .set(como(dueno.token))
      .send({ recursoId: cancha, fecha: '2027-03-12', hora: '20:00', horas: 1 })
      .expect(201);
    const cliente = await prueba.crearUsuario('Camilo');
    prueba.modelo.respuestas.push(
      () =>
        ModeloFalso.herramienta('proponer_reserva', {
          cancha_id: cancha,
          fecha: '2027-03-12',
          hora: '20:00',
          horas: 1,
          alquileres: [],
        }),
      () =>
        ModeloFalso.herramienta('consultar_disponibilidad', {
          fecha: 'el viernes',
          deporte: 'futbol_5',
        }),
      () => ModeloFalso.texto('Ese turno ya está tomado.'),
    );

    const { body } = await enviar(cliente.token, {
      texto: 'Resérvame el viernes a las 8 p. m.',
    }).expect(200);

    expect(body.propuestas).toEqual([]);
    const [ocupado] = resultadosEnVuelta(1);
    expect(ocupado.is_error).toBe(true);
    expect(ocupado.content).toMatch(/ocupado/);
    const [invalido] = resultadosEnVuelta(2);
    expect(invalido.is_error).toBe(true);
    expect(invalido.content).toMatch(/Argumentos inválidos/);
  });

  it('propone cancelar una reserva propia con lo que se devolvería', async () => {
    const cliente = await prueba.crearUsuario('Marta');
    const { body: reserva } = await http()
      .post('/api/reservas')
      .set(como(cliente.token))
      .send({ recursoId: cancha, fecha: '2027-03-13', hora: '09:00', horas: 1 })
      .expect(201);
    prueba.modelo.respuestas.push(
      () => ModeloFalso.herramienta('mis_reservas', {}),
      () =>
        ModeloFalso.herramienta('proponer_cancelacion', {
          reserva_id: reserva.id,
        }),
      () => ModeloFalso.texto('Confírmalo en tu boleto.'),
    );

    const { body } = await enviar(cliente.token, {
      texto: 'Cancela mi reserva del sábado',
    }).expect(200);

    const [mias] = resultadosEnVuelta(1);
    expect(JSON.parse(mias.content as string).proximas).toEqual([
      expect.objectContaining({ id: reserva.id, estado: 'pendiente_pago' }),
    ]);
    expect(body.propuestas).toEqual([
      expect.objectContaining({
        tipo: 'cancelacion',
        reservaId: reserva.id,
        devolucion: 'sin_pago',
        monto: 0,
      }),
    ]);
    // Sigue vigente: cancelar lo confirma el cliente.
    const { rows } = await prueba.pg.query<{ estado: string }>(
      'select estado from reservas where id = $1',
      [reserva.id],
    );
    expect(rows[0].estado).toBe('pendiente_pago');
  });

  it('no deja ver ni proponer sobre reservas de otro cliente', async () => {
    const dueno = await prueba.crearUsuario('Dueña');
    const { body: reserva } = await http()
      .post('/api/reservas')
      .set(como(dueno.token))
      .send({ recursoId: cancha, fecha: '2027-03-13', hora: '11:00', horas: 1 })
      .expect(201);
    const intruso = await prueba.crearUsuario('Intruso');
    prueba.modelo.respuestas.push(
      () =>
        ModeloFalso.herramienta('proponer_cancelacion', {
          reserva_id: reserva.id,
        }),
      () => ModeloFalso.texto('No encontré esa reserva.'),
    );

    const { body } = await enviar(intruso.token, {
      texto: 'Cancela esa reserva',
    }).expect(200);

    expect(body.propuestas).toEqual([]);
    expect(resultadosEnVuelta(1)[0].is_error).toBe(true);
  });

  it('corta el bucle a las 6 vueltas y deja el historial válido', async () => {
    const cliente = await prueba.crearUsuario('Insistente');
    for (let i = 0; i < 10; i++) {
      prueba.modelo.respuestas.push(() =>
        ModeloFalso.herramienta('ver_sede', {}),
      );
    }

    const { body } = await enviar(cliente.token, { texto: 'Hola' }).expect(200);

    expect(prueba.modelo.pedidos).toHaveLength(6);
    expect(body.respuesta).toMatch(/demasiados pasos/);
    const { rows } = await prueba.pg.query<{ rol: string }>(
      `select rol from asistente_mensajes
       where conversacion_id = $1 order by id desc limit 1`,
      [body.conversacionId],
    );
    expect(rows[0].rol).toBe('assistant');
  });

  it('si el modelo se niega, responde un mensaje fijo', async () => {
    const cliente = await prueba.crearUsuario('Curioso');
    prueba.modelo.respuestas.push(() => ModeloFalso.mensaje([], 'refusal'));

    const { body } = await enviar(cliente.token, { texto: 'Algo raro' }).expect(
      200,
    );

    expect(body.respuesta).toMatch(/No puedo ayudarte con eso/);
  });

  it('si el modelo no está disponible, responde 503 y no guarda nada', async () => {
    const cliente = await prueba.crearUsuario('Sin suerte');
    prueba.modelo.respuestas.push(() => {
      throw new ServiceUnavailableException(
        'El asistente no está disponible en este momento',
      );
    });

    await enviar(cliente.token, { texto: 'Hola' }).expect(503);

    const { rows } = await prueba.pg.query(
      'select id from asistente_conversaciones where usuario_id = $1',
      [cliente.id],
    );
    expect(rows).toHaveLength(0);
  });

  it('pone un límite de mensajes por día', async () => {
    const cliente = await prueba.crearUsuario('Conversador');
    await prueba.pg.query(
      `with c as (
         insert into asistente_conversaciones (usuario_id) values ($1)
         returning id
       )
       insert into asistente_mensajes
         (conversacion_id, rol, contenido, escrito_por_usuario, creado_en)
       select c.id, 'user', '[]'::jsonb, true, $2::timestamptz
       from c, generate_series(1, 40)`,
      [cliente.id, new Date(AHORA.getTime() - 3_600_000)],
    );

    const { body } = await enviar(cliente.token, { texto: 'Hola' }).expect(429);
    expect(body.message).toMatch(/límite de 40 mensajes/);

    // Al día siguiente vuelve a poder.
    prueba.reloj.fijo = new Date(AHORA.getTime() + 24 * 3_600_000);
    await enviar(cliente.token, { texto: 'Hola' }).expect(200);
  });

  it('valida el texto y solo lo usa el cliente', async () => {
    const cliente = await prueba.crearUsuario('Breve');
    await enviar(cliente.token, { texto: '   ' }).expect(400);
    await enviar(cliente.token, { texto: 'a'.repeat(1001) }).expect(400);

    const admin = await prueba.crearUsuario('Admin', 'admin');
    const coordinador = await prueba.crearUsuario('Coord', 'coordinador');
    await enviar(admin.token, { texto: 'Hola' }).expect(403);
    await enviar(coordinador.token, { texto: 'Hola' }).expect(403);
    await http()
      .post('/api/asistente/mensajes')
      .send({ texto: 'Hola' })
      .expect(401);
  });
});
