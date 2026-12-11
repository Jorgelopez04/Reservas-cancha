import {
  type INestApplication,
  StandardSchemaValidationPipe,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { FiltroReglasIncumplidas } from './comun/filtro-reglas.js';
import type { Entorno } from './config/entorno.js';

/** En desarrollo, la app web corre en localhost con un puerto cualquiera. */
const LOCALHOST = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

/** Orígenes de navegador que pueden llamar a la API. */
export function origenesPermitidos(
  entorno: Pick<Entorno, 'NODE_ENV' | 'CORS_ORIGENES'>,
): (string | RegExp)[] {
  return entorno.NODE_ENV === 'production'
    ? entorno.CORS_ORIGENES
    : [...entorno.CORS_ORIGENES, LOCALHOST];
}

/**
 * Configuración compartida por main.ts y las pruebas e2e,
 * para que las pruebas levanten la app igual que en ejecución real.
 */
export function configurarApp(app: INestApplication): void {
  app.setGlobalPrefix('api', { exclude: ['health', 'ready'] });
  app.enableShutdownHooks();
  // Valida los parámetros que declaran un esquema de Zod; responde 400.
  app.useGlobalPipes(new StandardSchemaValidationPipe());
  // Las reglas del negocio incumplidas responden 422.
  app.useGlobalFilters(new FiltroReglasIncumplidas());

  // CORS para la app web. Solo las cabeceras que la app usa; el token va en
  // Authorization, así que no hacen falta cookies (credentials).
  const entorno = app.get<ConfigService<Entorno, true>>(ConfigService);
  app.enableCors({
    origin: origenesPermitidos({
      NODE_ENV: entorno.get('NODE_ENV', { infer: true }),
      CORS_ORIGENES: entorno.get('CORS_ORIGENES', { infer: true }),
    }),
    // PUT: la subida de fotos al almacén local (en producción va a Storage).
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'],
    allowedHeaders: ['Authorization', 'Content-Type', 'Idempotency-Key'],
    maxAge: 600,
  });

  const config = new DocumentBuilder()
    .setTitle('API de Reservas')
    .setDescription('Reservas de escenarios deportivos')
    .setVersion('0.1.0')
    .addBearerAuth()
    .build();

  SwaggerModule.setup('docs', app, () =>
    SwaggerModule.createDocument(app, config),
  );
}
