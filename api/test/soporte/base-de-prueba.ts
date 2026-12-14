import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { PGlite } from '@electric-sql/pglite';
import { btree_gist } from '@electric-sql/pglite/contrib/btree_gist';

const CARPETA_MIGRACIONES = join(
  import.meta.dirname,
  '..',
  '..',
  '..',
  'supabase',
  'migrations',
);

/**
 * Lo mínimo de Supabase que esperan las migraciones: el esquema
 * `extensions`, la tabla `auth.users` (que en Supabase administra Auth) y
 * la tabla de buckets de Storage.
 */
const SIMULACION_SUPABASE = `
  create schema if not exists extensions;
  create schema if not exists auth;
  create table auth.users (
    id                  uuid primary key default gen_random_uuid(),
    email               text,
    raw_user_meta_data  jsonb not null default '{}'::jsonb
  );
  create schema if not exists storage;
  create table storage.buckets (
    id                  text primary key,
    name                text not null,
    public              boolean default false,
    file_size_limit     bigint,
    allowed_mime_types  text[]
  );
`;

/**
 * PostgreSQL real dentro del proceso (PGlite, sin Docker ni red) con todas
 * las migraciones aplicadas en orden (o hasta antes de `antesDe`). Sirve para probar el esquema y sus
 * restricciones. No sirve para probar concurrencia: PGlite atiende una
 * sola conexión, así que esas pruebas corren contra el proyecto de pruebas
 * de Supabase.
 */
export async function crearBaseDePrueba(
  opciones: { antesDe?: string } = {},
): Promise<PGlite> {
  const db = await PGlite.create({ extensions: { btree_gist } });
  await db.exec(SIMULACION_SUPABASE);

  for (const archivo of migraciones()) {
    if (opciones.antesDe && archivo >= opciones.antesDe) break;
    await aplicarMigracion(db, archivo);
  }

  return db;
}

/** Los archivos de migración, en orden. */
export function migraciones(): string[] {
  return readdirSync(CARPETA_MIGRACIONES)
    .filter((archivo) => archivo.endsWith('.sql'))
    .sort();
}

/**
 * Aplica una migración. Con `crearBaseDePrueba({ antesDe })` sirve para
 * probar una migración sobre datos que ya existían.
 */
export async function aplicarMigracion(db: PGlite, archivo: string) {
  await db.exec(readFileSync(join(CARPETA_MIGRACIONES, archivo), 'utf8'));
}

/** Ejecuta la promesa y devuelve el código de error de PostgreSQL, o null si no falla. */
export async function codigoDeError(
  promesa: Promise<unknown>,
): Promise<string | null> {
  try {
    await promesa;
    return null;
  } catch (error) {
    return (error as { code?: string }).code ?? 'sin_codigo';
  }
}

/** Códigos de error de PostgreSQL que usan las pruebas. */
export const ERRORES_PG = {
  exclusion: '23P01',
  check: '23514',
  unico: '23505',
  llaveForanea: '23503',
} as const;
