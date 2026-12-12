import { GetParametersByPathCommand, SSMClient } from '@aws-sdk/client-ssm';

/** Lo único que se usa del cliente de SSM, para poder reemplazarlo en pruebas. */
export type ClienteSsm = Pick<SSMClient, 'send'>;

/** Nombres válidos de variable de entorno (DATABASE_URL, RESEND_API_KEY…). */
const NOMBRE_VARIABLE = /^[A-Z][A-Z0-9_]*$/;

/**
 * Copia a `entorno` los parámetros de SSM Parameter Store que están
 * directamente bajo `ruta` (por ejemplo `/reservas/prod/DATABASE_URL`),
 * descifrando los SecureString. Las variables que ya existen en el entorno
 * (las que pone Terraform) no se pisan. Sin `ruta`, no hace nada: así corre
 * la API fuera de AWS.
 *
 * @returns los nombres de las variables que cargó.
 */
export async function cargarSecretos(
  ruta: string | undefined,
  cliente: ClienteSsm = new SSMClient({}),
  entorno: NodeJS.ProcessEnv = process.env,
): Promise<string[]> {
  if (!ruta) return [];
  const prefijo = ruta.endsWith('/') ? ruta : `${ruta}/`;
  const cargadas: string[] = [];
  let siguiente: string | undefined;
  do {
    const respuesta = await cliente.send(
      new GetParametersByPathCommand({
        Path: prefijo,
        WithDecryption: true,
        NextToken: siguiente,
      }),
    );
    for (const { Name, Value } of respuesta.Parameters ?? []) {
      const nombre = Name?.slice(prefijo.length) ?? '';
      if (!NOMBRE_VARIABLE.test(nombre) || Value === undefined) continue;
      if (entorno[nombre] !== undefined) continue;
      entorno[nombre] = Value;
      cargadas.push(nombre);
    }
    siguiente = respuesta.NextToken;
  } while (siguiente);
  return cargadas;
}
