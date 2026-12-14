import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, gt, inArray, lt } from 'drizzle-orm';
import type { BaseDeDatos } from '../../../database/base-de-datos.js';
import { reservas } from '../../../database/esquema.js';
import type { Intervalo } from '../../dominio/reglas-de-negocio.js';
import { reservaQueOcupa } from '../../../database/reservas-vigentes.js';
import type { OcupacionesReservas } from '../puertos.js';

/** Adaptador de PostgreSQL (Drizzle) para el puerto `OcupacionesReservas`. */
@Injectable()
export class OcupacionesDrizzle implements OcupacionesReservas {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  deRecursos(recursoIds: string[], rango: Intervalo, ahora: Date) {
    if (recursoIds.length === 0) return Promise.resolve([]);
    return this.db
      .select({
        recursoId: reservas.recursoId,
        inicio: reservas.inicio,
        fin: reservas.fin,
      })
      .from(reservas)
      .where(
        and(
          inArray(reservas.recursoId, recursoIds),
          lt(reservas.inicio, rango.fin),
          gt(reservas.fin, rango.inicio),
          reservaQueOcupa(ahora),
        ),
      );
  }
}
