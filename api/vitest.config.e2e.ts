import { defineConfig } from 'vitest/config';

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    // Valores ficticios para arrancar la app sin base de datos: el pool de
    // PostgreSQL no se conecta hasta la primera consulta. Las pruebas que
    // necesiten la base real usarán .env.test.
    env: {
      NODE_ENV: 'test',
      DATABASE_URL: 'postgresql://usuario:clave@localhost:5432/postgres',
      SUPABASE_URL: 'https://proyecto.supabase.co',
    },
  },
});
