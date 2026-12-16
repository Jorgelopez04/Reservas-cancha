import type Anthropic from '@anthropic-ai/sdk';
import type { PGlite } from '@electric-sql/pglite';
import type { INestApplication, Type } from '@nestjs/common';
import { getDrizzleToken } from '@nestjs/drizzle';
import { InMemoryMailTransport, MailTransport } from '@nestjs/mail';
import { OutboxRelay } from '@nestjs/outbox';
import { InMemoryDisk, STORAGE_MODULE_OPTIONS } from '@nestjs/storage';
import { Test } from '@nestjs/testing';
import {
  InMemoryWebhookTransport,
  WebhookTransport,
  WebhookWorker,
} from '@nestjs/webhooks';
import { drizzle } from 'drizzle-orm/pglite';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { DISCO_EVIDENCIAS } from '../../src/config/almacenamiento.js';
import { configurarApp } from '../../src/configurar-app.js';
import type { Rol } from '../../src/database/esquema.js';
import { VERIFICADOR_TOKENS } from '../../src/modulos/auth/verificador-tokens.js';
import {
  ErrorFuenteFestivos,
  type Festivo,
  FUENTE_FESTIVOS,
  type FuenteFestivos,
} from '../../src/modulos/festivos/fuente-festivos.js';
import {
  PASARELA_DE_PAGOS,
  type PasarelaDePagos,
} from '../../src/modulos/pagos/pasarela.js';
import { PasarelaSimulada } from '../../src/modulos/pagos/pasarela-simulada.js';
import {
  MODELO_ASISTENTE,
  type ModeloAsistente,
  type PedidoAlModelo,
} from '../../src/modulos/asistente/modelo.js';
import type { CuerpoDelEvento } from '../../src/comun/avisos/contrato.js';
import { RELOJ, type Reloj } from '../../src/comun/reloj.js';
import {
  configurarServicio,
  opcionesDelServicio,
} from '../../src/servicio-notificaciones/configurar.js';
import { NotificacionesAppModule } from '../../src/servicio-notificaciones/notificaciones-app.module.js';
import { crearBaseDePrueba } from './base-de-prueba.js';
import { crearEmisorDeTokens } from './tokens-de-prueba.js';

/** Reemplaza a Nager.Date: las pruebas deciden qué responde y cuándo falla. */
export class FuenteFestivosFalsa implements FuenteFestivos {
  readonly porAnio = new Map<number, Festivo[]>();
  /** Estado HTTP con el que falla, o null para responder normal. */
  fallaCon: number | null = null;
  llamadas = 0;

  async festivosDe(anio: number): Promise<Festivo[]> {
    this.llamadas++;
    if (this.fallaCon !== null) throw new ErrorFuenteFestivos(this.fallaCon);
    return this.porAnio.get(anio) ?? [];
  }
}

type Bloque = Anthropic.ContentBlock;

/**
 * Reemplaza a Claude: cada prueba encola lo que responde en cada vuelta
 * (texto, herramientas o un error) y luego revisa lo que recibió.
 */
export class ModeloFalso implements ModeloAsistente {
  readonly respuestas: ((pedido: PedidoAlModelo) => Anthropic.Message)[] = [];
  readonly pedidos: PedidoAlModelo[] = [];

  async responder(pedido: PedidoAlModelo): Promise<Anthropic.Message> {
    // Copia: el servicio sigue agregando mensajes al mismo arreglo.
    this.pedidos.push({ ...pedido, messages: [...pedido.messages] });
    const siguiente = this.respuestas.shift();
    return siguiente
      ? siguiente(pedido)
      : ModeloFalso.texto('Hola, ¿en qué te ayudo?');
  }

  static mensaje(
    content: Bloque[],
    stop_reason: Anthropic.StopReason,
  ): Anthropic.Message {
    return {
      id: `msg_${crypto.randomUUID()}`,
      type: 'message',
      role: 'assistant',
      model: 'claude-haiku-5-5',
      content,
      stop_reason,
      stop_sequence: null,
      usage: { input_tokens: 100, output_tokens: 20 },
    } as Anthropic.Message;
  }

