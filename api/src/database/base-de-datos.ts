import type { NodePgDatabase } from 'drizzle-orm/node-postgres';

/** Tipo de la base de datos que se inyecta con `@InjectDrizzle()`. */
export type BaseDeDatos = NodePgDatabase;
