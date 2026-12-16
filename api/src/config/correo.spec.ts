import type { ConfigService } from '@nestjs/config';
import { LogMailTransport, ResendTransport } from '@nestjs/mail';
import {
  destinoDeCorreo,
  type EntornoDeCorreo,
  opcionesDeCorreo,
  opcionesDeOutbox,
} from './correo.js';
import { esquemaEntorno } from './entorno.js';

function config(variables: Record<string, string> = {}) {
  const entorno = esquemaEntorno.parse({
    DATABASE_URL: 'postgresql://usuario:clave@localhost:5432/postgres',
    SUPABASE_URL: 'https://proyecto.supabase.co',
    NOTIFICACIONES_SECRETO: `whsec_${Buffer.alloc(32, 1).toString('base64')}`,
    ...variables,
  });
  return {
    get: (clave: keyof EntornoDeCorreo) => entorno[clave],
  } as unknown as ConfigService<EntornoDeCorreo, true>;
}

describe('configuración de correo', () => {
  it('con la API key usa Resend; sin ella, el log', () => {
    expect(
      opcionesDeCorreo(config({ RESEND_API_KEY: 're_123' })).transport,
    ).toBeInstanceOf(ResendTransport);
    expect(opcionesDeCorreo(config()).transport).toBeInstanceOf(
      LogMailTransport,
    );
  });

  it('el mailer no reintenta: los reintentos son del outbox', () => {
    expect(opcionesDeCorreo(config()).retry).toBe(false);
    expect(opcionesDeOutbox(config()).relay?.enabled).toBe(true);
    expect(
      opcionesDeOutbox(config({ OUTBOX_RELAY: 'off' })).relay?.enabled,
    ).toBe(false);
  });

  it('solo en desarrollo redirige a la cuenta de Resend', () => {
    const redirigir = { CORREOS_REDIRIGIR_A: 'yo@correo.co' };
    expect(destinoDeCorreo(config(redirigir), 'cliente@correo.co')).toEqual({
      direccion: 'yo@correo.co',
      redirigidoDe: 'cliente@correo.co',
    });
    expect(
      destinoDeCorreo(
        config({ ...redirigir, NODE_ENV: 'test' }),
        'cliente@correo.co',
      ),
    ).toEqual({ direccion: 'cliente@correo.co' });
    expect(destinoDeCorreo(config(), 'cliente@correo.co')).toEqual({
      direccion: 'cliente@correo.co',
    });
  });
});
