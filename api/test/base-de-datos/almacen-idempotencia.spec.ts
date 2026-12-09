import type { PGlite } from '@electric-sql/pglite';
import { IdempotencyStorage } from '@nestjs/idempotency';
import { idempotencyStoreContract } from '@nestjs/idempotency/testing';
import { drizzle } from 'drizzle-orm/pglite';
import { AlmacenIdempotencia } from '../../src/database/almacen-idempotencia.js';
import type { BaseDeDatos } from '../../src/database/base-de-datos.js';
import { crearBaseDePrueba } from '../soporte/base-de-prueba.js';

/**
 * El almacén de claves de idempotencia contra la suite de contrato oficial
 * de @nestjs/idempotency, sobre PGlite con las migraciones reales. PGlite
 * atiende una conexión, así que las carreras se serializan; aun así, la
 * suite verifica que de varias peticiones con la misma clave solo una gane.
 */
describe('AlmacenIdempotencia', () => {
  let pg: PGlite;
  let almacen: AlmacenIdempotencia;

  beforeAll(async () => {
    pg = await crearBaseDePrueba();
    almacen = new AlmacenIdempotencia(
      drizzle({ client: pg }) as unknown as BaseDeDatos,
      new IdempotencyStorage(),
    );
  }, 60_000);

  afterAll(() => pg.close());

  describe('contrato de IdempotencyStore', () => {
    // El almacén lee Date.now(): solo se falsea Date, el driver conserva sus timers.
    beforeEach(() => vi.useFakeTimers({ toFake: ['Date'] }));
    afterEach(() => vi.useRealTimers());

    for (const caso of idempotencyStoreContract(() => almacen, {
      advanceTime: (ms) => vi.setSystemTime(Date.now() + ms),
      concurrent: true,
    })) {
      it(caso.name, caso.run);
    }
  });

  it('purga solo las claves vencidas', async () => {
    await almacen.acquire('purga:viva', 'a', 'h', 60_000);
    await almacen.acquire('purga:vencida', 'b', 'h', 1);
    await new Promise((r) => setTimeout(r, 5));

    expect(await almacen.purgar()).toBeGreaterThanOrEqual(1);
    const { rows } = await pg.query<{ key: string }>(
      `select key from idempotency_keys where key like 'purga:%'`,
    );
    expect(rows.map((r) => r.key)).toEqual(['purga:viva']);
  });
});