  static texto(texto: string): Anthropic.Message {
    return ModeloFalso.mensaje(
      [{ type: 'text', text: texto, citations: null }],
      'end_turn',
    );
  }

  static herramienta(name: string, input: unknown): Anthropic.Message {
    return ModeloFalso.mensaje(
      [
        {
          type: 'tool_use',
          id: `toolu_${crypto.randomUUID().replaceAll('-', '')}`,
          name,
          input,
        } as Bloque,
      ],
      'tool_use',
    );
  }
}

/** Reloj que las pruebas fijan; por defecto, la hora real. */
export class RelojFalso implements Reloj {
  fijo: Date | null = null;

  ahora(): Date {
    return this.fijo ?? new Date();
  }
}

/**
 * Fotos en memoria. Las URLs firmadas apuntan a las rutas de archivos de la
 * propia API, así las pruebas suben y descargan como lo haría la app.
 */
export function crearAlmacenDePrueba() {
  return new InMemoryDisk({
    signedUrls: {
      baseUrl: 'https://api.prueba/api/archivos/evidencias',
      keys: ['llave-de-prueba-de-al-menos-32-caracteres'],
    },
  });
}

/** Repite `vuelta` hasta que no haga nada; falla si no termina. */
async function hastaVaciar(vuelta: () => Promise<number>) {
  for (let i = 0; i < 20; i++) {
    if ((await vuelta()) === 0) return;
  }
  throw new Error('La cola no se vació en 20 vueltas');
}

/**
 * El servicio de notificaciones, en el mismo PGlite y con el mismo reloj que
 * el monolito. Los correos quedan en `correos` en vez de ir a Resend.
 */
async function crearServicioDePrueba(
  db: ReturnType<typeof drizzle>,
  reloj: RelojFalso,
  correos: InMemoryMailTransport,
) {
  const modulo = await Test.createTestingModule({
    imports: [NotificacionesAppModule],
  })
    .overrideProvider(getDrizzleToken())
    .useValue(db)
    .overrideProvider(RELOJ)
    .useValue(reloj)
    .overrideProvider(MailTransport)
    .useValue(correos)
    .compile();
  const servicio: INestApplication<App> = modulo.createNestApplication(
    opcionesDelServicio(),
  );
  configurarServicio(servicio);
  await servicio.init();
  return servicio;
}

/**
 * Los webhooks del monolito no salen a la red: cada uno llega al servicio
 * de prueba por su ruta, con los mismos encabezados y el mismo cuerpo
 * firmado, y el servicio responde como lo haría en producción.
 */
/** Un evento que el monolito le entregó al servicio, y lo que respondió. */
export interface EventoEntregado {
  tipo: string;
  estado: number;
  respuesta: string;
}

function webhooksHacia(
  servicio: INestApplication<App>,
  entregados: EventoEntregado[],
) {
  return new InMemoryWebhookTransport().respondWith(async (peticion) => {
    const respuesta = await request(servicio.getHttpServer())
      .post(new URL(peticion.url).pathname)
      .set(peticion.headers)
      .send(peticion.body);
    entregados.push({
      tipo: (JSON.parse(peticion.body) as CuerpoDelEvento).type,
      estado: respuesta.status,
      respuesta: respuesta.text,
    });
    return {
      statusCode: respuesta.status,
      headers: respuesta.headers as Record<string, string>,
      body: respuesta.text,
    };
  });
}

/**
 * La app completa (guards, validación, módulos) sobre PGlite, con tokens
 * firmados por una clave de prueba, Nager.Date simulado, fotos en memoria
 * y, por defecto, la pasarela de pagos simulada. Al lado corre el servicio
 * de notificaciones, que recibe los eventos del monolito.
 */
export async function crearAppDePrueba<
  P extends PasarelaDePagos = PasarelaSimulada,
