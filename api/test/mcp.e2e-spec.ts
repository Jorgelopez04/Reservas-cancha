import {
  Client,
  StreamableHTTPClientTransport,
} from '@modelcontextprotocol/client';
import { connectMcpClient } from '@nestjs/mcp/testing';
import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 15: el servidor MCP en /api/mcp. Mismas herramientas que el asistente
 * de la app, en nombre del dueño del token. Reloj fijo el miércoles 10 de
 * marzo de 2027 a las 10:00 (Bogotá).
 */
const AHORA = new Date('2027-03-10T15:00:00Z');
const como = (token: string) => ({ Authorization: `Bearer ${token}` });

type Texto = { type: 'text'; text: string };

describe('Servidor MCP (e2e)', () => {
  let prueba: AppDePrueba;
  let cancha: string;
  const clientes: Client[] = [];

  async function conectar(token: string) {
    const cliente = await connectMcpClient(prueba.app, { token });
    clientes.push(cliente);
    return cliente;
  }

  async function llamar(
    cliente: Client,
    name: string,
    args: Record<string, unknown> = {},
  ) {
    const resultado = await cliente.callTool({ name, arguments: args });
    const [bloque] = resultado.content as Texto[];
    return { error: resultado.isError === true, texto: bloque.text };
  }

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    prueba.festivos.porAnio.set(2027, [
      { fecha: '2027-03-22', nombre: 'Día de San José' },
    ]);
    const { rows } = await prueba.pg.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select (select id from sedes limit 1), id, 'F5 - MCP'
       from tipos_recurso where codigo = 'futbol_5' returning id`,
    );
    cancha = rows[0].id;
  });

  beforeEach(() => {
    prueba.reloj.fijo = AHORA;
  });

  afterAll(async () => {
    await Promise.all(clientes.map((c) => c.close()));
    await prueba.cerrar();
  });

  it('publica las cinco herramientas, todas de solo lectura', async () => {
    const cliente = await conectar((await prueba.crearUsuario('Ana')).token);

    const { tools } = await cliente.listTools();

    expect(tools.map((t) => t.name).sort()).toEqual([
      'consultar_disponibilidad',
      'mis_reservas',
      'proponer_cancelacion',
      'proponer_reserva',
      'ver_sede',
    ]);
    for (const herramienta of tools) {
      expect(herramienta.annotations).toMatchObject({
        readOnlyHint: true,
        destructiveHint: false,
      });
    }
    const reserva = tools.find((t) => t.name === 'proponer_reserva')!;
    expect(reserva.inputSchema.required).toEqual(
      expect.arrayContaining(['cancha_id', 'fecha', 'hora', 'horas']),
    );
  });

  it('ver_sede trae la fecha y la hora de la sede', async () => {
    const cliente = await conectar((await prueba.crearUsuario('Beto')).token);

    const { error, texto } = await llamar(cliente, 'ver_sede');

    expect(error).toBe(false);
    const datos = JSON.parse(texto);
    expect(datos.ahora).toBe(
      'Hoy es miércoles 2027-03-10, son las 10:00 en la sede',
    );
    expect(datos.deportes).toEqual(
      expect.arrayContaining([expect.objectContaining({ codigo: 'futbol_5' })]),
    );
  });

  it('cotiza una reserva con su precio exacto sin apartar nada', async () => {
    const usuario = await prueba.crearUsuario('Carla');
    const cliente = await conectar(usuario.token);

    const disponibilidad = await llamar(cliente, 'consultar_disponibilidad', {
      fecha: '2027-03-12',
      deporte: 'futbol_5',
    });
    const libres = JSON.parse(disponibilidad.texto).canchas.find(
      (c: { id: string }) => c.id === cancha,
    ).horasLibres;
    expect(libres).toContain('19:00');

    const { error, texto } = await llamar(cliente, 'proponer_reserva', {
      cancha_id: cancha,
      fecha: '2027-03-12',
      hora: '19:00',
      horas: 1,
      alquileres: [{ codigo: 'balon', cantidad: 1 }],
    });

    expect(error).toBe(false);
    const cotizacion = JSON.parse(texto);
    expect(cotizacion).toMatchObject({
      mostrada: false,
      canchaId: cancha,
      cancha: 'F5 - MCP',
      fecha: '2027-03-12',
      hora: '19:00',
      precioTotal: 110000,
    });
    expect(cotizacion.nota).toMatch(/Nada quedó reservado/);
    const { rows } = await prueba.pg.query(
      'select id from reservas where cliente_id = $1',
      [usuario.id],
    );
    expect(rows).toHaveLength(0);
  });

  it('devuelve los argumentos inválidos y las reglas como error de la herramienta', async () => {
    const cliente = await conectar((await prueba.crearUsuario('Dani')).token);

    const malFormada = await cliente.callTool({
      name: 'proponer_reserva',
      arguments: { cancha_id: cancha, fecha: '2027-03-12', hora: '19:30' },
    });
    expect(malFormada.isError).toBe(true);

    const fueraDeHorario = await llamar(cliente, 'proponer_reserva', {
      cancha_id: cancha,
      fecha: '2027-03-12',
      hora: '03:00',
      horas: 1,
      alquileres: [],
    });
    expect(fueraDeHorario.error).toBe(true);
  });

  it('muestra solo las reservas del dueño del token', async () => {
    const duena = await prueba.crearUsuario('Elena');
    const { body: reserva } = await prueba
      .http()
      .post('/api/reservas')
      .set(como(duena.token))
      .send({ recursoId: cancha, fecha: '2027-03-13', hora: '11:00', horas: 1 })
      .expect(201);

    const propia = await llamar(
      await conectar(duena.token),
      'proponer_cancelacion',
      { reserva_id: reserva.id },
    );
    expect(propia.error).toBe(false);
    expect(JSON.parse(propia.texto)).toMatchObject({
      mostrada: false,
      reservaId: reserva.id,
      devolucion: 'sin_pago',
    });

    const intruso = await conectar((await prueba.crearUsuario('Fede')).token);
    const ajena = await llamar(intruso, 'proponer_cancelacion', {
      reserva_id: reserva.id,
    });
    expect(ajena.error).toBe(true);
    const lista = JSON.parse((await llamar(intruso, 'mis_reservas')).texto);
    expect(JSON.stringify(lista)).not.toContain(reserva.id);

    // La reserva sigue en pie: proponer no cancela.
    const { rows } = await prueba.pg.query<{ estado: string }>(
      'select estado from reservas where id = $1',
      [reserva.id],
    );
    expect(rows[0].estado).not.toBe('cancelada');
  });

  it('responde a un cliente MCP real por HTTP en /api/mcp', async () => {
    const usuario = await prueba.crearUsuario('Hugo');
    await prueba.app.listen(0, '127.0.0.1');
    const url = new URL('/api/mcp', await prueba.app.getUrl());
    const cliente = new Client({ name: 'prueba-http', version: '1.0.0' });
    clientes.push(cliente);

    await cliente.connect(
      new StreamableHTTPClientTransport(url, {
        requestInit: { headers: como(usuario.token) },
      }),
    );

    expect(cliente.getServerVersion()?.name).toBe('reservas-cancha');
    expect(cliente.getInstructions()).toMatch(/ver_sede/);
    const { tools } = await cliente.listTools();
    expect(tools).toHaveLength(5);
    const { error, texto } = await llamar(cliente, 'mis_reservas');
    expect(error).toBe(false);
    expect(JSON.parse(texto)).toBeTruthy();
  });

  it('exige un token válido y el permiso del asistente', async () => {
    const sinToken = await prueba
      .http()
      .post('/api/mcp')
      .send({ jsonrpc: '2.0', id: 1, method: 'tools/list' })
      .expect(401);
    const metadata = /resource_metadata="([^"]+)"/.exec(
      sinToken.headers['www-authenticate'],
    )![1];
    const { body: recurso } = await prueba
      .http()
      .get(new URL(metadata).pathname)
      .expect(200);
    expect(recurso).toMatchObject({
      resource: 'http://localhost:3000/api/mcp',
      authorization_servers: [expect.stringMatching(/\/auth\/v1$/)],
    });

    const vencido = await prueba.firmar(
      (await prueba.crearUsuario('Gabo')).id,
      { expiraEn: '-1m' },
    );
    await prueba
      .http()
      .post('/api/mcp')
      .set(como(vencido))
      .send({ jsonrpc: '2.0', id: 1, method: 'tools/list' })
      .expect(401);

    for (const rol of ['admin', 'coordinador'] as const) {
      const staff = await prueba.crearUsuario(`Staff ${rol}`, rol);
      await prueba
        .http()
        .post('/api/mcp')
        .set(como(staff.token))
        .send({ jsonrpc: '2.0', id: 1, method: 'tools/list' })
        .expect(403);
    }
  });
});
