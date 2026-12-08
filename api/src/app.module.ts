import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ConfigModule } from '@nestjs/config';
import { ResilienceModule } from '@nestjs/resilience';
import { ScheduleModule } from '@nestjs/schedule';
import { esquemaEntorno } from './config/entorno.js';
import { DatabaseModule } from './database/database.module.js';
import { HealthModule } from './health/health.module.js';
import { AutenticacionGuard } from './modulos/auth/autenticacion.guard.js';
import { AuthModule } from './modulos/auth/auth.module.js';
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
    // Tareas programadas (sincronización anual de festivos).
    ScheduleModule.forRoot(),
    // Reintentos y tiempos límite para servicios externos.
    ResilienceModule.forRoot({
      presets: {
        nager: {
          timeout: '5s',
          retry: { attempts: 3, backoff: { delay: '500ms', maxDelay: '4s' } },
        },
      },
    }),

    // Núcleo genérico
    RecursosModule,
    ReservasModule,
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
    NotificacionesModule,
    FestivosModule,
  ],
  providers: [
    // Guards globales, en este orden: primero quién eres, luego qué puedes
    // hacer. `useExisting` permite reemplazarlos en las pruebas.
    { provide: APP_GUARD, useExisting: AutenticacionGuard },
    { provide: APP_GUARD, useExisting: PermisosGuard },
  ],
})
export class AppModule {}
