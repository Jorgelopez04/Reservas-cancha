import { configure } from '@codegenie/serverless-express';
import type { INestApplication } from '@nestjs/common';
import type {
  APIGatewayProxyEventV2,
  APIGatewayProxyResultV2,
  Context,
} from 'aws-lambda';
import type { Express } from 'express';

export type ManejadorHttp = (
  evento: APIGatewayProxyEventV2,
  contexto: Context,
) => Promise<APIGatewayProxyResultV2>;

/**
 * Traduce los eventos de API Gateway (HTTP API, formato 2.0) a peticiones
 * para el Express de una app de Nest ya inicializada (`app.init()`), y sus
 * respuestas de vuelta.
 */
export function crearManejadorHttp(app: INestApplication): ManejadorHttp {
  const express = app.getHttpAdapter().getInstance() as Express;
  const manejador = configure({ app: express });
  return (evento, contexto) =>
    manejador(
      evento,
      contexto,
      () => undefined,
    ) as Promise<APIGatewayProxyResultV2>;
}
