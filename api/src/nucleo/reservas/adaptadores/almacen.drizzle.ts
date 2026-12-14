import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import {
  and,
  asc,
  count,
  desc,
  eq,
  gt,
  inArray,
  isNull,
  lt,
  lte,
  sql,
} from 'drizzle-orm';
import type {
  BaseDeDatos,
  Transaccion,
} from '../../../database/base-de-datos.js';
import { codigoErrorPg, ERRORES_PG } from '../../../database/errores.js';
import {
  catalogoAlquiler,
  deudas,
  perfiles,
  recursos,
  reservaAlquileres,
  reservas,
  tiposRecurso,
} from '../../../database/esquema.js';
import {
  anularCobrosPendientes,
  encolarReembolsosDeReserva,
} from '../../../database/reembolsos.js';
import { Notificador } from '../../../comun/avisos/notificador.js';
import { TurnoOcupado } from '../../dominio/errores.js';
import type { Intervalo } from '../../dominio/reglas-de-negocio.js';
import type {
  AlmacenReservas,
  Devolucion,
  MotivoDevolucion,
  NuevaReserva,
  OperacionesReserva,
  ReservaACancelar,
  ReservaGuardada,
} from '../puertos.js';

const columnas = {
  id: reservas.id,
  clienteId: reservas.clienteId,
  estado: reservas.estado,
  inicio: reservas.inicio,
  fin: reservas.fin,
  precioRecurso: reservas.precioRecurso,
  precioAlquileres: reservas.precioAlquileres,
  precioTotal: sql<number>`${reservas.precioTotal}`.mapWith(Number),
  pagoVenceEn: reservas.pagoVenceEn,
  canceladaEn: reservas.canceladaEn,
  motivoCancelacion: reservas.motivoCancelacion,
  creadoEn: reservas.creadoEn,
  // Drizzle solo anida un nivel; el recurso y su tipo se arman al leer.
  recurso: {
    id: recursos.id,
    nombre: recursos.nombre,
    tipoCodigo: tiposRecurso.codigo,
    tipoNombre: tiposRecurso.nombre,
  },
};

type FilaReserva = Omit<ReservaGuardada, 'recurso' | 'alquileres'> & {
  recurso: {
    id: string;
    nombre: string;
    tipoCodigo: string;
    tipoNombre: string;
  };
};

class OperacionesDrizzle implements OperacionesReserva {
  /** Si la transacción dejó correos en el outbox. */
  avisos = 0;

  constructor(
    private readonly tx: Transaccion,
    private readonly notificador: Notificador,
  ) {}

  async bloquearCliente(clienteId: string) {
    await this.tx
      .select({ id: perfiles.id })
      .from(perfiles)
      .where(eq(perfiles.id, clienteId))
      .for('update');
  }

  async bloquearRecurso(recursoId: string) {
    const [recurso] = await this.tx
      .select({ activo: recursos.activo })
      .from(recursos)
      .where(eq(recursos.id, recursoId))
      // Choca con otras reservas y con la desactivación de la misma cancha,
      // pero no con las llaves foráneas que apuntan a ella.
      .for('no key update');
    return recurso?.activo ?? false;
  }

  async tieneDeudaVencida(clienteId: string, ahora: Date) {
    const filas = await this.tx
      .select({ id: deudas.id })
      .from(deudas)
      .where(
        and(
          eq(deudas.clienteId, clienteId),
          isNull(deudas.pagadaEn),
          lte(deudas.venceEn, ahora),
        ),
      )
      .limit(1);
    return filas.length > 0;
  }

  async contarPendientesVigentes(clienteId: string, ahora: Date) {
    const [fila] = await this.tx
      .select({ total: count() })
      .from(reservas)
      .where(
        and(
          eq(reservas.clienteId, clienteId),
          eq(reservas.estado, 'pendiente_pago'),
          gt(reservas.pagoVenceEn, ahora),
        ),
      );
    return fila?.total ?? 0;
  }

