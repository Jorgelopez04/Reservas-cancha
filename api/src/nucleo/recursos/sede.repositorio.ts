import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, asc, count, eq, or, sql } from 'drizzle-orm';
import type { BaseDeDatos, Ejecutor } from '../../database/base-de-datos.js';
import { recursos, reservas, sedes } from '../../database/esquema.js';
import { reservaVigenteAFuturo } from '../../database/reservas-vigentes.js';

const columnas = {
  id: sedes.id,
  nombre: sedes.nombre,
  direccion: sedes.direccion,
  zonaHoraria: sedes.zonaHoraria,
  horaApertura: sedes.horaApertura,
  horaCierre: sedes.horaCierre,
};

export type Sede = {
  id: string;
  nombre: string;
  direccion: string;
  zonaHoraria: string;
  horaApertura: string;
  horaCierre: string;
};

type CambiosSede = Partial<
  Pick<Sede, 'nombre' | 'direccion' | 'horaApertura' | 'horaCierre'>
>;

@Injectable()
export class SedeRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  transaccion<T>(trabajo: (tx: Ejecutor) => Promise<T>): Promise<T> {
    return this.db.transaction(trabajo);
  }

  /**
   * La sede activa (por ahora hay una sola). Con `bloquear`, la fila queda
   * bloqueada hasta el fin de la transacción para que nadie la cambie a la vez.
   */
  async principal(
    ejecutor: Ejecutor = this.db,
    { bloquear = false } = {},
  ): Promise<Sede | null> {
    const consulta = ejecutor
      .select(columnas)
      .from(sedes)
      .where(eq(sedes.activa, true))
      .orderBy(asc(sedes.creadoEn))
      .limit(1);
    const [sede] = await (bloquear ? consulta.for('update') : consulta);
    return sede ?? null;
  }

  async actualizar(
    id: string,
    cambios: CambiosSede,
    ejecutor: Ejecutor = this.db,
  ) {
    const [sede] = await ejecutor
      .update(sedes)
      .set(cambios)
      .where(eq(sedes.id, id))
      .returning(columnas);
    return sede;
  }

  /** Reservas vigentes de la sede que quedarían fuera de un horario nuevo. */
  async contarReservasFueraDeHorario(
    sede: Pick<Sede, 'id' | 'zonaHoraria'>,
    apertura: string,
    cierre: string,
    ahora: Date,
    ejecutor: Ejecutor = this.db,
  ): Promise<number> {
    const horaLocal = (columna: typeof reservas.inicio) =>
      sql`(${columna} at time zone ${sede.zonaHoraria})::time`;

    const [fila] = await ejecutor
      .select({ total: count() })
      .from(reservas)
      .innerJoin(recursos, eq(recursos.id, reservas.recursoId))
      .where(
        and(
          eq(recursos.sedeId, sede.id),
          reservaVigenteAFuturo(ahora),
          or(
            sql`${horaLocal(reservas.inicio)} < ${apertura}::time`,
            sql`${horaLocal(reservas.fin)} > ${cierre}::time`,
          ),
        ),
      );
    return fila?.total ?? 0;
  }
}
