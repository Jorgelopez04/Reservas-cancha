import { Logger } from '@nestjs/common';
import type { APIGatewayProxyEventV2, Context } from 'aws-lambda';
import { esTarea } from './lambda/programacion.js';
import { cargarSecretos } from './lambda/secretos.js';

/**
 * Puntos de entrada en AWS Lambda. Las dos funciones usan el mismo paquete:
 *
 * - `http`: detrás de la URL de la función (Function URL), que entrega los
 *   mismos eventos que API Gateway HTTP API (formato 2.0). Atiende la API
 *   completa.
 * - `tareas`: la invoca EventBridge Scheduler con `{ "tarea": "<nombre>" }`
 *   (ver lambda/programacion.ts). Con TAREAS_PROGRAMADAS=off la app no
 *   registra los temporizadores de @nestjs/schedule, que no sirven en un
 *   proceso que se congela entre invocaciones.
 *
 * Antes de importar la app se cargan los secretos de SSM Parameter Store
 * (SSM_RUTA_SECRETOS), porque la app valida el entorno al importarse. Todo se
 * arranca una vez por instancia y se reutiliza mientras esté caliente.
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

const aplicacion = unaVez(async () => {
  const cargadas = await cargarSecretos(process.env.SSM_RUTA_SECRETOS);
  if (cargadas.length > 0) {
    Logger.log(`Secretos de SSM: ${cargadas.join(', ')}`, 'Lambda');
  }
  return import('./lambda/aplicacion.js');
});

const manejadorHttp = unaVez(async () => (await aplicacion()).arrancarHttp());

export async function http(evento: APIGatewayProxyEventV2, contexto: Context) {
  return (await manejadorHttp())(evento, contexto);
}

const contextoTareas = unaVez(async () =>
  (await aplicacion()).arrancarTareas(),
);

export async function tareas(evento: { tarea?: unknown }) {
  if (!esTarea(evento.tarea)) {
    throw new Error(`Tarea desconocida: ${String(evento.tarea)}`);
  }
  const { TAREAS } = await aplicacion();
  const app = await contextoTareas();
  const inicio = Date.now();
  const resultado = await TAREAS[evento.tarea](app);
  const ms = Date.now() - inicio;
  Logger.log({ tarea: evento.tarea, resultado, ms }, 'Tareas');
  return { tarea: evento.tarea, resultado, ms };
}
