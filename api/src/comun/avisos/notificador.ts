import { Global, Injectable, Module } from '@nestjs/common';
import { Outbox } from '@nestjs/outbox';
import type { Transaccion } from '../../database/base-de-datos.js';
import {
  datosDeDeudas,
  datosDeReembolso,
  datosDeReserva,
} from '../../database/datos-de-avisos.js';
import type { Devolucion } from '../../nucleo/dominio/devoluciones.js';
import { type Evento, TEMAS } from './contrato.js';

/**
 * Publica los eventos para notificaciones en el outbox, dentro de la
 * transacción del hecho: si la transacción se revierte, el evento no
 * existe. Cada evento lleva los datos que esa transacción dejó escritos
 * (`contrato.ts`).
 *
 * Es parte del monolito, no de notificaciones: el que produce el hecho es
 * el que lo cuenta. Notificaciones solo recibe los eventos.
 */
@Injectable()
export class Notificador {
  constructor(private readonly outbox: Outbox<Transaccion>) {}

  async reservaCreada(tx: Transaccion, reservaId: string) {
    await this.publicar(tx, {
      tema: TEMAS.reservaCreada,
      reservaId,
      ...(await datosDeReserva(tx, reservaId)),
    });
  }

  async reservaConfirmada(tx: Transaccion, reservaId: string) {
    await this.publicar(tx, {
      tema: TEMAS.reservaConfirmada,
      reservaId,
      ...(await datosDeReserva(tx, reservaId)),
    });
  }

  async reservaCancelada(
    tx: Transaccion,
    reservaId: string,
    datos: { devolucion: Devolucion; motivo: string | null },
  ) {
    await this.publicar(tx, {
      tema: TEMAS.reservaCancelada,
      reservaId,
      ...(await datosDeReserva(tx, reservaId)),
      ...datos,
    });
  }

  /** Solo cuando el reembolso terminó: hecho o rechazado. */
  async reembolsoTerminado(tx: Transaccion, reembolsoId: string) {
    const { estado, ...datos } = await datosDeReembolso(tx, reembolsoId);
    if (estado !== 'aprobado' && estado !== 'rechazado') return;
    await this.publicar(tx, {
      tema: TEMAS.reembolsoTerminado,
      reembolsoId,
      ...datos,
      aprobado: estado === 'aprobado',
    });
  }

  async deudaCreada(tx: Transaccion, deudaId: string) {
    const [datos] = await datosDeDeudas(tx, [deudaId]);
    await this.publicar(tx, { tema: TEMAS.deudaCreada, ...datos });
  }

  async multasAplicadas(tx: Transaccion, deudaIds: string[]) {
    const deudas = await datosDeDeudas(tx, deudaIds);
    await this.publicar(
      tx,
      ...deudas.map((datos) => ({ tema: TEMAS.multaAplicada, ...datos })),
    );
  }

  async deudaPagada(tx: Transaccion, deudaId: string) {
    await this.publicar(tx, { tema: TEMAS.deudaPagada, deudaId });
  }

  /** Despierta al relay después del commit, para no esperar al sondeo. */
  despertar(): void {
    this.outbox.notify();
  }

  private async publicar(tx: Transaccion, ...eventos: Evento[]) {
    if (eventos.length === 0) return;
    await this.outbox.add(
      tx,
      eventos.map(({ tema, ...payload }) => ({
        topic: tema,
        payload,
        // Los eventos de una misma reserva o deuda se entregan en orden.
        key: claveDe(payload),
      })),
    );
  }
}

function claveDe(payload: Record<string, unknown>): string | null {
  const id = payload.reservaId ?? payload.deudaId ?? payload.reembolsoId;
  return typeof id === 'string' ? id : null;
}

/** Global: cualquier módulo publica sin importar otro módulo. */
@Global()
@Module({ providers: [Notificador], exports: [Notificador] })
export class AvisosModule {}
