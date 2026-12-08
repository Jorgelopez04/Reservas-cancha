import {
  type INestApplication,
  StandardSchemaValidationPipe,
} from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';

/**
 * Configuración compartida por main.ts y las pruebas e2e,
 * para que las pruebas levanten la app igual que en ejecución real.
 */
export function configurarApp(app: INestApplication): void {
  app.setGlobalPrefix('api', { exclude: ['health', 'ready'] });
  app.enableShutdownHooks();
  // Valida los parámetros que declaran un esquema de Zod; responde 400.
  app.useGlobalPipes(new StandardSchemaValidationPipe());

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
