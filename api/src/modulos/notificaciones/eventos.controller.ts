import {
  Controller,
  HttpCode,
  Logger,
  Post,
  UnprocessableEntityException,
} from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { Outbox } from '@nestjs/outbox';
import { IncomingWebhook, VerifyWebhook } from '@nestjs/webhooks';
import {
  claveDe,
  type CuerpoDelEvento,
  leerEvento,
} from '../../comun/avisos/contrato.js';
import type { BaseDeDatos, Transaccion } from '../../database/base-de-datos.js';

/** El nombre del emisor en la configuración de @nestjs/webhooks. */
export const RECEPTOR_MONOLITO = 'monolito';

/**
 * La entrada del servicio: los eventos del monolito, como webhooks firmados
 * (Standard Webhooks). `@VerifyWebhook` revisa la firma sobre el cuerpo
 * original y que no sea viejo (5 minutos); si no, responde 401.
 *
 * Después, los datos se validan con el esquema de su tipo en el contrato
 * (`comun/avisos/contrato.ts`). Un evento que no cumple, o de un tipo que el
 * servicio no conoce, recibe 422 y no se marca como recibido: el monolito lo
 * reintenta. Así un despliegue en desorden (el monolito con un evento nuevo
 * antes que el servicio) se arregla solo al actualizar el servicio, y si
 * nunca se arregla, la entrega queda como fallida en el monolito en vez de
 * perderse.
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
    const leido = leerEvento(evento.payload.type, evento.payload.data);
    if (!leido.valido) {
      // Solo las rutas de los campos: los valores pueden ser datos personales.
      this.logger.warn(`Evento ${evento.id} rechazado`, {
        problemas: leido.problemas,
      });
      throw new UnprocessableEntityException({
        message: 'El evento no cumple el contrato',
        problemas: leido.problemas,
      });
    }
    const { tema, datos } = leido;
    const resultado = await this.db.transaction(
      async (tx) =>
        await evento.processInTransaction(tx, () =>
          this.outbox.add(tx, [
            { topic: tema, payload: datos, key: claveDe(datos) },
          ]),
        ),
    );
    if (!resultado.duplicate) this.outbox.notify();
  }
}
