import type { PGlite } from '@electric-sql/pglite';
import { eq, is } from 'drizzle-orm';
import { getTableConfig, PgTable } from 'drizzle-orm/pg-core';
import { drizzle } from 'drizzle-orm/pglite';
import * as esquema from '../../src/database/esquema.js';
import * as esquemaNotificaciones from '../../src/modulos/notificaciones/esquema.js';
import { crearBaseDePrueba } from '../soporte/base-de-prueba.js';

// Las tablas compartidas y las que son de un solo módulo.
const tablas = (
  [
    ...Object.values(esquema),
    ...Object.values(esquemaNotificaciones),
  ] as unknown[]
).filter((valor): valor is PgTable => is(valor, PgTable));

/**
 * El esquema de Drizzle se escribe a mano. Estas pruebas fallan si se
 * desalinea de la migración SQL (tabla o columna de más o de menos).
 */
describe('Esquema de Drizzle frente a la migración', () => {
  let db: PGlite;

  beforeAll(async () => {
    db = await crearBaseDePrueba();
  });

  afterAll(async () => {
    await db.close();
  });

  it('declara todas las tablas públicas de la migración', async () => {
    const { rows } = await db.query<{ tablename: string }>(
      `select tablename from pg_tables where schemaname = 'public' order by tablename`,
    );

    const enDrizzle = tablas.map((t) => getTableConfig(t).name).sort();
    expect(enDrizzle).toEqual(rows.map((r) => r.tablename));
  });

  it.each(tablas.map((t) => [getTableConfig(t).name, t] as const))(
    'la tabla %s tiene las mismas columnas',
    async (nombre, tabla) => {
      const { rows } = await db.query<{ column_name: string }>(
        `select column_name from information_schema.columns
         where table_schema = 'public' and table_name = $1
         order by column_name`,
        [nombre],
      );

      const enDrizzle = getTableConfig(tabla)
        .columns.map((c) => c.name)
        .sort();
      expect(enDrizzle).toEqual(rows.map((r) => r.column_name));
    },
  );

  it('consulta con Drizzle los datos iniciales', async () => {
    const orm = drizzle({ client: db });

    const [futbol11] = await orm
      .select({ nombre: esquema.tiposRecurso.nombre })
      .from(esquema.tiposRecurso)
      .where(eq(esquema.tiposRecurso.codigo, 'futbol_11'));

    expect(futbol11).toEqual({ nombre: 'Fútbol 11' });
  });
});
