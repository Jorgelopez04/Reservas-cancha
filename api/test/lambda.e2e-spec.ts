import { SchedulerRegistry } from '@nestjs/schedule';
import type { APIGatewayProxyEventV2, Context } from 'aws-lambda';
import { crearManejadorHttp, type ManejadorHttp } from '../src/lambda/http.js';
import { tareas } from '../src/lambda.js';
import { PROGRAMACION } from '../src/lambda/programacion.js';
import { TAREAS } from '../src/lambda/tareas.js';
import { tareas as tareasDelServicio } from '../src/servicio-notificaciones/lambda.js';
import { PROGRAMACION as PROGRAMACION_DEL_SERVICIO } from '../src/servicio-notificaciones/programacion.js';
import { TAREAS as TAREAS_DEL_SERVICIO } from '../src/servicio-notificaciones/tareas.js';
import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 17: los puntos de entrada de AWS Lambda sobre la app de prueba. El
 * manejador HTTP recibe eventos de API Gateway (HTTP API, formato 2.0) y las
 * tareas corren como las dispararía EventBridge Scheduler.
 */
const AHORA = new Date('2027-03-10T15:00:00Z');

type Respuesta = {
  statusCode: number;
  headers: Record<string, string>;
  body: string;
};

function evento(
  metodo: string,
  ruta: string,
  opciones: {
    token?: string;
    cuerpo?: object;
    cabeceras?: Record<string, string>;
  } = {},
): APIGatewayProxyEventV2 {
  const [rawPath, rawQueryString = ''] = ruta.split('?');
  return {
    version: '2.0',
    routeKey: '$default',
    rawPath,
    rawQueryString,
    headers: {
      host: 'api.ejemplo.co',
      ...(opciones.cuerpo && { 'content-type': 'application/json' }),
      ...(opciones.token && { authorization: `Bearer ${opciones.token}` }),
      ...opciones.cabeceras,
    },
    requestContext: {
      accountId: '000000000000',
      apiId: 'prueba',
      domainName: 'api.ejemplo.co',
      domainPrefix: 'api',
      http: {
        method: metodo,
        path: rawPath,
        protocol: 'HTTP/1.1',
        sourceIp: '127.0.0.1',
        userAgent: 'prueba',
      },
      requestId: crypto.randomUUID(),
      routeKey: '$default',
      stage: '$default',
      time: AHORA.toISOString(),
      timeEpoch: AHORA.getTime(),
    },
    body: opciones.cuerpo ? JSON.stringify(opciones.cuerpo) : undefined,
    isBase64Encoded: false,
  };
}

