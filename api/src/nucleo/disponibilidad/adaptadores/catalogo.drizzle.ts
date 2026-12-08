import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, asc, eq, inArray } from 'drizzle-orm';
import { horaCorta } from '../../../comun/fechas.js';
import type { BaseDeDatos } from '../../../database/base-de-datos.js';
import {
  catalogoAlquiler,
  recursos,
  sedes,
  tarifas,
  tiposRecurso,
} from '../../../database/esquema.js';
import type { HorarioSede, TipoDia } from '../../dominio/reglas-de-negocio.js';
import type {
  ArticuloAlquiler,
  CatalogoReservas,
  RecursoReservable,
  TipoReservable,
} from '../puertos.js';

const columnasTipo = {
  codigo: tiposRecurso.codigo,
  nombre: tiposRecurso.nombre,
  negocio: tiposRecurso.negocio,
};

const columnasRecurso = {
  id: recursos.id,
  nombre: recursos.nombre,
  ubicacion: recursos.ubicacion,
  tipo: columnasTipo,
};

/** Adaptador de PostgreSQL (Drizzle) para el puerto `CatalogoReservas`. */
@Injectable()
export class CatalogoDrizzle implements CatalogoReservas {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  async horarioSede(): Promise<HorarioSede | null> {
    const [sede] = await this.db
      .select({
        zonaHoraria: sedes.zonaHoraria,
        apertura: sedes.horaApertura,
        cierre: sedes.horaCierre,
      })
      .from(sedes)
      .where(eq(sedes.activa, true))
      .orderBy(asc(sedes.creadoEn))
      .limit(1);
    if (!sede) return null;
    return {
      zonaHoraria: sede.zonaHoraria,
      apertura: horaCorta(sede.apertura),
      cierre: horaCorta(sede.cierre),
    };
  }

  async tipoActivo(codigo: string): Promise<TipoReservable | null> {
    const [tipo] = await this.db
      .select(columnasTipo)
      .from(tiposRecurso)
      .where(
        and(eq(tiposRecurso.codigo, codigo), eq(tiposRecurso.activo, true)),
      );
    return tipo ?? null;
  }

  recursosActivos(codigoTipo: string): Promise<RecursoReservable[]> {
    return this.consultaRecursos()
      .where(
        and(
          eq(tiposRecurso.codigo, codigoTipo),
          eq(tiposRecurso.activo, true),
          eq(recursos.activo, true),
        ),
      )
      .orderBy(asc(recursos.nombre));
  }

  async recursoActivo(id: string): Promise<RecursoReservable | null> {
    const [recurso] = await this.consultaRecursos().where(
      and(
        eq(recursos.id, id),
        eq(recursos.activo, true),
        eq(tiposRecurso.activo, true),
      ),
    );
    return recurso ?? null;
  }

  async tarifa(codigoTipo: string, tipoDia: TipoDia): Promise<number | null> {
    const [fila] = await this.db
      .select({ precioHora: tarifas.precioHora })
      .from(tarifas)
      .innerJoin(tiposRecurso, eq(tiposRecurso.id, tarifas.tipoRecursoId))
      .where(
        and(eq(tiposRecurso.codigo, codigoTipo), eq(tarifas.tipoDia, tipoDia)),
      );
    return fila?.precioHora ?? null;
  }

  alquileresActivos(codigos: string[]): Promise<ArticuloAlquiler[]> {
    if (codigos.length === 0) return Promise.resolve([]);
    return this.db
      .select({
        codigo: catalogoAlquiler.codigo,
        nombre: catalogoAlquiler.nombre,
        precio: catalogoAlquiler.precio,
      })
      .from(catalogoAlquiler)
      .where(
        and(
          inArray(catalogoAlquiler.codigo, codigos),
          eq(catalogoAlquiler.activo, true),
        ),
      );
  }

  private consultaRecursos() {
    return this.db
      .select(columnasRecurso)
      .from(recursos)
      .innerJoin(tiposRecurso, eq(tiposRecurso.id, recursos.tipoRecursoId));
  }
}
