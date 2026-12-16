import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { getDrizzleToken } from '@nestjs/drizzle';
import { MailModule } from '@nestjs/mail';
import { OutboxModule, OutboxStorage } from '@nestjs/outbox';
import { fromDrizzle, PostgresOutboxStore } from '@nestjs/outbox/postgres';
import { ScheduleModule } from '@nestjs/schedule';
import { TerminusModule } from '@nestjs/terminus';
import { WebhooksModule } from '@nestjs/webhooks';
import { RelojModule } from '../comun/reloj.js';
import { opcionesDeCorreo, opcionesDeOutbox } from '../config/correo.js';
import type { BaseDeDatos } from '../database/base-de-datos.js';
import { DatabaseHealthIndicator } from '../database/salud.js';
import { DatabaseModule } from '../database/database.module.js';
import {
  NotificacionesModule,
  RECEPTOR_MONOLITO,
} from '../modulos/notificaciones/index.js';
import { ObserveModule } from '../observe.js';
import {
  type EntornoNotificaciones,
  esquemaEntornoNotificaciones,
} from './entorno.js';
import { SaludController } from './salud.controller.js';

/** El esquema del outbox del servicio: aparte del `nest_outbox` del monolito. */
export const ESQUEMA_OUTBOX_NOTIFICACIONES = 'notificaciones_outbox';

/**
 * El servicio de notificaciones: un proceso aparte del monolito. Recibe los
 * eventos por webhook firmado (`POST /eventos`), los guarda en su propio
 * outbox y envía los correos con Resend. Usa la misma base de Supabase,
 * pero solo sus tablas: `notificaciones_recordatorios` y el esquema
 * `notificaciones_outbox`.
 */
@Module({
  imports: [
    ObserveModule.forRoot({
      enabled:
        process.env.NODE_ENV === 'production' &&
        Boolean(process.env.OBSERVE_APP_KEY),
      appKey: process.env.OBSERVE_APP_KEY ?? '',
      appSecret: process.env.OBSERVE_APP_SECRET ?? '',
      serviceId: 'reservas-notificaciones',
      http: { ignore: ['/health', '/ready'] },
    }),
    ConfigModule.forRoot({
      isGlobal: true,
      validationSchema: esquemaEntornoNotificaciones,
    }),
    ...(process.env.TAREAS_PROGRAMADAS === 'off'
      ? []
      : [ScheduleModule.forRoot()]),
    DatabaseModule,
    RelojModule,
    TerminusModule.forRoot({ gracefulShutdownTimeoutMs: 2000 }),
    // Los mismos ajustes de correo y de outbox que tenía el monolito: solo
    // leen variables que el servicio también tiene.
    MailModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<EntornoNotificaciones, true>) =>
        opcionesDeCorreo(config),
    }),
    OutboxModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<EntornoNotificaciones, true>) =>
        opcionesDeOutbox(config),
    }),
    // Solo recibe: verifica la firma del monolito y descarta los repetidos.
    WebhooksModule.forRootAsync({
      outgoing: false,
      inject: [ConfigService],
      useFactory: (config: ConfigService<EntornoNotificaciones, true>) => ({
        receivers: {
          [RECEPTOR_MONOLITO]: {
            scheme: 'standard',
            secret: config.get('NOTIFICACIONES_SECRETO', { infer: true }),
          },
        },
      }),
    }),
    NotificacionesModule,
  ],
  controllers: [SaludController],
  providers: [
    DatabaseHealthIndicator,
    // Su propio esquema, creado por la migración del paso 23: el relay del
    // servicio y el del monolito nunca toman los mensajes del otro.
    {
      provide: PostgresOutboxStore,
      inject: [getDrizzleToken(), OutboxStorage],
      useFactory: (db: BaseDeDatos, almacen: OutboxStorage) =>
        new PostgresOutboxStore(
          {
            executor: fromDrizzle(db),
            schema: ESQUEMA_OUTBOX_NOTIFICACIONES,
            migrate: false,
          },
          almacen,
        ),
    },
  ],
})
export class NotificacionesAppModule {}
