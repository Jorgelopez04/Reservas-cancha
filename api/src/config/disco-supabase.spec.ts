import { StorageFileNotFoundError } from '@nestjs/storage';
import { DiscoSupabase } from './disco-supabase.js';

const BASE = 'https://abcd1234.supabase.co/storage/v1';

function discoCon(respuesta: () => Response) {
  const fetch = vi.fn(async () => respuesta());
  const disco = new DiscoSupabase({
    url: 'https://abcd1234.supabase.co/',
    llaveSecreta: 'sb_secret_abc',
    bucket: 'evidencias-dano',
    fetch: fetch as unknown as typeof globalThis.fetch,
  });
  const llamada = (i = 0) => {
    const [url, init] = fetch.mock.calls[i] as unknown as [string, RequestInit];
    return { url, init, cabeceras: init.headers as Record<string, string> };
  };
  return { disco, fetch, llamada };
}

describe('DiscoSupabase', () => {
  it('pide a Supabase la URL de subida firmada, con la llave secreta', async () => {
    const { disco, llamada } = discoCon(() =>
      Response.json({
        url: '/object/upload/sign/evidencias-dano/r/a.png?token=t',
      }),
    );

    const subida = await disco.signedUpload('r/a.png', {
      contentType: 'image/png',
      contentLength: 10,
      expiresIn: '10m',
    });

    expect(subida).toMatchObject({
      url: `${BASE}/object/upload/sign/evidencias-dano/r/a.png?token=t`,
      method: 'PUT',
      headers: { 'content-type': 'image/png', 'x-upsert': 'false' },
    });
    const { url, init, cabeceras } = llamada();
    expect(url).toBe(`${BASE}/object/upload/sign/evidencias-dano/r/a.png`);
    expect(init.method).toBe('POST');
    expect(cabeceras).toMatchObject({
      apikey: 'sb_secret_abc',
      authorization: 'Bearer sb_secret_abc',
    });
  });

  it('firma la descarga por los segundos pedidos', async () => {
    const { disco, llamada } = discoCon(() =>
      Response.json({
        signedURL: '/object/sign/evidencias-dano/r/a.png?token=x',
      }),
    );

    expect(await disco.signedUrl('r/a.png', { expiresIn: '10m' })).toBe(
      `${BASE}/object/sign/evidencias-dano/r/a.png?token=x`,
    );
    const pedido = JSON.parse(llamada().init.body as string);
    expect(pedido.expiresIn).toBeGreaterThan(590);
    expect(pedido.expiresIn).toBeLessThanOrEqual(600);
  });

  it('lee tamaño y tipo con HEAD; un archivo que no existe es StorageFileNotFoundError', async () => {
    const { disco, llamada } = discoCon(
      () =>
        new Response(null, {
          headers: { 'content-length': '2048', 'content-type': 'image/webp' },
        }),
    );
    await expect(disco.stat('r/a.webp')).resolves.toMatchObject({
      size: 2048,
      contentType: 'image/webp',
    });
    expect(llamada().url).toBe(
      `${BASE}/object/authenticated/evidencias-dano/r/a.webp`,
    );
    expect(llamada().init.method).toBe('HEAD');

    const faltante = discoCon(() => new Response(null, { status: 400 }));
    await expect(faltante.disco.stat('r/b.png')).rejects.toBeInstanceOf(
      StorageFileNotFoundError,
    );
  });

  it('descarga por rangos y borra varios archivos en una llamada', async () => {
    const { disco, llamada } = discoCon(
      () =>
        new Response('abc', {
          status: 206,
          headers: {
            'content-range': 'bytes 0-2/900',
            'content-type': 'image/png',
          },
        }),
    );
    const { body, size } = await disco.get('r/a.png', {
      range: { start: 0, end: 2 },
    });
    expect(size).toBe(900);
    expect(llamada().cabeceras.range).toBe('bytes=0-2');
    const partes: Buffer[] = [];
    for await (const parte of body) partes.push(Buffer.from(parte as Buffer));
    expect(Buffer.concat(partes).toString()).toBe('abc');

    const borrar = discoCon(() => Response.json([]));
    await borrar.disco.delete(['r/a.png', 'r/b.png']);
    expect(borrar.llamada().url).toBe(`${BASE}/object/evidencias-dano`);
    expect(borrar.llamada().init.method).toBe('DELETE');
    expect(JSON.parse(borrar.llamada().init.body as string)).toEqual({
      prefixes: ['r/a.png', 'r/b.png'],
    });
  });
});
