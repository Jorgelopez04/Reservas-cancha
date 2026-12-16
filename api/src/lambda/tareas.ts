import { OutboxRelay } from '@nestjs/outbox';
import { WebhookWorker } from '@nestjs/webhooks';
import { AlmacenIdempotencia } from '../database/almacen-idempotencia.js';
import { TareasDeudas } from '../modulos/deudas/index.js';
import { SincronizacionFestivos } from '../modulos/festivos/index.js';
import { EjecutorReembolsos } from '../modulos/pagos/index.js';
import { AsistenciaAutomatica } from '../nucleo/asistencia/index.js';
import { ExpiracionReservas } from '../nucleo/reservas/index.js';
import { hastaVaciar, type Tarea } from './entradas.js';
import type { NombreTarea } from './programacion.js';

/**
 * Las tareas programadas de la API, para correrlas fuera de @nestjs/schedule
 * (AWS Lambda). Cada una ya tolera correr en varias instancias a la vez. Su
 * frecuencia está en programacion.ts; el tipo obliga a que las dos listas
 * tengan las mismas tareas.
 */
export const TAREAS: Record<NombreTarea, Tarea> = {
  'expirar-reservas': (app) => app.get(ExpiracionReservas).expirar(),
  'marcar-asistencia': (app) => app.get(AsistenciaAutomatica).marcar(),
  'ejecutar-reembolsos': (app) => app.get(EjecutorReembolsos).ejecutar(),
  'aplicar-multas': (app) => app.get(TareasDeudas).aplicarMultas(),
  'limpiar-fotos': (app) => app.get(TareasDeudas).limpiarFotos(),
  'purgar-idempotencia': (app) => app.get(AlmacenIdempotencia).purgarCadaHora(),
  'sincronizar-festivos': (app) =>
    app.get(SincronizacionFestivos).sincronizacionAnual(),
  // El relay pasa los eventos del outbox a @nestjs/webhooks, y el worker
  // los envía firmados al servicio de notificaciones.
  'enviar-avisos': async (app) => {
    const relay = app.get(OutboxRelay);
    const worker = app.get(WebhookWorker);
    const eventos = await hastaVaciar(
      async () => (await relay.runOnce()).claimed,
    );
    const entregas = await hastaVaciar(
      async () => (await worker.runOnce()).claimed,
    );
    return { eventos, entregas };
  },
};
