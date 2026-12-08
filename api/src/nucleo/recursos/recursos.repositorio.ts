import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, asc, count, eq, type SQL } from 'drizzle-orm';
import type { BaseDeDatos, Ejecutor } from '../../database/base-de-datos.js';
import { recursos, reservas, tiposRecurso } from '../../database/esquema.js';
import { reservaVigenteAFuturo } from '../reservas/reservas-vigentes.js';

const columnas = {
  id: recursos.id,
  nombre: recursos.nombre,
  ubicacion: recursos.ubicacion,
  activo: recursos.activo,
  tipo: { codigo: tiposRecurso.codigo, nombre: tiposRecurso.nombre },
};

export interface FiltroRecursos {
  tipo?: string;
  incluirInactivos: boolean;
}

@Injectable()
export class RecursosRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  transaccion<T>(trabajo: (tx: Ejecutor) => Promise<T>): Promise<T> {
    return this.db.transaction(trabajo);
  }

  listar(filtro: FiltroRecursos) {
    const condiciones: SQL[] = [];
    if (filtro.tipo) condiciones.push(eq(tiposRecurso.codigo, filtro.tipo));
    if (!filtro.incluirInactivos) condiciones.push(eq(recursos.activo, true));

    return this.db
      .select(columnas)
      .from(recursos)
      .innerJoin(tiposRecurso, eq(tiposRecurso.id, recursos.tipoRecursoId))
      .where(and(...condiciones))
      .orderBy(asc(tiposRecurso.codigo), asc(recursos.nombre));
  }

  async buscar(id: string, ejecutor: Ejecutor = this.db) {
    const [recurso] = await ejecutor
      .select(columnas)
      .from(recursos)
      .innerJoin(tiposRecurso, eq(tiposRecurso.id, recursos.tipoRecursoId))
      .where(eq(recursos.id, id));
    return recurso ?? null;
  }

  async buscarTipo(codigo: string) {
    const [tipo] = await this.db
      .select({ id: tiposRecurso.id, activo: tiposRecurso.activo })
      .from(tiposRecurso)
      .where(eq(tiposRecurso.codigo, codigo));
    return tipo ?? null;
  }

  async crear(datos: typeof recursos.$inferInsert) {
    const [{ id }] = await this.db
      .insert(recursos)
      .values(datos)
      .returning({ id: recursos.id });
    return id;
  }

  /** Devuelve false si la cancha no existe. */
  async actualizar(
    id: string,
    cambios: Partial<
      Pick<typeof recursos.$inferInsert, 'nombre' | 'ubicacion' | 'activo'>
    >,
    ejecutor: Ejecutor = this.db,
  ): Promise<boolean> {
    const filas = await ejecutor
      .update(recursos)
      .set(cambios)
      .where(eq(recursos.id, id))
      .returning({ id: recursos.id });
    return filas.length > 0;
  }

  /**
   * Bloquea la fila de la cancha hasta el fin de la transacción. La creación
   * de reservas (paso 6) bloqueará la misma fila en modo compartido, así no
   * entra una reserva nueva mientras se desactiva.
   */
  async bloquear(id: string, ejecutor: Ejecutor): Promise<boolean> {
    const filas = await ejecutor
      .select({ id: recursos.id })
      .from(recursos)
      .where(eq(recursos.id, id))
      .for('update');
    return filas.length > 0;
  }

  async contarReservasVigentes(
    id: string,
    ahora: Date,
    ejecutor: Ejecutor = this.db,
  ): Promise<number> {
    const [fila] = await ejecutor
      .select({ total: count() })
      .from(reservas)
      .where(and(eq(reservas.recursoId, id), reservaVigenteAFuturo(ahora)));
    return fila?.total ?? 0;
  }
}
