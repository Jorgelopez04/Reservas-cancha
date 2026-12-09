import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { and, eq, sql } from 'drizzle-orm';
import type {
  BaseDeDatos,
  Ejecutor,
  Transaccion,
} from '../../database/base-de-datos.js';
import { codigoErrorPg, ERRORES_PG } from '../../database/errores.js';
import {
  deudas,
  type EstadoPago,
  type MotivoReembolso,
  pagos,
  recursos,
  reservas,
} from '../../database/esquema.js';

const columnasPago = {
  id: pagos.id,
  reservaId: pagos.reservaId,
  deudaId: pagos.deudaId,
  tipo: pagos.tipo,
  monto: pagos.monto,
  estado: pagos.estado,
  referencia: pagos.referencia,
  idTransaccionProveedor: pagos.idTransaccionProveedor,
  requiereReembolso: pagos.requiereReembolso,
  motivoReembolso: pagos.motivoReembolso,
  creadoEn: pagos.creadoEn,
};

const columnasReserva = {
  id: reservas.id,
  clienteId: reservas.clienteId,
  recursoId: reservas.recursoId,
  estado: reservas.estado,
  inicio: reservas.inicio,
  pagoVenceEn: reservas.pagoVenceEn,
  precioTotal: sql<number>`${reservas.precioTotal}`.mapWith(Number),
};

export type Pago = NonNullable<
  Awaited<ReturnType<PagosRepositorio['buscarPago']>>
>;
export type ReservaDelPago = NonNullable<
  Awaited<ReturnType<PagosRepositorio['leerReserva']>>
>;

@Injectable()
export class PagosRepositorio {
  constructor(@InjectDrizzle() private readonly db: BaseDeDatos) {}

  enTransaccion<T>(trabajo: (tx: Transaccion) => Promise<T>): Promise<T> {
    return this.db.transaction(trabajo);
  }

  async leerReserva(
    reservaId: string,
    opciones: { ejecutor?: Ejecutor; bloquear?: boolean } = {},
  ) {
    const consulta = (opciones.ejecutor ?? this.db)
      .select(columnasReserva)
      .from(reservas)
      .where(eq(reservas.id, reservaId));
    const [reserva] = await (opciones.bloquear
      ? consulta.for('update')
      : consulta);
    return reserva ?? null;
  }

  /**
   * Bloquea la cancha igual que al crear una reserva (`no key update`), así
   * un pago tardío y una reserva nueva del mismo turno no se cruzan.
   */
  async bloquearRecurso(tx: Ejecutor, recursoId: string): Promise<boolean> {
    const [recurso] = await tx
      .select({ activo: recursos.activo })
      .from(recursos)
      .where(eq(recursos.id, recursoId))
      .for('no key update');
    return recurso?.activo ?? false;
  }

  async buscarPago(pagoId: string, ejecutor: Ejecutor = this.db) {
    const [pago] = await ejecutor
      .select(columnasPago)
      .from(pagos)
      .where(eq(pagos.id, pagoId));
    return pago ?? null;
  }

  async bloquearPago(tx: Ejecutor, pagoId: string) {
    const [pago] = await tx
      .select(columnasPago)
      .from(pagos)
      .where(eq(pagos.id, pagoId))
      .for('update');
    return pago ?? null;
  }

  async buscarPorReferencia(referencia: string) {
    const [pago] = await this.db
      .select(columnasPago)
      .from(pagos)
      .where(eq(pagos.referencia, referencia));
    return pago ?? null;
  }

  async cobroPendiente(
    tx: Ejecutor,
    de: { reservaId: string } | { deudaId: string },
  ) {
    const [pago] = await tx
      .select(columnasPago)
      .from(pagos)
      .where(
        and(
          'reservaId' in de
            ? eq(pagos.reservaId, de.reservaId)
            : eq(pagos.deudaId, de.deudaId),
          eq(pagos.tipo, 'cobro'),
          eq(pagos.estado, 'pendiente'),
        ),
      );
    return pago ?? null;
  }

  async anularPago(tx: Ejecutor, pagoId: string) {
    await tx
      .update(pagos)
      .set({ estado: 'anulado' })
      .where(eq(pagos.id, pagoId));
  }

  async leerDeuda(
    deudaId: string,
    opciones: { ejecutor?: Ejecutor; bloquear?: boolean } = {},
  ) {
    const consulta = (opciones.ejecutor ?? this.db)
      .select({
        id: deudas.id,
        clienteId: deudas.clienteId,
        monto: deudas.monto,
        multa: deudas.multa,
        venceEn: deudas.venceEn,
        pagadaEn: deudas.pagadaEn,
      })
      .from(deudas)
      .where(eq(deudas.id, deudaId));
    const [deuda] = await (opciones.bloquear
      ? consulta.for('update')
      : consulta);
    return deuda ?? null;
  }

  /** Salda la deuda; si pagó a tiempo un cobro sin la multa, se la quita. */
  async saldarDeuda(
    tx: Ejecutor,
    deudaId: string,
    ahora: Date,
    quitarMulta: boolean,
  ) {
    await tx
      .update(deudas)
      .set({
        pagadaEn: ahora,
        ...(quitarMulta && { multa: 0, multaAplicadaEn: null }),
      })
      .where(eq(deudas.id, deudaId));
  }

  async crearCobro(
    tx: Ejecutor,
    datos: (
      | { reservaId: string; deudaId?: never }
      | { deudaId: string; reservaId?: never }
    ) & {
      monto: number;
      referencia: string;
      proveedor: string;
      creadoEn?: Date;
    },
  ) {
    const [pago] = await tx
      .insert(pagos)
      .values({ ...datos, tipo: 'cobro' })
      .returning(columnasPago);
    return pago;
  }

  async actualizarPago(
    tx: Ejecutor,
    pagoId: string,
    cambios: {
      estado: EstadoPago;
      idTransaccionProveedor: string;
      motivoReembolso?: MotivoReembolso;
    },
  ) {
    await tx
      .update(pagos)
      .set({
        estado: cambios.estado,
        idTransaccionProveedor: cambios.idTransaccionProveedor,
        ...(cambios.motivoReembolso && {
          requiereReembolso: true,
          motivoReembolso: cambios.motivoReembolso,
        }),
      })
      .where(eq(pagos.id, pagoId));
  }

  /**
   * Confirma la reserva. Devuelve false si la restricción EXCLUDE lo impide
   * (el turno ya es de otra reserva). Corre en un savepoint para que ese
   * error no aborte la transacción del pago.
   */
  async confirmarReserva(tx: Transaccion, reservaId: string): Promise<boolean> {
    try {
      await tx.transaction(async (savepoint) => {
        await savepoint
          .update(reservas)
          .set({ estado: 'confirmada' })
          .where(eq(reservas.id, reservaId));
      });
      return true;
    } catch (error) {
      if (codigoErrorPg(error) === ERRORES_PG.exclusion) return false;
      throw error;
    }
  }
}
