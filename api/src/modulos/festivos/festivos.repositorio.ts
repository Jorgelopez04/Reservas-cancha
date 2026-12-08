import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, asc, between, eq, notInArray, sql } from 'drizzle-orm';
import type { BaseDeDatos } from '../../database/base-de-datos.js';
import { festivos } from '../../database/esquema.js';
import type { Festivo } from './fuente-festivos.js';

const delAnio = (anio: number) =>
  between(festivos.fecha, `${anio}-01-01`, `${anio}-12-31`);

@Injectable()
export class FestivosRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  listar(anio: number) {
    return this.db
      .select()
      .from(festivos)
      .where(delAnio(anio))
      .orderBy(asc(festivos.fecha));
  }

  async buscar(fecha: string) {
    const [festivo] = await this.db
      .select()
      .from(festivos)
      .where(eq(festivos.fecha, fecha));
    return festivo ?? null;
  }

  /** Un año está sincronizado si ya tiene festivos traídos de Nager. */
  async anioSincronizado(anio: number): Promise<boolean> {
    const filas = await this.db
      .select({ fecha: festivos.fecha })
      .from(festivos)
      .where(and(delAnio(anio), eq(festivos.fuente, 'nager')))
      .limit(1);
    return filas.length > 0;
  }

  /** Devuelve null si ya existe un festivo en esa fecha. */
  async crearManual(fecha: string, nombre: string) {
    const [festivo] = await this.db
      .insert(festivos)
      .values({ fecha, nombre, fuente: 'manual' })
      .onConflictDoNothing()
      .returning();
    return festivo ?? null;
  }

  async eliminar(fecha: string) {
    await this.db.delete(festivos).where(eq(festivos.fecha, fecha));
  }

  /**
   * Deja los festivos oficiales del año iguales a la lista recibida, sin
   * tocar los manuales: si el admin creó uno en la misma fecha, se respeta.
   */
  async reemplazarOficiales(anio: number, lista: Festivo[]) {
    await this.db.transaction(async (tx) => {
      await tx.delete(festivos).where(
        and(
          delAnio(anio),
          eq(festivos.fuente, 'nager'),
          notInArray(
            festivos.fecha,
            lista.map((festivo) => festivo.fecha),
          ),
        ),
      );
      await tx
        .insert(festivos)
        .values(
          lista.map((festivo) => ({ ...festivo, fuente: 'nager' as const })),
        )
        .onConflictDoUpdate({
          target: festivos.fecha,
          set: { nombre: sql`excluded.nombre` },
          setWhere: eq(festivos.fuente, 'nager'),
        });
    });
  }
}
