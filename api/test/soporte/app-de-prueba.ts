import type Anthropic from '@anthropic-ai/sdk';
import type { PGlite } from '@electric-sql/pglite';
import type { INestApplication, Type } from '@nestjs/common';
import { getDrizzleToken } from '@nestjs/drizzle';
import { InMemoryMailTransport, MailTransport } from '@nestjs/mail';
import { OutboxRelay } from '@nestjs/outbox';
import { InMemoryDisk, STORAGE_MODULE_OPTIONS } from '@nestjs/storage';
import { Test } from '@nestjs/testing';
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
import { RELOJ, type Reloj } from '../../src/nucleo/disponibilidad/puertos.js';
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

/**
 * La app completa (guards, validación, módulos) sobre PGlite, con tokens
 * firmados por una clave de prueba, Nager.Date simulado, fotos en memoria
 * y, por defecto, la pasarela de pagos simulada.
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

  const modulo = await Test.createTestingModule({
    imports: [AppModule],
    controllers: opciones.controladoresExtra ?? [],
  })
    .overrideProvider(getDrizzleToken())
    .useValue(drizzle({ client: pg }))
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
    .overrideProvider(MailTransport)
    .useValue(correos)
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
   * Corre el relay del outbox (apagado en las pruebas) hasta vaciarlo: los
   * correos que dejaron las transacciones llegan a `correos`.
   */
  async function entregarCorreos() {
    const relay = app.get(OutboxRelay);
    for (let vuelta = 0; vuelta < 20; vuelta++) {
      const { claimed } = await relay.runOnce();
      if (claimed === 0) return;
    }
    throw new Error('El outbox no se vació en 20 vueltas');
  }

  async function cerrar() {
    await app.close();
    if (!pg.closed) await pg.close();
  }

  return {
    app,
    pg,
    festivos,
    reloj,
    pasarela,
    almacen,
    correos,
    modelo,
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
