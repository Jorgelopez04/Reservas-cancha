import {
  type INestApplication,
  StandardSchemaValidationPipe,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import helmet from 'helmet';
import { FiltroReglasIncumplidas } from './comun/filtro-reglas.js';
import type { Entorno } from './config/entorno.js';

/** En desarrollo, la app web corre en localhost con un puerto cualquiera. */
const LOCALHOST = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

/** Tamaño máximo de un cuerpo JSON. Una foto no pasa por aquí: va a Storage. */
export const LIMITE_CUERPO_JSON = '100kb';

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

  const entorno = app.get<ConfigService<Entorno, true>>(ConfigService);
  const enProduccion =
    entorno.get('NODE_ENV', { infer: true }) === 'production';

  // Encabezados de seguridad (helmet): nosniff, HSTS, sin X-Powered-By, sin
  // iframes. En producción, además, una CSP que no deja cargar nada: la API
  // solo responde JSON. Fuera de producción no la pone, porque /docs (Swagger
  // UI) necesita sus scripts. Cross-Origin-Resource-Policy queda en
  // cross-origin: la app web vive en otro origen.
  app.use(
    helmet({
      contentSecurityPolicy: enProduccion
        ? {
            useDefaults: false,
            directives: { defaultSrc: ["'none'"], frameAncestors: ["'none'"] },
          }
        : false,
      crossOriginResourcePolicy: { policy: 'cross-origin' },
    }),
  );

  // Un cuerpo más grande responde 413 antes de llegar a los controladores.
  (app as NestExpressApplication).useBodyParser('json', {
    limit: LIMITE_CUERPO_JSON,
  });

  // CORS para la app web. Solo las cabeceras que la app usa; el token va en
  // Authorization, así que no hacen falta cookies (credentials).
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

  // La documentación (Swagger) solo fuera de producción: en producción no se
  // publica el mapa completo de la API.
  if (enProduccion) return;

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