  async expirarPendientesVencidas(
    recursoId: string,
    intervalo: Intervalo,
    ahora: Date,
  ) {
    await this.tx
      .update(reservas)
      .set({ estado: 'expirada' })
      .where(
        and(
          eq(reservas.recursoId, recursoId),
          eq(reservas.estado, 'pendiente_pago'),
          lte(reservas.pagoVenceEn, ahora),
          lt(reservas.inicio, intervalo.fin),
          gt(reservas.fin, intervalo.inicio),
        ),
      );
  }

  async insertar(reserva: NuevaReserva) {
    try {
      const [{ id }] = await this.tx
        .insert(reservas)
        .values({
          clienteId: reserva.clienteId,
          recursoId: reserva.recursoId,
          inicio: reserva.inicio,
          fin: reserva.fin,
          estado: 'pendiente_pago',
          precioRecurso: reserva.precioRecurso,
          precioAlquileres: reserva.precioAlquileres,
          pagoVenceEn: reserva.pagoVenceEn,
        })
        .returning({ id: reservas.id });

      if (reserva.alquileres.length > 0) {
        const articulos = await this.tx
          .select({ id: catalogoAlquiler.id, codigo: catalogoAlquiler.codigo })
          .from(catalogoAlquiler)
          .where(
            inArray(
              catalogoAlquiler.codigo,
              reserva.alquileres.map((a) => a.codigo),
            ),
          );
        await this.tx.insert(reservaAlquileres).values(
          reserva.alquileres.map((a) => ({
            reservaId: id,
            articuloId: articulos.find((art) => art.codigo === a.codigo)!.id,
            cantidad: a.cantidad,
            precioUnitario: a.precioUnitario,
          })),
        );
      }
      // El aviso de "reserva creada" se guarda con la reserva.
      await this.notificador.reservaCreada(this.tx, id);
      this.avisos++;
      return id;
    } catch (error) {
      if (codigoErrorPg(error) === ERRORES_PG.exclusion)
        throw new TurnoOcupado();
      throw error;
    }
  }

  async bloquearReserva(id: string): Promise<ReservaACancelar | null> {
    const [reserva] = await this.tx
      .select({
        id: reservas.id,
        clienteId: reservas.clienteId,
        estado: reservas.estado,
        inicio: reservas.inicio,
        fin: reservas.fin,
        pagoVenceEn: reservas.pagoVenceEn,
        negocio: tiposRecurso.negocio,
      })
      .from(reservas)
      .innerJoin(recursos, eq(recursos.id, reservas.recursoId))
      .innerJoin(tiposRecurso, eq(tiposRecurso.id, recursos.tipoRecursoId))
      .where(eq(reservas.id, id))
      // Solo la fila de la reserva: la cancha y su tipo no se bloquean.
      .for('update', { of: reservas });
    return reserva ?? null;
  }

  async cancelar(
    id: string,
    datos: { porId: string; motivo: string | null; ahora: Date },
  ) {
    await this.tx
      .update(reservas)
      .set({
        estado: 'cancelada',
        canceladaEn: datos.ahora,
        canceladaPor: datos.porId,
        motivoCancelacion: datos.motivo,
      })
      .where(eq(reservas.id, id));
  }

  anularCobrosPendientes(reservaId: string) {
    return anularCobrosPendientes(this.tx, reservaId);
  }

  encolarReembolsos(reservaId: string, motivo: MotivoDevolucion, ahora: Date) {
    return encolarReembolsosDeReserva(this.tx, reservaId, motivo, ahora);
  }

  async avisarCancelacion(
    reservaId: string,
    datos: { devolucion: Devolucion; motivo: string | null },
  ) {
    await this.notificador.reservaCancelada(this.tx, reservaId, datos);
    this.avisos++;
  }
}

