import { ConsoleLogger, type NestApplicationOptions } from '@nestjs/common';
import { ObserveInstrument } from './observe.js';

/**
 * Opciones con que arranca la API, en un servidor (main.ts) o en AWS Lambda
 * (lambda.ts): instrumentación de Observe y logs en JSON en producción.
 */
export function opcionesDeArranque(): NestApplicationOptions {
  const enProduccion = process.env.NODE_ENV === 'production';
  return {
    instrument: ObserveInstrument,
    logger: new ConsoleLogger({
      json: enProduccion,
      logLevels: enProduccion
        ? ['log', 'warn', 'error', 'fatal']
        : ['log', 'warn', 'error', 'fatal', 'debug'],
      redact: ['password', 'authorization'],
    }),
  };
}
