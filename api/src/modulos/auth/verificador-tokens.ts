import { createRemoteJWKSet, jwtVerify, type JWTVerifyGetKey } from 'jose';

/** Verifica un token de acceso y devuelve el id del usuario. */
export interface VerificadorTokens {
  verificar(token: string): Promise<string>;
}

export const VERIFICADOR_TOKENS = Symbol('VERIFICADOR_TOKENS');

const FORMATO_UUID =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * Verifica los JWT que emite Supabase Auth con sus claves públicas (JWKS),
 * sin llamar a Supabase en cada petición: `jose` descarga las claves la
 * primera vez, las guarda en caché y las vuelve a pedir si aparece una
 * clave nueva (rotación).
 */
export class VerificadorJwtSupabase implements VerificadorTokens {
  constructor(
    private readonly claves: JWTVerifyGetKey,
    private readonly emisor: string,
  ) {}

  async verificar(token: string): Promise<string> {
    const { payload } = await jwtVerify(token, this.claves, {
      issuer: this.emisor,
      audience: 'authenticated',
      algorithms: ['ES256', 'RS256'],
      clockTolerance: 5,
    });

    if (typeof payload.sub !== 'string' || !FORMATO_UUID.test(payload.sub)) {
      throw new Error('El token no trae un usuario válido');
    }
    return payload.sub;
  }
}

export function crearVerificadorSupabase(
  urlSupabase: string,
): VerificadorJwtSupabase {
  const emisor = new URL('/auth/v1', urlSupabase).toString();
  const claves = createRemoteJWKSet(
    new URL('/auth/v1/.well-known/jwks.json', urlSupabase),
  );
  return new VerificadorJwtSupabase(claves, emisor);
}
