import { type INestApplicationContext, Logger } from '@nestjs/common';
import type { APIGatewayProxyEventV2, Context } from 'aws-lambda';
import type { ManejadorHttp } from './http.js';
import { cargarSecretos } from './secretos.js';

/** Una tarea programada: recibe la app ya arrancada y devuelve un resumen. */
export type Tarea = (app: INestApplicationContext) => Promise<unknown>;

/** Lo que arranca un proceso en Lambda: la API HTTP y sus tareas. */
export interface AplicacionLambda<N extends string> {
  arrancarHttp(): Promise<ManejadorHttp>;
  arrancarTareas(): Promise<INestApplicationContext>;
  TAREAS: Record<N, Tarea>;
}

/** Vueltas máximas de un relay o worker por invocación. */
const VUELTAS = 20;

/** Repite `vuelta` hasta que no quede nada o se acaben las vueltas. */
export async function hastaVaciar(
  vuelta: () => Promise<number>,
): Promise<number> {
  let total = 0;
  for (let i = 0; i < VUELTAS; i++) {
    const hechos = await vuelta();
    if (hechos === 0) break;
    total += hechos;
  }
  return total;
}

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

/**
 * Los dos puntos de entrada de un proceso en AWS Lambda, que usan el mismo
 * paquete:
 *
 * - `http`: detrás de la URL de la función (Function URL), que entrega los
 *   mismos eventos que API Gateway HTTP API (formato 2.0).
 * - `tareas`: la invoca EventBridge Scheduler con `{ "tarea": "<nombre>" }`,
 *   según `programacion`. Con TAREAS_PROGRAMADAS=off la app no registra los
 *   temporizadores de @nestjs/schedule, que no sirven en un proceso que se
 *   congela entre invocaciones.
 *
 * Antes de `importar` la app se cargan los secretos de SSM Parameter Store
 * (SSM_RUTA_SECRETOS), porque la app valida el entorno al importarse. Todo
 * se arranca una vez por instancia y se reutiliza mientras esté caliente.
 */
export function puntosDeEntrada<N extends string>(
  programacion: Readonly<Record<N, string>>,
  importar: () => Promise<AplicacionLambda<N>>,
) {
  const esTarea = (nombre: unknown): nombre is N =>
    typeof nombre === 'string' && Object.hasOwn(programacion, nombre);

  const aplicacion = unaVez(async () => {
    const cargadas = await cargarSecretos(process.env.SSM_RUTA_SECRETOS);
    if (cargadas.length > 0) {
      Logger.log(`Secretos de SSM: ${cargadas.join(', ')}`, 'Lambda');
    }
    return importar();
  });
  const manejadorHttp = unaVez(async () => (await aplicacion()).arrancarHttp());
  const contextoTareas = unaVez(async () =>
    (await aplicacion()).arrancarTareas(),
  );

  return {
    http: async (evento: APIGatewayProxyEventV2, contexto: Context) =>
      (await manejadorHttp())(evento, contexto),

    tareas: async (evento: { tarea?: unknown }) => {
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
    },
  };
}