>(opciones: { controladoresExtra?: Type[]; pasarela?: P } = {}) {
  const pg: PGlite = await crearBaseDePrueba();
  const emisor = await crearEmisorDeTokens();
  const festivos = new FuenteFestivosFalsa();
  const reloj = new RelojFalso();
  const pasarela = (opciones.pasarela ?? new PasarelaSimulada()) as P;
  const almacen = crearAlmacenDePrueba();
  const correos = new InMemoryMailTransport();
  const modelo = new ModeloFalso();
  const db = drizzle({ client: pg });
  const servicio = await crearServicioDePrueba(db, reloj, correos);
  const entregados: EventoEntregado[] = [];
  const avisos = webhooksHacia(servicio, entregados);

  const modulo = await Test.createTestingModule({
    imports: [AppModule],
    controllers: opciones.controladoresExtra ?? [],
  })
    .overrideProvider(getDrizzleToken())
    .useValue(db)
    .overrideProvider(VERIFICADOR_TOKENS)
    .useValue(emisor.verificador)
    .overrideProvider(FUENTE_FESTIVOS)
    .useValue(festivos)
    .overrideProvider(RELOJ)
    .useValue(reloj)
    .overrideProvider(PASARELA_DE_PAGOS)
    .useValue(pasarela)
    .overrideProvider(MODELO_ASISTENTE)
    .useValue(modelo)
    .overrideProvider(WebhookTransport)
    .useValue(avisos)
    .overrideProvider(STORAGE_MODULE_OPTIONS)
    .useValue({
      default: DISCO_EVIDENCIAS,
      disks: { [DISCO_EVIDENCIAS]: almacen },
    })
    .compile();

  const app: INestApplication<App> = modulo.createNestApplication();
  configurarApp(app);
  await app.init();

  /** Registra una cuenta (el trigger crea su perfil) y devuelve su token. */
  async function crearUsuario(nombre: string, rol: Rol = 'cliente') {
    const email = `${crypto.randomUUID()}@prueba.co`;
    const { rows } = await pg.query<{ id: string }>(
      `insert into auth.users (email, raw_user_meta_data)
       values ($1, $2) returning id`,
      [email, JSON.stringify({ nombre })],
    );
    const id = rows[0].id;
    if (rol !== 'cliente') {
      await pg.query('update perfiles set rol = $1 where id = $2', [rol, id]);
    }
    return { id, email, token: await emisor.firmar(id) };
  }

  /**
   * Lo que en ejecución hace el monolito de fondo (apagado en las pruebas):
   * el relay pasa los eventos a @nestjs/webhooks y el worker los envía al
   * servicio, que los deja en su outbox sin procesarlos todavía.
   */
  async function enviarAvisos() {
    const relay = app.get(OutboxRelay);
    const worker = app.get(WebhookWorker);
    await hastaVaciar(
      async () =>
        (await relay.runOnce()).claimed + (await worker.runOnce()).claimed,
    );
  }

  /**
   * Los avisos llegan al servicio y su relay los procesa, hasta que no quede
   * nada: los correos llegan a `correos`.
   */
  async function entregarCorreos() {
    const relay = servicio.get(OutboxRelay);
    await hastaVaciar(async () => {
      await enviarAvisos();
      return (await relay.runOnce()).claimed;
    });
  }

  /**
   * Cierra todo y, como prueba de contrato del lado del monolito, falla si
   * el servicio rechazó algún evento que el monolito publicó en la prueba.
   */
  async function cerrar() {
    await app.close();
    await servicio.close();
    if (!pg.closed) await pg.close();
    const rechazados = entregados.filter((e) => e.estado !== 204);
    if (rechazados.length > 0) {
      throw new Error(
        `El servicio rechazó eventos del monolito:\n${rechazados
          .map((e) => `${e.tipo} (${e.estado}): ${e.respuesta}`)
          .join('\n')}`,
      );
    }
  }

  return {
    app,
    pg,
    festivos,
    reloj,
    pasarela,
    almacen,
    correos,
    servicio,
    avisos,
    entregados,
    modelo,
    enviarAvisos,
    entregarCorreos,
    firmar: emisor.firmar,
    crearUsuario,
    cerrar,
    http: () => request(app.getHttpServer()),
  };
}

export type AppDePrueba<P extends PasarelaDePagos = PasarelaSimulada> = Awaited<
  ReturnType<typeof crearAppDePrueba<P>>
>;
