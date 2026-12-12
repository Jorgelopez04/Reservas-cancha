import type { INestApplicationContext } from '@nestjs/common';
import { OutboxRelay } from '@nestjs/outbox';
import { AlmacenIdempotencia } from '../database/almacen-idempotencia.js';
import { TareasDeudas } from '../modulos/deudas/tareas-deudas.js';
import { SincronizacionFestivos } from '../modulos/festivos/sincronizacion-festivos.js';
import { Recordatorios } from '../modulos/notificaciones/recordatorios.js';
import { EjecutorReembolsos } from '../modulos/pagos/ejecutor-reembolsos.js';
import { AsistenciaAutomatica } from '../nucleo/asistencia/asistencia-automatica.js';
import { ExpiracionReservas } from '../nucleo/reservas/expiracion-reservas.js';

interface Tarea {
  /**
   * Cuándo la dispara EventBridge Scheduler: la misma frecuencia que su
   * `@Interval` o `@Cron` cuando corre en un servidor.
   */
  programacion: string;
  ejecutar(app: INestApplicationContext): Promise<unknown>;
}

/** Vueltas máximas del relay del outbox por invocación. */
const VUELTAS_DEL_OUTBOX = 20;

/**
 * Las tareas programadas de la API, para correrlas fuera de @nestjs/schedule
 * (AWS Lambda). Cada una ya tolera correr en varias instancias a la vez.
 */
export const TAREAS = {
  'expirar-reservas': {
    programacion: 'rate(5 minutes)',
    ejecutar: (app) => app.get(ExpiracionReservas).expirar(),
  },
  'marcar-asistencia': {
    programacion: 'rate(1 minute)',
    ejecutar: (app) => app.get(AsistenciaAutomatica).marcar(),
  },
  'ejecutar-reembolsos': {
    programacion: 'rate(1 minute)',
    ejecutar: (app) => app.get(EjecutorReembolsos).ejecutar(),
  },
  'encolar-recordatorios': {
    programacion: 'rate(1 minute)',
    ejecutar: (app) => app.get(Recordatorios).encolar(),
  },
  'aplicar-multas': {
    programacion: 'rate(5 minutes)',
    ejecutar: (app) => app.get(TareasDeudas).aplicarMultas(),
  },
  'limpiar-fotos': {
    programacion: 'rate(15 minutes)',
    ejecutar: (app) => app.get(TareasDeudas).limpiarFotos(),
  },
  'purgar-idempotencia': {
    programacion: 'rate(1 hour)',
    ejecutar: (app) => app.get(AlmacenIdempotencia).purgarCadaHora(),
  },
  'sincronizar-festivos': {
    // 1 de diciembre a las 3:00 (hora de Colombia), como su @Cron.
    programacion: 'cron(0 3 1 12 ? *)',
    ejecutar: (app) => app.get(SincronizacionFestivos).sincronizacionAnual(),
  },
  'enviar-correos': {
    // En un servidor, el relay del outbox revisa la cola continuamente.
    programacion: 'rate(1 minute)',
    ejecutar: async (app) => {
      const relay = app.get(OutboxRelay);
      let enviados = 0;
      for (let vuelta = 0; vuelta < VUELTAS_DEL_OUTBOX; vuelta++) {
        const { claimed } = await relay.runOnce();
        if (claimed === 0) break;
        enviados += claimed;
      }
      return enviados;
    },
  },
} satisfies Record<string, Tarea>;

export type NombreTarea = keyof typeof TAREAS;

export function esTarea(nombre: unknown): nombre is NombreTarea {
  return typeof nombre === 'string' && Object.hasOwn(TAREAS, nombre);
}
