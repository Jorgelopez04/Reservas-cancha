import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, asc, count, desc, eq, isNotNull, isNull, lt } from 'drizzle-orm';
import { alias } from 'drizzle-orm/pg-core';
import type {
  BaseDeDatos,
  Ejecutor,
  Transaccion,
} from '../../database/base-de-datos.js';
import {
  deudas,
  type EstadoReporteDano,
  evidenciasDano,
  perfiles,
  recursos,
  reportesDano,
  reservas,
} from '../../database/esquema.js';
import type { TipoFoto } from './reglas-deudas.js';

const cliente = alias(perfiles, 'cliente');
const reportadoPor = alias(perfiles, 'reportado_por');

const columnasReporte = {
  id: reportesDano.id,
  estado: reportesDano.estado,
  descripcion: reportesDano.descripcion,
  valor: reportesDano.valor,
  valoradoEn: reportesDano.valoradoEn,
  creadoEn: reportesDano.creadoEn,
  reportadoPorId: reportesDano.reportadoPor,
  reportadoPor: reportadoPor.nombre,
  reserva: {
    id: reservas.id,
    inicio: reservas.inicio,
    fin: reservas.fin,
    recurso: recursos.nombre,
  },
  cliente: { id: cliente.id, nombre: cliente.nombre },
  deudaId: deudas.id,
};

const columnasFoto = {
  id: evidenciasDano.id,
  reporteId: evidenciasDano.reporteId,
  rutaStorage: evidenciasDano.rutaStorage,
  tipoMime: evidenciasDano.tipoMime,
  tamanoBytes: evidenciasDano.tamanoBytes,
  confirmadaEn: evidenciasDano.confirmadaEn,
};

export type Foto = typeof evidenciasDano.$inferSelect;