/** Adaptador de PostgreSQL (Drizzle) para el puerto `AlmacenReservas`. */
@Injectable()
export class AlmacenReservasDrizzle implements AlmacenReservas {
  constructor(
    @InjectDrizzle() private readonly db: BaseDeDatos,
    private readonly notificador: Notificador,
  ) {}

  /**
   * Si PostgreSQL aborta la transacción por un interbloqueo (40P01), se
   * repite una vez: al repetir ya ve lo que la otra transacción confirmó.
   */
  async enTransaccion<T>(
    trabajo: (operaciones: OperacionesReserva) => Promise<T>,
  ): Promise<T> {
    for (let intento = 1; ; intento++) {
      try {
        const operaciones = await this.db.transaction(async (tx) => {
          const ops = new OperacionesDrizzle(tx, this.notificador);
          return { ops, resultado: await trabajo(ops) };
        });
        // Ya confirmada: el relay envía los correos sin esperar al sondeo.
        if (operaciones.ops.avisos) this.notificador.despertar();
        return operaciones.resultado;
      } catch (error) {
        if (intento >= 2 || codigoErrorPg(error) !== ERRORES_PG.interbloqueo)
          throw error;
      }
    }
  }

  async buscar(id: string) {
    const [reserva] = await this.consulta().where(eq(reservas.id, id));
    if (!reserva) return null;
    return (await this.conAlquileres([reserva]))[0];
  }

  async delCliente(clienteId: string) {
    const lista = await this.consulta()
      .where(eq(reservas.clienteId, clienteId))
      .orderBy(desc(reservas.inicio));
    return this.conAlquileres(lista);
  }

  async expirarVencidas(ahora: Date) {
    const vencida = and(
      eq(reservas.estado, 'pendiente_pago'),
      lte(reservas.pagoVenceEn, ahora),
    );
    // `skip locked`: salta las filas que otra transacción tiene tomadas (un
    // pago que se está confirmando, una reserva que se está creando). Así
    // esta tarea nunca espera ni se interbloquea; las saltadas caen en la
    // siguiente pasada.
    const candidatas = this.db
      .select({ id: reservas.id })
      .from(reservas)
      .where(vencida)
      .for('update', { skipLocked: true });
    const cambiadas = await this.db
      .update(reservas)
      .set({ estado: 'expirada' })
      .where(and(inArray(reservas.id, candidatas), vencida))
      .returning({ id: reservas.id });
    return cambiadas.length;
  }

  private consulta() {
    return this.db
      .select(columnas)
      .from(reservas)
      .innerJoin(recursos, eq(recursos.id, reservas.recursoId))
      .innerJoin(tiposRecurso, eq(tiposRecurso.id, recursos.tipoRecursoId));
  }

  private async conAlquileres(
    lista: FilaReserva[],
  ): Promise<ReservaGuardada[]> {
    if (lista.length === 0) return [];
    const lineas = await this.db
      .select({
        reservaId: reservaAlquileres.reservaId,
        codigo: catalogoAlquiler.codigo,
        nombre: catalogoAlquiler.nombre,
        cantidad: reservaAlquileres.cantidad,
        precioUnitario: reservaAlquileres.precioUnitario,
      })
      .from(reservaAlquileres)
      .innerJoin(
        catalogoAlquiler,
        eq(catalogoAlquiler.id, reservaAlquileres.articuloId),
      )
      .where(
        inArray(
          reservaAlquileres.reservaId,
          lista.map((r) => r.id),
        ),
      )
      .orderBy(asc(catalogoAlquiler.nombre));

    return lista.map(({ recurso, ...reserva }) => ({
      ...reserva,
      recurso: {
        id: recurso.id,
        nombre: recurso.nombre,
        tipo: { codigo: recurso.tipoCodigo, nombre: recurso.tipoNombre },
      },
      alquileres: lineas
        .filter((l) => l.reservaId === reserva.id)
        .map((l) => ({
          codigo: l.codigo,
          nombre: l.nombre,
          cantidad: l.cantidad,
          precioUnitario: l.precioUnitario,
        })),
    }));
  }
}
