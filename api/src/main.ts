import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module.js';
import { opcionesDeArranque } from './arranque.js';
import { configurarApp } from './configurar-app.js';

const app = await NestFactory.create(AppModule, opcionesDeArranque());

configurarApp(app);

await app.listen(process.env.PORT ?? 3000);
