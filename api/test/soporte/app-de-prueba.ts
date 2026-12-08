import type { PGlite } from '@electric-sql/pglite';
import type { INestApplication, Type } from '@nestjs/common';
import { getDrizzleToken } from '@nestjs/drizzle';
import { Test } from '@nestjs/testing';
import { drizzle } from 'drizzle-orm/pglite';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { configurarApp } from '../../src/configurar-app.js';
import type { Rol } from '../../src/database/esquema.js';
import { VERIFICADOR_TOKENS } from '../../src/modulos/auth/verificador-tokens.js';
import {
  ErrorFuenteFestivos,
  type Festivo,
  FUENTE_FESTIVOS,
  type FuenteFestivos,
} from '../../src/modulos/festivos/fuente-festivos.js';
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

/** Reloj que las pruebas fijan; por defecto, la hora real. */
export class RelojFalso implements Reloj {
  fijo: Date | null = null;

  ahora(): Date {
    return this.fijo ?? new Date();
  }
}

/**
 * La app completa (guards, validación, módulos) sobre PGlite, con tokens
 * firmados por una clave de prueba y Nager.Date simulado.
 */
export async function crearAppDePrueba(
  opciones: { controladoresExtra?: Type[] } = {},
) {
  const pg: PGlite = await crearBaseDePrueba();
  const emisor = await crearEmisorDeTokens();
  const festivos = new FuenteFestivosFalsa();
  const reloj = new RelojFalso();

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
    .compile();

  const app: INestApplication<App> = modulo.createNestApplication();
  configurarApp(app);
  await app.init();

  /** Registra una cuenta (el trigger crea su perfil) y devuelve su token. */
  async function crearUsuario(nombre: string, rol: Rol = 'cliente') {
    const { rows } = await pg.query<{ id: string }>(
      `insert into auth.users (email, raw_user_meta_data)
       values ($1, $2) returning id`,
      [`${crypto.randomUUID()}@prueba.co`, JSON.stringify({ nombre })],
    );
    const id = rows[0].id;
    if (rol !== 'cliente') {
      await pg.query('update perfiles set rol = $1 where id = $2', [rol, id]);
    }
    return { id, token: await emisor.firmar(id) };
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
    firmar: emisor.firmar,
    crearUsuario,
    cerrar,
    http: () => request(app.getHttpServer()),
  };
}

export type AppDePrueba = Awaited<ReturnType<typeof crearAppDePrueba>>;
