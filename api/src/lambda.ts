import { Logger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import type { APIGatewayProxyEventV2, Context } from 'aws-lambda';
import { AppModule } from './app.module.js';
import { opcionesDeArranque } from './arranque.js';
import { configurarApp } from './configurar-app.js';
import { crearManejadorHttp, type ManejadorHttp } from './lambda/http.js';
import { esTarea, TAREAS } from './lambda/tareas.js';

/**
 * Puntos de entrada en AWS Lambda. Las dos funciones usan el mismo paquete:
 *
 * - `http`: detrás de API Gateway (HTTP API). Atiende la API completa.
 * - `tareas`: la invoca EventBridge Scheduler con `{ "tarea": "<nombre>" }`
 *   (ver `TAREAS`). Con TAREAS_PROGRAMADAS=off la app no registra los
 *   temporizadores de @nestjs/schedule, que no sirven en un proceso que se
 *   congela entre invocaciones.
 *
 * La app se arranca una vez por instancia y se reutiliza mientras esté
 * caliente.
 */
/**
 * Guarda lo que arranca una vez por instancia. Si el arranque falla (la
 * base no responde), no queda en caché: la siguiente invocación reintenta.
 */
function unaVez<T>(arrancar: () => Promise<T>): () => Promise<T> {
  let enCurso: Promise<T> | undefined;
  return () =>
    (enCurso ??= arrancar().catch((error: unknown) => {
      enCurso = undefined;
      throw error;
    }));
}

const manejadorHttp = unaVez(async (): Promise<ManejadorHttp> => {
  const app = await NestFactory.create(AppModule, opcionesDeArranque());
  configurarApp(app);
  await app.init();
  return crearManejadorHttp(app);
});

export async function http(evento: APIGatewayProxyEventV2, contexto: Context) {
  return (await manejadorHttp())(evento, contexto);
}

const contextoTareas = unaVez(() =>
  NestFactory.createApplicationContext(AppModule, opcionesDeArranque()),
);

export async function tareas(evento: { tarea?: unknown }) {
  if (!esTarea(evento.tarea)) {
    throw new Error(`Tarea desconocida: ${String(evento.tarea)}`);
  }
  const app = await contextoTareas();
  const inicio = Date.now();
  const resultado = await TAREAS[evento.tarea].ejecutar(app);
  const ms = Date.now() - inicio;
  Logger.log({ tarea: evento.tarea, resultado, ms }, 'Tareas');
  return { tarea: evento.tarea, resultado, ms };
}
