import type { ConfigService } from '@nestjs/config';
import type { WebhooksModuleOptions } from '@nestjs/webhooks';
import { TIPOS_DE_EVENTO } from '../comun/avisos/contrato.js';
import type { Entorno } from './entorno.js';

/**
 * Envío de los eventos al servicio de notificaciones (@nestjs/webhooks).
 *
 * - Reintentos: 10 intentos con espera creciente, unos dos días. Si el
 *   servicio está caído, los eventos esperan en la base.
 * - Fuera de AWS (OUTBOX_RELAY=on) un worker entrega en este proceso; en
 *   Lambda lo hace la tarea `enviar-avisos`.
 * - En producción, solo destinos https públicos. Fuera de producción
 *   también http y la red local (el servicio en http://127.0.0.1), salvo
 *   WEBHOOKS_PERMITIR_LOCAL=false.
 */
export function opcionesDeWebhooks(
  config: ConfigService<Entorno, true>,
): WebhooksModuleOptions {
  const local =
    config.get('WEBHOOKS_PERMITIR_LOCAL', { infer: true }) ??
    config.get('NODE_ENV', { infer: true }) !== 'production';
  return {
    eventTypes: TIPOS_DE_EVENTO,
    delivery: {
      timeout: '15s',
      allowHttp: local,
      allowPrivateNetworks: local,
    },
    worker: { enabled: config.get('OUTBOX_RELAY', { infer: true }) === 'on' },
  };
}
