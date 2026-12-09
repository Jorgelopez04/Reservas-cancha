import { createHash } from 'node:crypto';
import { Injectable, Logger } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import {
  type IdempotencyAcquireResult,
  IdempotencyStorage,
  type IdempotencyStore,
  type IdempotencyStoredPayload,
} from '@nestjs/idempotency';
import { Interval } from '@nestjs/schedule';
import { and, eq, gt, inArray, lte } from 'drizzle-orm';
import type { BaseDeDatos } from './base-de-datos.js';
import { idempotencyKeys } from './esquema.js';

const { keyHash, owner: columnaDueno, expiresAt } = idempotencyKeys;

/**
 * Guarda las claves de idempotencia en PostgreSQL, para que un reintento
 * encuentre la respuesta aunque la API se haya reiniciado o lo atienda
 * otra instancia.
 *
 * Cada método es una sola sentencia, que PostgreSQL ejecuta de forma
 * atómica: de varias peticiones con la misma clave, solo una toma el
 * bloqueo. `owner` identifica cada intento; si un intento pierde su
 * bloqueo (su instancia se cayó y otro lo tomó), sus escrituras no hacen
 * nada.
 */
@Injectable()
export class AlmacenIdempotencia implements IdempotencyStore {
  private readonly logger = new Logger(AlmacenIdempotencia.name);

  constructor(
    @InjectDrizzle() private readonly db: BaseDeDatos,
    registro: IdempotencyStorage,
  ) {
    registro.registerSource(this);
  }

  async acquire(
    key: string,
    owner: string,
    fingerprint: string,
    lockTtl: number,
  ): Promise<IdempotencyAcquireResult> {
    const hash = hashDe(key);
    // Solo hay otra vuelta si la fila se liberó o venció entre las dos
    // sentencias.
    for (let intento = 0; intento < 5; intento++) {
      const ahora = Date.now();
      const bloqueo = {
        fingerprint,
        owner,
        response: null,
        expiresAt: ahora + lockTtl,
      };
      // Inserta el bloqueo o toma una fila vencida. Entre varias peticiones
      // simultáneas, PostgreSQL deja escribir a una y vuelve a evaluar
      // `setWhere` para las demás contra la fila ganadora: no reciben fila.
      const tomada = await this.db
        .insert(idempotencyKeys)
        .values({ keyHash: hash, key, ...bloqueo })
        .onConflictDoUpdate({
          target: keyHash,
          set: bloqueo,
          setWhere: lte(expiresAt, ahora),
        })
        .returning({ keyHash });
      if (tomada.length) {
        return { state: 'acquired' };
      }

      const [fila] = await this.db
        .select()
        .from(idempotencyKeys)
        .where(eq(keyHash, hash));
      if (fila && fila.expiresAt > ahora) {
        return fila.response === null
          ? { state: 'in-flight', fingerprint: fila.fingerprint }
          : {
              state: 'completed',
              fingerprint: fila.fingerprint,
              response: fila.response,
            };
      }
    }
    throw new Error(`La clave de idempotencia "${key}" no deja de cambiar`);
  }

  async complete(
    key: string,
    owner: string,
    response: IdempotencyStoredPayload,
    ttl: number,
  ): Promise<boolean> {
    const ahora = Date.now();
    const filas = await this.db
      .update(idempotencyKeys)
      .set({ owner: null, response, expiresAt: ahora + ttl })
      .where(this.deDueno(key, owner, ahora))
      .returning({ keyHash });
    return filas.length === 1;
  }

  async release(key: string, owner: string): Promise<boolean> {
    const filas = await this.db
      .delete(idempotencyKeys)
      .where(this.deDueno(key, owner, Date.now()))
      .returning({ keyHash });
    return filas.length === 1;
  }

  async extend(key: string, owner: string, lockTtl: number): Promise<boolean> {
    const ahora = Date.now();
    const filas = await this.db
      .update(idempotencyKeys)
      .set({ expiresAt: ahora + lockTtl })
      .where(this.deDueno(key, owner, ahora))
      .returning({ keyHash });
    return filas.length === 1;
  }

  /**
   * Borra hasta `limite` filas vencidas. Las vencidas ya se ignoran (y se
   * reutilizan con la misma clave); esto solo evita que la tabla crezca.
   */
  async purgar(limite = 1000): Promise<number> {
    const ahora = Date.now();
    const vencidas = this.db
      .select({ keyHash })
      .from(idempotencyKeys)
      .where(lte(expiresAt, ahora))
      .limit(limite);
    const borradas = await this.db
      .delete(idempotencyKeys)
      // Revisa otra vez el vencimiento: una fila retomada entre tanto se queda.
      .where(and(inArray(keyHash, vencidas), lte(expiresAt, ahora)))
      .returning({ keyHash });
    return borradas.length;
  }

  @Interval(60 * 60 * 1000)
  async purgarCadaHora() {
    try {
      const borradas = await this.purgar();
      if (borradas) {
        this.logger.log(
          `Claves de idempotencia vencidas borradas: ${borradas}`,
        );
      }
    } catch (error) {
      this.logger.warn(
        'No se pudieron purgar las claves de idempotencia vencidas',
        error instanceof Error ? error.stack : String(error),
      );
    }
  }

  /** El bloqueo del intento `owner`, si aún lo tiene y no ha vencido. */
  private deDueno(key: string, owner: string, ahora: number) {
    return and(
      eq(keyHash, hashDe(key)),
      eq(columnaDueno, owner),
      gt(expiresAt, ahora),
    );
  }
}

function hashDe(key: string) {
  return createHash('sha256').update(key).digest('hex');
}