@Injectable()
export class DanosRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  enTransaccion<T>(trabajo: (tx: Transaccion) => Promise<T>): Promise<T> {
    return this.db.transaction(trabajo);
  }

  async bloquearReserva(tx: Ejecutor, id: string) {
    const [reserva] = await tx
      .select({
        id: reservas.id,
        clienteId: reservas.clienteId,
        estado: reservas.estado,
        fin: reservas.fin,
      })
      .from(reservas)
      .where(eq(reservas.id, id))
      .for('update');
    return reserva ?? null;
  }

  /**
   * Una confirmada cuyo turno terminó queda como `asistio`, como lo haría
   * la tarea automática, para que el daño quede sobre una reserva cerrada.
   */
  async cerrarAsistencia(tx: Ejecutor, reservaId: string, ahora: Date) {
    await tx
      .update(reservas)
      .set({ estado: 'asistio', asistenciaMarcadaEn: ahora })
      .where(
        and(eq(reservas.id, reservaId), eq(reservas.estado, 'confirmada')),
      );
  }

  async crearReporte(
    tx: Ejecutor,
    datos: { reservaId: string; reportadoPor: string; descripcion: string },
  ) {
    const [reporte] = await tx
      .insert(reportesDano)
      .values(datos)
      .returning({ id: reportesDano.id });
    return reporte.id;
  }

  /** El reporte bloqueado, con el fin del turno y el cliente de la reserva. */
  async bloquearReporte(tx: Ejecutor, id: string) {
    const [reporte] = await tx
      .select({
        id: reportesDano.id,
        estado: reportesDano.estado,
        reportadoPor: reportesDano.reportadoPor,
        clienteId: reservas.clienteId,
        fin: reservas.fin,
      })
      .from(reportesDano)
      .innerJoin(reservas, eq(reservas.id, reportesDano.reservaId))
      .where(eq(reportesDano.id, id))
      .for('update', { of: reportesDano });
    return reporte ?? null;
  }

  private consultaReportes() {
    return this.db
      .select(columnasReporte)
      .from(reportesDano)
      .innerJoin(reservas, eq(reservas.id, reportesDano.reservaId))
      .innerJoin(recursos, eq(recursos.id, reservas.recursoId))
      .innerJoin(cliente, eq(cliente.id, reservas.clienteId))
      .innerJoin(reportadoPor, eq(reportadoPor.id, reportesDano.reportadoPor))
      .leftJoin(deudas, eq(deudas.reporteDanoId, reportesDano.id))
      .$dynamic();
  }

  async buscarReporte(id: string) {
    const [reporte] = await this.consultaReportes().where(
      eq(reportesDano.id, id),
    );
    return reporte ?? null;
  }

  listar(filtro: { estado?: EstadoReporteDano; reportadoPor?: string }) {
    return this.consultaReportes()
      .where(
        and(
          filtro.estado ? eq(reportesDano.estado, filtro.estado) : undefined,
          filtro.reportadoPor
            ? eq(reportesDano.reportadoPor, filtro.reportadoPor)
            : undefined,
        ),
      )
      .orderBy(desc(reportesDano.creadoEn));
  }

  async contarFotos(tx: Ejecutor, reporteId: string) {
    const [fila] = await tx
      .select({ total: count() })
      .from(evidenciasDano)
      .where(eq(evidenciasDano.reporteId, reporteId));
    return fila.total;
  }

  async crearFoto(
    tx: Ejecutor,
    datos: {
      reporteId: string;
      rutaStorage: string;
      tipoMime: TipoFoto;
      tamanoBytes: number;
      creadoEn: Date;
    },
  ) {
    const [foto] = await tx
      .insert(evidenciasDano)
      .values(datos)
      .returning(columnasFoto);
    return foto;
  }

  async buscarFoto(reporteId: string, fotoId: string) {
    const [foto] = await this.db
      .select({ ...columnasFoto, reportadoPor: reportesDano.reportadoPor })
      .from(evidenciasDano)
      .innerJoin(reportesDano, eq(reportesDano.id, evidenciasDano.reporteId))
      .where(
        and(
          eq(evidenciasDano.id, fotoId),
          eq(evidenciasDano.reporteId, reporteId),
        ),
      );
    return foto ?? null;
  }

  async confirmarFoto(id: string, ahora: Date) {
    const [foto] = await this.db
      .update(evidenciasDano)
      .set({ confirmadaEn: ahora })
      .where(eq(evidenciasDano.id, id))
      .returning(columnasFoto);
    return foto;
  }

  async borrarFoto(id: string) {
    await this.db.delete(evidenciasDano).where(eq(evidenciasDano.id, id));
  }

  fotosConfirmadas(reporteId: string) {
    return this.db
      .select(columnasFoto)
      .from(evidenciasDano)
      .where(
        and(
          eq(evidenciasDano.reporteId, reporteId),
          isNotNull(evidenciasDano.confirmadaEn),
        ),
      )
      .orderBy(asc(evidenciasDano.creadoEn));
  }

  fotosSinConfirmar(creadasAntesDe: Date) {
    return this.db
      .select(columnasFoto)
      .from(evidenciasDano)
      .where(
        and(
          isNull(evidenciasDano.confirmadaEn),
          lt(evidenciasDano.creadoEn, creadasAntesDe),
        ),
      )
      .limit(100);
  }

  async cerrarReporte(
    tx: Ejecutor,
    id: string,
    cambios: {
      estado: Exclude<EstadoReporteDano, 'pendiente_valoracion'>;
      valor: number | null;
      porId: string;
      ahora: Date;
    },
  ) {
    await tx
      .update(reportesDano)
      .set({
        estado: cambios.estado,
        valor: cambios.valor,
        valoradoPor: cambios.porId,
        valoradoEn: cambios.ahora,
      })
      .where(eq(reportesDano.id, id));
  }

  async crearDeuda(
    tx: Ejecutor,
    datos: {
      clienteId: string;
      reporteDanoId: string;
      monto: number;
      venceEn: Date;
    },
  ) {
    const [deuda] = await tx
      .insert(deudas)
      .values(datos)
      .returning({ id: deudas.id });
    return deuda.id;
  }
}
