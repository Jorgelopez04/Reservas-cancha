import { NestFactory } from '@nestjs/core';
import { crearManejadorHttp, type ManejadorHttp } from '../lambda/http.js';
import { opcionesDeArranque } from '../arranque.js';
import { configurarServicio, opcionesDelServicio } from './configurar.js';
import { NotificacionesAppModule } from './notificaciones-app.module.js';

/**
 * Arranque del servicio en AWS Lambda. Importa NotificacionesAppModule, que
 * valida el entorno al importarse: lambda.ts lo carga con import() después
 * de traer los secretos de SSM.
 */
export async function arrancarHttp(): Promise<ManejadorHttp> {
  const app = await NestFactory.create(
    NotificacionesAppModule,
    opcionesDelServicio(),
  );
  configurarServicio(app);
  await app.init();
  return crearManejadorHttp(app);
}

export function arrancarTareas() {
  return NestFactory.createApplicationContext(
    NotificacionesAppModule,
    opcionesDeArranque(),
  );
}

export { TAREAS } from './tareas.js';
