import { defineConfig } from 'vitest/config';
import e2e from './vitest.config.e2e.js';

/**
 * Evaluaciones del asistente con un modelo real (`npm run eval`). No van en
 * `npm test` ni en el CI: gastan cuota del plan y tardan minutos.
 */
export default defineConfig({
  ...e2e,
  test: {
    ...e2e.test,
    include: ['evals/**/*.eval.ts'],
    testTimeout: 300_000,
  },
});
