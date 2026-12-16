import type { INestApplication } from '@nestjs/common';
import { InMemoryOutboxStore } from '@nestjs/outbox';
import { PostgresOutboxStore } from '@nestjs/outbox/postgres';
import { Test } from '@nestjs/testing';
import { PostgresWebhookStore } from '@nestjs/webhooks/postgres';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../src/app.module.js';
import { configurarApp } from '../src/configurar-app.js';

describe('App (e2e)', () => {
  let app: INestApplication<App>;

  beforeAll(async () => {
    // Sin base de datos: los stores de PostgreSQL del outbox y de los
    // webhooks verifican sus tablas al arrancar, así que aquí se usan los de
    // memoria (sin el de PostgreSQL, @nestjs/webhooks usa el suyo).
    const modulo = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(PostgresOutboxStore)
      .useValue(new InMemoryOutboxStore())
      .overrideProvider(PostgresWebhookStore)
      .useValue({})
      .compile();

    app = modulo.createNestApplication();
    configurarApp(app);
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  it('GET /health responde ok sin tocar la base de datos', () => {
    return request(app.getHttpServer())
      .get('/health')
      .expect(200)
      .expect({ status: 'ok' });
  });

  it('CORS: en desarrollo acepta la app web en localhost y rechaza otros orígenes', async () => {
    const permitido = await request(app.getHttpServer())
      .options('/api/reservas/mias')
      .set('Origin', 'http://localhost:5000')
      .set('Access-Control-Request-Method', 'GET')
      .set('Access-Control-Request-Headers', 'authorization')
      .expect(204);
    expect(permitido.headers['access-control-allow-origin']).toBe(
      'http://localhost:5000',
    );
    expect(permitido.headers['access-control-allow-headers']).toContain(
      'Idempotency-Key',
    );

    const ajeno = await request(app.getHttpServer())
      .options('/api/reservas/mias')
      .set('Origin', 'https://otro-sitio.com')
      .set('Access-Control-Request-Method', 'GET');
    expect(ajeno.headers['access-control-allow-origin']).toBeUndefined();
  });

  it('GET /docs-json publica el documento OpenAPI', async () => {
    const respuesta = await request(app.getHttpServer())
      .get('/docs-json')
      .expect(200);

    expect(respuesta.body.info.title).toBe('API de Reservas');
    expect(respuesta.body.paths).toHaveProperty('/health');
  });
});
