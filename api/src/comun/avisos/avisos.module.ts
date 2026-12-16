import { Global, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { getDrizzleToken } from '@nestjs/drizzle';
import { WebhooksModule, WebhooksStorage } from '@nestjs/webhooks';
import { fromDrizzle, PostgresWebhookStore } from '@nestjs/webhooks/postgres';
import { opcionesDeWebhooks } from '../../config/avisos.js';
import type { Entorno } from '../../config/entorno.js';
import type { BaseDeDatos } from '../../database/base-de-datos.js';
import { DestinoDeNotificaciones } from './destino-notificaciones.js';
import { Notificador } from './notificador.js';

/**
 * Los eventos del núcleo para el servicio de notificaciones. Global:
 * cualquier módulo publica con `Notificador` sin importar otro módulo.
 */
@Global()
@Module({
  imports: [
    WebhooksModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<Entorno, true>) =>
        opcionesDeWebhooks(config),
    }),
  ],
  providers: [
    // Destinos, mensajes y entregas en el esquema nest_webhooks, creado
    // por la migración del paso 23: la API no migra sola, solo verifica.
    {
      provide: PostgresWebhookStore,
      inject: [getDrizzleToken(), WebhooksStorage],
      useFactory: (db: BaseDeDatos, almacen: WebhooksStorage) =>
        new PostgresWebhookStore(
          { executor: fromDrizzle(db), migrate: false },
          almacen,
        ),
    },
    Notificador,
    DestinoDeNotificaciones,
  ],
  exports: [Notificador],
})
export class AvisosModule {}
