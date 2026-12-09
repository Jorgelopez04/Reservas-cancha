/** Códigos de error de PostgreSQL que la API traduce a respuestas HTTP. */
export const ERRORES_PG = {
  exclusion: '23P01',
  check: '23514',
  unico: '23505',
  llaveForanea: '23503',
  interbloqueo: '40P01',
} as const;

/**
 * Devuelve el código SQLSTATE de un error de base de datos. Drizzle envuelve
 * el error del driver, así que también se busca en `cause`.
 */
export function codigoErrorPg(error: unknown): string | undefined {
  let actual: unknown = error;
  for (let nivel = 0; nivel < 3 && actual; nivel++) {
    if (
      typeof actual === 'object' &&
      'code' in actual &&
      typeof actual.code === 'string'
    ) {
      return actual.code;
    }
    actual = (actual as { cause?: unknown }).cause;
  }
  return undefined;
}
