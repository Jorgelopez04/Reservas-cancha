import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, asc, eq, sql } from 'drizzle-orm';
import type { BaseDeDatos, Ejecutor } from '../../database/base-de-datos.js';
import {
  catalogoAlquiler,
  tarifas,
  type TIPOS_DIA,
  tiposRecurso,
} from '../../database/esquema.js';

type TipoDia = (typeof TIPOS_DIA)[number];

const columnasAlquiler = {
  codigo: catalogoAlquiler.codigo,
  nombre: catalogoAlquiler.nombre,
  precio: catalogoAlquiler.precio,
  activo: catalogoAlquiler.activo,
};

@Injectable()
export class TarifasRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  transaccion<T>(trabajo: (tx: Ejecutor) => Promise<T>): Promise<T> {
    return this.db.transaction(trabajo);
  }

  /** Una fila por tipo de cancha y tipo de día (left join: un tipo sin tarifa sale con null). */
  filasDeTarifas(codigo?: string, ejecutor: Ejecutor = this.db) {
    return ejecutor
      .select({
        codigo: tiposRecurso.codigo,
        nombre: tiposRecurso.nombre,
        tipoDia: tarifas.tipoDia,
        precioHora: tarifas.precioHora,
      })
      .from(tiposRecurso)
      .leftJoin(tarifas, eq(tarifas.tipoRecursoId, tiposRecurso.id))
      .where(
        and(
          eq(tiposRecurso.activo, true),
          codigo ? eq(tiposRecurso.codigo, codigo) : undefined,
        ),
      )
      .orderBy(asc(tiposRecurso.codigo));
  }

  async buscarTipo(codigo: string, ejecutor: Ejecutor = this.db) {
    const [tipo] = await ejecutor
      .select({ id: tiposRecurso.id })
      .from(tiposRecurso)
      .where(
        and(eq(tiposRecurso.codigo, codigo), eq(tiposRecurso.activo, true)),
      );
    return tipo ?? null;
  }

  async fijarTarifa(
    tipoRecursoId: string,
    tipoDia: TipoDia,
    precioHora: number,
    ejecutor: Ejecutor = this.db,
  ) {
    await ejecutor
      .insert(tarifas)
      .values({ tipoRecursoId, tipoDia, precioHora })
      .onConflictDoUpdate({
        target: [tarifas.tipoRecursoId, tarifas.tipoDia],
        set: { precioHora: sql`excluded.precio_hora` },
      });
  }

  listarAlquileres(incluirInactivos: boolean) {
    return this.db
      .select(columnasAlquiler)
      .from(catalogoAlquiler)
      .where(incluirInactivos ? undefined : eq(catalogoAlquiler.activo, true))
      .orderBy(asc(catalogoAlquiler.nombre));
  }

  async actualizarAlquiler(
    codigo: string,
    cambios: Partial<
      Pick<typeof catalogoAlquiler.$inferInsert, 'nombre' | 'precio' | 'activo'>
    >,
  ) {
    const [alquiler] = await this.db
      .update(catalogoAlquiler)
      .set(cambios)
      .where(eq(catalogoAlquiler.codigo, codigo))
      .returning(columnasAlquiler);
    return alquiler ?? null;
  }
}
