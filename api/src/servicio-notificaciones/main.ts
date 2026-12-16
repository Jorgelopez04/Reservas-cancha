import { ConfigService } from '@nestjs/config';
import { NestFactory } from '@nestjs/core';
import { configurarServicio, opcionesDelServicio } from './configurar.js';
import type { EntornoNotificaciones } from './entorno.js';
import { NotificacionesAppModule } from './notificaciones-app.module.js';

const app = await NestFactory.create(
  NotificacionesAppModule,
  opcionesDelServicio(),
);

configurarServicio(app);

const config =
  app.get<ConfigService<EntornoNotificaciones, true>>(ConfigService);
await app.listen(config.get('NOTIFICACIONES_PUERTO', { infer: true }));
