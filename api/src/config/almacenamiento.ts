import { randomBytes } from 'node:crypto';
import { join } from 'node:path';
import type { ConfigService } from '@nestjs/config';
import { LocalDisk, type StorageModuleOptions } from '@nestjs/storage';
import { DiscoSupabase } from './disco-supabase.js';
import type { Entorno } from './entorno.js';

/** Disco de las fotos de daños y su bucket privado en Supabase Storage. */
export const DISCO_EVIDENCIAS = 'evidencias';
export const BUCKET_EVIDENCIAS = 'evidencias-dano';

/**
 * Con la secret key, las fotos van al bucket privado de Supabase: la app
 * las sube y las descarga con URLs firmadas, sin pasar por la API. Sin
 * ella (desarrollo), van a una carpeta local y la API sirve las URLs
 * firmadas en `/api/archivos/evidencias`.
 */
export function opcionesDeAlmacenamiento(
  config: ConfigService<Entorno, true>,
): StorageModuleOptions {
  const llaveSecreta = config.get('SUPABASE_SECRET_KEY', { infer: true });
  if (llaveSecreta) {
    return {
      default: DISCO_EVIDENCIAS,
      disks: {
        [DISCO_EVIDENCIAS]: new DiscoSupabase({
          url: config.get('SUPABASE_URL', { infer: true }),
          llaveSecreta,
          bucket: BUCKET_EVIDENCIAS,
        }),
      },
    };
  }

  const base =
    config.get('API_URL_PUBLICA', { infer: true }) ??
    `http://localhost:${config.get('PORT', { infer: true })}`;
  return {
    default: DISCO_EVIDENCIAS,
    disks: {
      [DISCO_EVIDENCIAS]: new LocalDisk({
        root: join(process.cwd(), '.almacen-local', BUCKET_EVIDENCIAS),
        // Llave nueva en cada arranque: las URLs duran minutos.
        signedUrls: {
          baseUrl: new URL('/api/archivos/evidencias', base).href,
          keys: [randomBytes(32)],
        },
      }),
    },
  };
}
