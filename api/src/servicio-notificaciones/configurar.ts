import type { INestApplication } from '@nestjs/common';
import type { NestApplicationOptions } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import helmet from 'helmet';
import { opcionesDeArranque } from '../arranque.js';
import { LIMITE_CUERPO_JSON } from '../configurar-app.js';

/**
 * Con el cuerpo original de cada petición (`rawBody`): la firma de un
 * webhook se verifica sobre los bytes que llegaron, no sobre el JSON ya
 * interpretado.
 */
export function opcionesDelServicio(): NestApplicationOptions {
  return { ...opcionesDeArranque(), rawBody: true };
}

/**
 * Configuración compartida por main.ts, Lambda y las pruebas. El servicio
 * no tiene navegador ni usuarios: sin CORS ni Swagger. Solo recibe al
 * monolito, que firma cada evento.
 */
export function configurarServicio(app: INestApplication): void {
  app.enableShutdownHooks();
  app.use(
    helmet({
      contentSecurityPolicy: {
        useDefaults: false,
        directives: { defaultSrc: ["'none'"], frameAncestors: ["'none'"] },
      },
    }),
  );
  (app as NestExpressApplication).useBodyParser('json', {
    limit: LIMITE_CUERPO_JSON,
  });
}
