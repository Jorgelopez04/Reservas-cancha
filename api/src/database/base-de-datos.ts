import type { NodePgDatabase } from 'drizzle-orm/node-postgres';

/** Tipo de la base de datos que se inyecta con `@InjectDrizzle()`. */
export type BaseDeDatos = NodePgDatabase;

/** Transacción abierta con `db.transaction(...)`. */
export type Transaccion = Parameters<
  Parameters<BaseDeDatos['transaction']>[0]
>[0];

/**
 * Lo que acepta un repositorio para ejecutar consultas: la base de datos o
 * una transacción en curso. Así un servicio agrupa varias operaciones de
 * distintos repositorios en una sola transacción.
 */
export type Ejecutor = BaseDeDatos | Transaccion;
