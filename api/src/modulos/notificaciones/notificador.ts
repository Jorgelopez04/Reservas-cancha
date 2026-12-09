import { Injectable } from '@nestjs/common';
import { Outbox } from '@nestjs/outbox';
import type { Transaccion } from '../../database/base-de-datos.js';
import type { Evento } from './eventos.js';

/**
 * Encola los correos en el outbox. Se llama dentro de la transacción del
 * hecho: si la transacción se revierte, el correo no existe.
 */
@Injectable()
export class Notificador {
  constructor(private readonly outbox: Outbox<Transaccion>) {}

  async avisar(tx: Transaccion, ...eventos: Evento[]): Promise<void> {
    if (eventos.length === 0) return;
    await this.outbox.add(
      tx,
      eventos.map(({ tema, ...payload }) => ({
        topic: tema,
        payload,
        // Los correos de una misma reserva o deuda salen en orden.
        key: claveDe(payload),
      })),
    );
  }

  /** Despierta al relay después del commit, para no esperar al sondeo. */
  despertar(): void {
    this.outbox.notify();
  }
}

function claveDe(payload: Record<string, unknown>): string | null {
  const id = payload.reservaId ?? payload.deudaId ?? payload.reembolsoId;
  return typeof id === 'string' ? id : null;
}
