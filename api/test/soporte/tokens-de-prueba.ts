import {
  createLocalJWKSet,
  exportJWK,
  generateKeyPair,
  type JWK,
  SignJWT,
} from 'jose';
import { VerificadorJwtSupabase } from '../../src/modulos/auth/verificador-tokens.js';

export const EMISOR_DE_PRUEBA = 'https://proyecto.supabase.co/auth/v1';
const ID_CLAVE = 'clave-de-prueba';

export interface OpcionesToken {
  audiencia?: string;
  emisor?: string;
  /** Segundos desde la época Unix, o una duración como '1h'. */
  expiraEn?: number | string;
  /** Firma con otra clave privada (para simular un token falsificado). */
  clavePrivada?: CryptoKey;
}

/**
 * Imita a Supabase Auth en las pruebas: un par de claves ES256 propio, un
 * verificador que confía solo en esa clave pública, y una función para
 * firmar tokens con la forma de los de Supabase.
 */
export async function crearEmisorDeTokens() {
  const { publicKey, privateKey } = await generateKeyPair('ES256');
  const jwk: JWK = {
    ...(await exportJWK(publicKey)),
    kid: ID_CLAVE,
    alg: 'ES256',
  };
  const verificador = new VerificadorJwtSupabase(
    createLocalJWKSet({ keys: [jwk] }),
    EMISOR_DE_PRUEBA,
  );

  function firmar(idUsuario: string, opciones: OpcionesToken = {}) {
    return new SignJWT({ role: 'authenticated' })
      .setProtectedHeader({ alg: 'ES256', kid: ID_CLAVE })
      .setSubject(idUsuario)
      .setIssuer(opciones.emisor ?? EMISOR_DE_PRUEBA)
      .setAudience(opciones.audiencia ?? 'authenticated')
      .setIssuedAt(Math.floor(Date.now() / 1000) - 3600)
      .setExpirationTime(opciones.expiraEn ?? '1h')
      .sign(opciones.clavePrivada ?? privateKey);
  }

  return { verificador, firmar };
}
