import { Controller, HttpCode, Logger, Post } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { Outbox } from '@nestjs/outbox';
import { IncomingWebhook, VerifyWebhook } from '@nestjs/webhooks';
import {
  claveDe,
  type CuerpoDelEvento,
  esTipoDeEvento,
} from '../../comun/avisos/contrato.js';
import type { BaseDeDatos, Transaccion } from '../../database/base-de-datos.js';

/** El nombre del emisor en la configuración de @nestjs/webhooks. */
export const RECEPTOR_MONOLITO = 'monolito';

/**
 * La entrada del servicio: los eventos del monolito, como webhooks firmados
 * (Standard Webhooks). `@VerifyWebhook` revisa la firma sobre el cuerpo
 * original y que no sea viejo (5 minutos); si no, responde 401.
 *
 * El evento no se procesa aquí: se guarda en el outbox propio del servicio,
 * con su reserva o deuda como clave, y los handlers lo procesan después,
 * en orden y con reintentos. Guardar y marcar el id como recibido van en
 * la misma transacción: un evento repetido no se guarda dos veces.
 */
@Controller('eventos')
export class EventosController {
  private readonly logger = new Logger(EventosController.name);

  constructor(
    @InjectDrizzle() private readonly db: BaseDeDatos,
    private readonly outbox: Outbox<Transaccion>,
  ) {}

  @Post()
  @HttpCode(204)
  @VerifyWebhook(RECEPTOR_MONOLITO)
  async recibir(@IncomingWebhook() evento: IncomingWebhook<CuerpoDelEvento>) {
    const { type, data } = evento.payload;
    if (!esTipoDeEvento(type) || typeof data !== 'object' || data === null) {
      // 2xx: reenviarlo no lo arreglaría.
      this.logger.warn(`Evento ${evento.id} ignorado: tipo ${String(type)}`);
      return;
    }
    const resultado = await this.db.transaction(
      async (tx) =>
        await evento.processInTransaction(tx, () =>
          this.outbox.add(tx, [
            { topic: type, payload: data, key: claveDe(data) },
          ]),
        ),
    );
    if (!resultado.duplicate) this.outbox.notify();
  }
}
