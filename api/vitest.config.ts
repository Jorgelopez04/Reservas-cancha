import { defineConfig } from 'vitest/config';

export default defineConfig({
  // Resolves the path aliases declared in tsconfig.json, including the ones
  // added by `nest g library`. Requires Vite 8, which ships this option.
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.spec.ts'],
    // Las de concurrencia necesitan Supabase: corren con `npm run test:concurrencia`.
    exclude: ['**/node_modules/**', 'test/concurrencia/**'],
    // Las pruebas de base de datos cargan todas las migraciones en PGlite;
    // con los demás archivos corriendo en paralelo pasa de los 10 s por defecto.
    hookTimeout: 60_000,
  },
});
