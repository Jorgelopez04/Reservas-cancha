import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { getDrizzleToken } from '@nestjs/drizzle';
import { IdempotencyModule } from '@nestjs/idempotency';
import { MailModule } from '@nestjs/mail';
import { OutboxModule, OutboxStorage } from '@nestjs/outbox';
import { fromDrizzle, PostgresOutboxStore } from '@nestjs/outbox/postgres';
import { ResilienceModule } from '@nestjs/resilience';
import { ScheduleModule } from '@nestjs/schedule';
import { StorageModule } from '@nestjs/storage';
import { ThrottlerModule } from '@nestjs/throttler';
import { LimitePeticionesGuard } from './comun/limite-peticiones.js';
import { opcionesDeAlmacenamiento } from './config/almacenamiento.js';
import { opcionesDeCorreo, opcionesDeOutbox } from './config/correo.js';
import { type Entorno, esquemaEntorno } from './config/entorno.js';
import { AlmacenIdempotencia } from './database/almacen-idempotencia.js';
import type { BaseDeDatos } from './database/base-de-datos.js';
import { DatabaseModule } from './database/database.module.js';
import { HealthModule } from './health/health.module.js';
import { AutenticacionGuard } from './modulos/auth/autenticacion.guard.js';
import { AuthModule } from './modulos/auth/auth.module.js';
import type { PeticionConUsuario } from './modulos/auth/usuario-autenticado.js';
import { AsistenteModule } from './modulos/asistente/asistente.module.js';
import { DeudasModule } from './modulos/deudas/deudas.module.js';
import { FestivosModule } from './modulos/festivos/festivos.module.js';
import { NotificacionesModule } from './modulos/notificaciones/notificaciones.module.js';
import { PagosModule } from './modulos/pagos/pagos.module.js';
import { PermisosGuard } from './modulos/permisos/permisos.guard.js';
import { PermisosModule } from './modulos/permisos/permisos.module.js';
import { UsuariosModule } from './modulos/usuarios/usuarios.module.js';
import { CanchasModule } from './negocios/canchas/canchas.module.js';
import { DisponibilidadModule } from './nucleo/disponibilidad/disponibilidad.module.js';
import { RecursosModule } from './nucleo/recursos/recursos.module.js';
import { ReservasModule } from './nucleo/reservas/reservas.module.js';
import { TarifasModule } from './nucleo/tarifas/tarifas.module.js';
import { ObserveModule } from './observe.js';
import { AsistenciaModule } from './nucleo/asistencia/asistencia.module.js';

@Module({
  imports: [
    // Observe va primero. Solo se activa en producción y con claves.
    ObserveModule.forRoot({
      enabled:
        process.env.NODE_ENV === 'production' &&
        Boolean(process.env.OBSERVE_APP_KEY),
      appKey: process.env.OBSERVE_APP_KEY ?? '',
      appSecret: process.env.OBSERVE_APP_SECRET ?? '',
      serviceId: 'reservas-api',
      http: { ignore: ['/health', '/ready'] },
    }),
    ConfigModule.forRoot({
      isGlobal: true,
      validationSchema: esquemaEntorno,
    }),
    DatabaseModule,
    HealthModule,
    // Límite de peticiones; el guard está en los providers (ver abajo).
    ThrottlerModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<Entorno, true>) => ({
        throttlers: [
          {
            ttl: 60_000,
            limit: config.get('LIMITE_PETICIONES_POR_MINUTO', { infer: true }),
          },
        ],
      }),
    }),
    // Tareas programadas (vencimientos, reembolsos, recordatorios, festivos…).
    // En Lambda van apagadas: las dispara EventBridge (src/lambda.ts). Se lee
    // de process.env porque la lista de módulos se arma antes que la config.
    ...(process.env.TAREAS_PROGRAMADAS === 'off'
      ? []
      : [ScheduleModule.forRoot()]),
    // Reintentos y tiempos límite para servicios externos.
    ResilienceModule.forRoot({
      presets: {
        nager: {
          timeout: '5s',
          retry: { attempts: 3, backoff: { delay: '500ms', maxDelay: '4s' } },
        },
        // Consultas a la pasarela de pagos: el cliente está esperando.
        pasarela: {
          timeout: '5s',
          retry: { attempts: 2, backoff: { delay: '300ms', maxDelay: '1s' } },
        },
      },
    }),
    // Fotos de daños: Supabase Storage (S3) o, sin llaves, una carpeta local.
    StorageModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<Entorno, true>) =>
        opcionesDeAlmacenamiento(config),
    }),
    // Claves de idempotencia (pagos). Se guardan en PostgreSQL con
    // AlmacenIdempotencia. `scope` separa las claves de cada usuario: la
    // misma clave de dos personas nunca devuelve la respuesta de la otra.
    IdempotencyModule.forRoot({
      scope: (peticion: PeticionConUsuario) => peticion.usuario?.id,
      ttl: '24h',
      lockTtl: '30s',
      retryAfter: '2s',
    }),
    // Correos: Resend con la API key; sin ella, en desarrollo, el log.
    MailModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<Entorno, true>) =>
        opcionesDeCorreo(config),
    }),
    // Outbox transaccional: los correos se guardan en la misma transacción
    // que el hecho (PostgresOutboxStore) y el relay los entrega después.
    OutboxModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<Entorno, true>) =>
        opcionesDeOutbox(config),
    }),

    // Núcleo genérico
    RecursosModule,
    ReservasModule,
    AsistenciaModule,
    DisponibilidadModule,
    TarifasModule,

    // Reglas por tipo de negocio
    CanchasModule,

    // Módulos de soporte
    AuthModule,
    PermisosModule,
    UsuariosModule,
    PagosModule,
    DeudasModule,
    AsistenteModule,
    NotificacionesModule,
    FestivosModule,
  ],
  providers: [
    // Se registra solo en IdempotencyStorage al crearse.
    AlmacenIdempotencia,
    // Tablas en nest_outbox, creadas por la migración del paso 10: la API
    // no migra sola (`migrate: false`), solo verifica la versión.
    {
      provide: PostgresOutboxStore,
      inject: [getDrizzleToken(), OutboxStorage],
      useFactory: (db: BaseDeDatos, almacen: OutboxStorage) =>
        new PostgresOutboxStore(
          { executor: fromDrizzle(db), migrate: false },
          almacen,
        ),
    },
    // Guards globales, en este orden: primero quién eres, luego qué puedes
    // hacer. `useExisting` permite reemplazarlos en las pruebas.
    { provide: APP_GUARD, useExisting: AutenticacionGuard },
    { provide: APP_GUARD, useExisting: PermisosGuard },
    // Y al final, cuántas veces: cuenta por usuario, que ya está identificado.
    { provide: APP_GUARD, useClass: LimitePeticionesGuard },
  ],
})
export class AppModule {}
