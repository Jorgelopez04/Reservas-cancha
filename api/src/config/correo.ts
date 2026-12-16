import type { ConfigService } from '@nestjs/config';
import {
  LogMailTransport,
  type MailModuleOptions,
  ResendTransport,
} from '@nestjs/mail';
import type { OutboxModuleOptions } from '@nestjs/outbox';
import type { Entorno } from './entorno.js';

/**
 * Lo que leen el correo y el outbox. Lo tienen el monolito y el servicio de
 * notificaciones.
 */
export type EntornoDeCorreo = Pick<
  Entorno,
  | 'NODE_ENV'
  | 'RESEND_API_KEY'
  | 'CORREO_REMITENTE'
  | 'CORREOS_REDIRIGIR_A'
  | 'OUTBOX_RELAY'
>;

/**
 * Con la API key, los correos salen por Resend; sin ella (desarrollo), solo
 * se escriben en el log. Los reintentos los hace el outbox, no el mailer:
 * así no se apilan dos esperas.
 */
export function opcionesDeCorreo(
  config: ConfigService<EntornoDeCorreo, true>,
): MailModuleOptions {
  const apiKey = config.get('RESEND_API_KEY', { infer: true });
  return {
    transport: apiKey
      ? new ResendTransport({ apiKey, timeout: 10_000 })
      : new LogMailTransport(),
    from: config.get('CORREO_REMITENTE', { infer: true }),
    retry: false,
  };
}

/**
 * El relay revisa el outbox cada 5 segundos (y al instante cuando una
 * transacción lo despierta). Un correo que falla se reintenta con espera
 * creciente hasta ~1 hora; después queda en `nest_outbox.dead_letters`.
 */
export function opcionesDeOutbox(
  config: ConfigService<EntornoDeCorreo, true>,
): OutboxModuleOptions {
  return {
    relay: {
      enabled: config.get('OUTBOX_RELAY', { infer: true }) === 'on',
      pollInterval: '5s',
      lease: '60s',
      publishTimeout: '20s',
      batchSize: 50,
      concurrency: 5,
    },
    retry: { attempts: 12, backoff: { delay: '10s', maxDelay: '15m' } },
  };
}

/** A quién se envía de verdad: en desarrollo, a la cuenta de Resend. */
export function destinoDeCorreo(
  config: ConfigService<EntornoDeCorreo, true>,
  email: string,
): { direccion: string; redirigidoDe?: string } {
  const redirigir = config.get('CORREOS_REDIRIGIR_A', { infer: true });
  if (config.get('NODE_ENV', { infer: true }) === 'development' && redirigir) {
    return { direccion: redirigir, redirigidoDe: email };
  }
  return { direccion: email };
}
