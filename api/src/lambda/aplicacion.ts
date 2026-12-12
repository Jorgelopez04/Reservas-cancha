import { NestFactory } from '@nestjs/core';
import { AppModule } from '../app.module.js';
import { opcionesDeArranque } from '../arranque.js';
import { configurarApp } from '../configurar-app.js';
import { crearManejadorHttp, type ManejadorHttp } from './http.js';

/**
 * Arranque de la app en AWS Lambda. Este módulo importa AppModule, que valida
 * el entorno al importarse: src/lambda.ts lo carga con import() después de
 * traer los secretos de SSM.
 */
export async function arrancarHttp(): Promise<ManejadorHttp> {
  const app = await NestFactory.create(AppModule, opcionesDeArranque());
  configurarApp(app);
  await app.init();
  return crearManejadorHttp(app);
}

export function arrancarTareas() {
  return NestFactory.createApplicationContext(AppModule, opcionesDeArranque());
}

export { TAREAS } from './tareas.js';
