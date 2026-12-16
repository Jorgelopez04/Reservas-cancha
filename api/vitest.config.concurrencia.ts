import { randomBytes } from 'node:crypto';
import { existsSync } from 'node:fs';
import { defineConfig } from 'vitest/config';

/**
 * Pruebas de concurrencia: corren contra el proyecto `reservas-test` de
 * Supabase (PostgreSQL real, conexiones en paralelo). Necesitan `.env.test`
 * y red, por eso no forman parte de `npm test` ni de `npm run test:e2e`.
 */
if (!existsSync('.env.test')) {
  throw new Error(
    'Falta api/.env.test con la conexión al proyecto reservas-test (copia .env.example).',
  );
}
process.loadEnvFile('.env.test');

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['test/concurrencia/**/*.spec.ts'],
    hookTimeout: 120_000,
    testTimeout: 120_000,
    // Un archivo a la vez: comparten la misma base de datos.
    fileParallelism: false,
    env: {
      NODE_ENV: 'test',
      FESTIVOS_SINCRONIZAR_AL_ARRANCAR: 'false',
      // Las pruebas ejecutan el relay del outbox cuando lo necesitan.
      OUTBOX_RELAY: 'off',
      // Con el que se firman los eventos para el servicio de notificaciones.
      NOTIFICACIONES_SECRETO: `whsec_${randomBytes(32).toString('base64')}`,
    },
  },
});
