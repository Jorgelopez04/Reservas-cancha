import { ConsoleLogger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module.js';
import { configurarApp } from './configurar-app.js';
import { ObserveInstrument } from './observe.js';

const enProduccion = process.env.NODE_ENV === 'production';

const app = await NestFactory.create(AppModule, {
  instrument: ObserveInstrument,
  logger: new ConsoleLogger({
    json: enProduccion,
    logLevels: enProduccion
      ? ['log', 'warn', 'error', 'fatal']
      : ['log', 'warn', 'error', 'fatal', 'debug'],
    redact: ['password', 'authorization'],
  }),
});

configurarApp(app);

await app.listen(process.env.PORT ?? 3000);
