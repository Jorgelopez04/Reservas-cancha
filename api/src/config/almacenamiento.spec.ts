import type { ConfigService } from '@nestjs/config';
import { LocalDisk } from '@nestjs/storage';
import {
  DISCO_EVIDENCIAS,
  opcionesDeAlmacenamiento,
} from './almacenamiento.js';
import { DiscoSupabase } from './disco-supabase.js';
import type { Entorno } from './entorno.js';

const configCon = (valores: Partial<Entorno>) =>
  ({
    get: (llave: keyof Entorno) =>
      ({
        PORT: 3000,
        SUPABASE_URL: 'https://abcd1234.supabase.co',
        ...valores,
      })[llave],
  }) as unknown as ConfigService<Entorno, true>;

describe('Almacenamiento de fotos', () => {
  it('con la secret key guarda las fotos en Supabase Storage', () => {
    const { disks } = opcionesDeAlmacenamiento(
      configCon({ SUPABASE_SECRET_KEY: 'sb_secret_abc' }),
    );
    expect(disks![DISCO_EVIDENCIAS]).toBeInstanceOf(DiscoSupabase);
  });

  it('sin llave usa una carpeta local y la API sirve las URLs firmadas', async () => {
    const { disks } = opcionesDeAlmacenamiento(configCon({}));
    const disco = disks![DISCO_EVIDENCIAS];
    expect(disco).toBeInstanceOf(LocalDisk);
    const url = await disco.signedUrl('r/foto.png', { expiresIn: '1m' });
    expect(url).toMatch(
      /^http:\/\/localhost:3000\/api\/archivos\/evidencias\?/,
    );
  });
});
