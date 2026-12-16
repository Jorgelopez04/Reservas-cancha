import { Injectable } from '@nestjs/common';
import { Webhooks } from '@nestjs/webhooks';
import type { Transaccion } from '../../database/base-de-datos.js';
import {
  datosDeDeudas,
  datosDeReembolso,
  datosDeReserva,
} from '../../database/datos-de-avisos.js';
import type { Devolucion } from '../../nucleo/dominio/devoluciones.js';
import { type Evento, TEMAS } from './contrato.js';

/**
 * El destino de los eventos: el servicio de notificaciones. Es el `tenant`
 * de @nestjs/webhooks, así los eventos solo van a su endpoint.
 */
export const DESTINO_NOTIFICACIONES = 'notificaciones';

/**
 * Publica los eventos para notificaciones dentro de la transacción del
 * hecho: si la transacción se revierte, el evento no existe. Cada evento
 * lleva los datos que esa transacción dejó escritos (`contrato.ts`).
 *
 * Después del commit, @nestjs/webhooks lo firma y lo envía al servicio de
 * notificaciones, que corre en su propio proceso, con reintentos si no
 * responde. Es parte del monolito: el que produce el hecho es el que lo
 * cuenta.
 */
@Injectable()
export class Notificador {
  constructor(private readonly webhooks: Webhooks<Transaccion>) {}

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
    this.webhooks.notify();
  }

  private async publicar(tx: Transaccion, ...eventos: Evento[]) {
    if (eventos.length === 0) return;
    await this.webhooks.dispatch(
      tx,
      eventos.map(({ tema, ...data }) => ({
        type: tema,
        tenant: DESTINO_NOTIFICACIONES,
        data,
      })),
    );
  }
}