describe('Puntos de entrada de AWS Lambda (e2e)', () => {
  let prueba: AppDePrueba;
  let manejador: ManejadorHttp;
  let cancha: string;
  const llamar = async (e: APIGatewayProxyEventV2) =>
    (await manejador(e, {} as Context)) as Respuesta;

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    // La fuente falsa no tiene festivos; sin ellos no se puede tarifar 2027.
    prueba.festivos.porAnio.set(2027, [
      { fecha: '2027-03-22', nombre: 'Día de San José' },
    ]);
    manejador = crearManejadorHttp(prueba.app);
    const { rows } = await prueba.pg.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select (select id from sedes limit 1), id, 'F5 - Lambda'
       from tipos_recurso where codigo = 'futbol_5' returning id`,
    );
    cancha = rows[0].id;
  });

  beforeEach(() => {
    prueba.reloj.fijo = AHORA;
  });

  afterAll(() => prueba.cerrar());

  describe('http', () => {
    it('atiende rutas públicas y autenticadas', async () => {
      expect((await llamar(evento('GET', '/health'))).statusCode).toBe(200);

      const { token } = await prueba.crearUsuario('Lucía');
      const yo = await llamar(evento('GET', '/api/yo', { token }));
      expect(yo.statusCode).toBe(200);
      expect(JSON.parse(yo.body)).toMatchObject({
        nombre: 'Lucía',
        rol: 'cliente',
      });

      const sinToken = await llamar(evento('GET', '/api/yo'));
      expect(sinToken.statusCode).toBe(401);
    });

    it('pasa el cuerpo JSON y la cadena de consulta', async () => {
      const { token } = await prueba.crearUsuario('Mateo');
      const creada = await llamar(
        evento('POST', '/api/reservas', {
          token,
          cuerpo: {
            recursoId: cancha,
            fecha: '2027-03-12',
            hora: '09:00',
            horas: 1,
          },
        }),
      );
      expect(creada.statusCode).toBe(201);
      expect(JSON.parse(creada.body)).toMatchObject({
        estado: 'pendiente_pago',
      });

      const canchas = await llamar(
        evento('GET', '/api/recursos?tipo=futbol_5', { token }),
      );
      expect(canchas.statusCode).toBe(200);
      expect(JSON.parse(canchas.body)).toEqual(
        expect.arrayContaining([expect.objectContaining({ id: cancha })]),
      );

      const invalida = await llamar(
        evento('POST', '/api/reservas', { token, cuerpo: { recursoId: 'no' } }),
      );
      expect(invalida.statusCode).toBe(400);
    });

    it('el servidor MCP responde con su desafío de autenticación', async () => {
      const respuesta = await llamar(
        evento('POST', '/api/mcp', {
          cuerpo: { jsonrpc: '2.0', id: 1, method: 'tools/list' },
        }),
      );
      expect(respuesta.statusCode).toBe(401);
      expect(respuesta.headers['www-authenticate']).toMatch(
        /resource_metadata=/,
      );
    });
  });

  describe('tareas', () => {
    // Con TAREAS_PROGRAMADAS=on (como en las pruebas), @nestjs/schedule
    // registra cada @Interval y @Cron. Una tarea nueva debe agregarse a la
    // programación de su proceso (y a sus tareas) para que corra en Lambda;
    // la extra es la que vacía la cola (relay y worker).
    it.each([
      ['el monolito', () => prueba.app, PROGRAMACION, TAREAS],
      [
        'el servicio de notificaciones',
        () => prueba.servicio,
        PROGRAMACION_DEL_SERVICIO,
        TAREAS_DEL_SERVICIO,
      ],
    ])(
      'cubre todas las tareas programadas de %s',
      (_, app, programacion, lista) => {
        const registro = app().get(SchedulerRegistry);
        const programadas =
          registro.getIntervals().length + registro.getCronJobs().size;
        expect(Object.keys(programacion)).toHaveLength(programadas + 1);
        const alfabetico = (a: string, b: string) => a.localeCompare(b);
        expect(Object.keys(lista).sort(alfabetico)).toEqual(
          Object.keys(programacion).sort(alfabetico),
        );
      },
    );

    it('rechaza una tarea que no está en la programación', async () => {
      await expect(tareas({ tarea: 'toString' })).rejects.toThrow(
        'Tarea desconocida: toString',
      );
      await expect(
        tareasDelServicio({ tarea: 'expirar-reservas' }),
      ).rejects.toThrow('Tarea desconocida: expirar-reservas');
    });

    it.each(Object.entries(TAREAS))(
      '%s corre sin errores',
      async (_, tarea) => {
        await expect(tarea(prueba.app)).resolves.not.toThrow();
      },
    );

    it.each(Object.entries(TAREAS_DEL_SERVICIO))(
      '%s (servicio) corre sin errores',
      async (_, tarea) => {
        await expect(tarea(prueba.servicio)).resolves.not.toThrow();
      },
    );

    it('expira las reservas vencidas y envía los recordatorios por correo', async () => {
      const olvido = await prueba.crearUsuario('Olvidó pagar');
      const recordada = await prueba.crearUsuario('Por pagar');
      const reservar = async (token: string, hora: string) =>
        JSON.parse(
          (
            await llamar(
              evento('POST', '/api/reservas', {
                token,
                cuerpo: {
                  recursoId: cancha,
                  fecha: '2027-03-14',
                  hora,
                  horas: 1,
                },
              }),
            )
          ).body,
        ) as { id: string; pagoVenceEn: string };
      const vencida = await reservar(olvido.token, '08:00');
      prueba.reloj.fijo = new Date('2027-03-10T16:00:00Z');
      const porVencer = await reservar(recordada.token, '10:00');

      // 15 minutos antes de que venza el pago de la segunda, la primera ya
      // venció: una expira y la otra recibe su recordatorio.
      prueba.reloj.fijo = new Date(
        new Date(porVencer.pagoVenceEn).getTime() - 15 * 60_000,
      );
      expect(new Date(vencida.pagoVenceEn) < prueba.reloj.fijo).toBe(true);
      prueba.correos.clear();

      expect(
        await TAREAS['expirar-reservas'](prueba.app),
      ).toBeGreaterThanOrEqual(1);
      // El monolito envía los eventos al servicio, y la agenda del servicio
      // programa los recordatorios de las reservas creadas.
      expect(await TAREAS['enviar-avisos'](prueba.app)).toMatchObject({
        entregas: expect.any(Number) as number,
      });
      await TAREAS_DEL_SERVICIO['enviar-correos'](prueba.servicio);
      await TAREAS_DEL_SERVICIO['encolar-recordatorios'](prueba.servicio);
      expect(
        await TAREAS_DEL_SERVICIO['enviar-correos'](prueba.servicio),
      ).toBeGreaterThanOrEqual(1);

      const { rows } = await prueba.pg.query<{ estado: string }>(
        'select estado from reservas where id = $1',
        [vencida.id],
      );
      expect(rows[0].estado).toBe('expirada');
      expect(prueba.correos.filter({ to: recordada.email })).not.toEqual([]);
    });
  });
});
