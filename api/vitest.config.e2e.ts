import { defineConfig } from 'vitest/config';

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    // Cada archivo levanta la app y un PostgreSQL en memoria con todas las
    // migraciones; en un portátil eso puede tardar varios segundos.
    hookTimeout: 60_000,
    // Valores ficticios para arrancar la app sin base de datos: el pool de
    // PostgreSQL no se conecta hasta la primera consulta. Las pruebas que
    // necesiten la base real usarán .env.test.
    env: {
      NODE_ENV: 'test',
      DATABASE_URL: 'postgresql://usuario:clave@localhost:5432/postgres',
      SUPABASE_URL: 'https://proyecto.supabase.co',
      // Las pruebas controlan cuándo se sincronizan los festivos.
      FESTIVOS_SINCRONIZAR_AL_ARRANCAR: 'false',
      // Las pruebas ejecutan el relay del outbox cuando lo necesitan.
      OUTBOX_RELAY: 'off',
    },
  },
});
