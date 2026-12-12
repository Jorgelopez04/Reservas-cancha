import type { INestApplicationContext } from '@nestjs/common';
import { OutboxRelay } from '@nestjs/outbox';
import { AlmacenIdempotencia } from '../database/almacen-idempotencia.js';
import { TareasDeudas } from '../modulos/deudas/tareas-deudas.js';
import { SincronizacionFestivos } from '../modulos/festivos/sincronizacion-festivos.js';
import { Recordatorios } from '../modulos/notificaciones/recordatorios.js';
import { EjecutorReembolsos } from '../modulos/pagos/ejecutor-reembolsos.js';
import { AsistenciaAutomatica } from '../nucleo/asistencia/asistencia-automatica.js';
import { ExpiracionReservas } from '../nucleo/reservas/expiracion-reservas.js';
import type { NombreTarea } from './programacion.js';

type Tarea = (app: INestApplicationContext) => Promise<unknown>;

/** Vueltas máximas del relay del outbox por invocación. */
const VUELTAS_DEL_OUTBOX = 20;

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
  'encolar-recordatorios': (app) => app.get(Recordatorios).encolar(),
  'aplicar-multas': (app) => app.get(TareasDeudas).aplicarMultas(),
  'limpiar-fotos': (app) => app.get(TareasDeudas).limpiarFotos(),
  'purgar-idempotencia': (app) => app.get(AlmacenIdempotencia).purgarCadaHora(),
  'sincronizar-festivos': (app) =>
    app.get(SincronizacionFestivos).sincronizacionAnual(),
  'enviar-correos': async (app) => {
    const relay = app.get(OutboxRelay);
    let enviados = 0;
    for (let vuelta = 0; vuelta < VUELTAS_DEL_OUTBOX; vuelta++) {
      const { claimed } = await relay.runOnce();
      if (claimed === 0) break;
      enviados += claimed;
    }
    return enviados;
  },
};
