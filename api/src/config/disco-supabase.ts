import { Readable } from 'node:stream';
import {
  StorageDisk,
  type StorageDownload,
  type StorageFile,
  StorageFileNotFoundError,
  type StorageListPage,
  type StorageObjectWrite,
  type StorageRange,
  StorageServiceError,
  type StorageSignalOptions,
  type StorageSignedUpload,
  type StorageSignedUploadRequest,
  type StorageWriteResult,
} from '@nestjs/storage';

export interface OpcionesDiscoSupabase {
  /** URL del proyecto, `https://<ref>.supabase.co`. */
  url: string;
  /** Secret key (`sb_secret_…`): solo en el servidor, salta el RLS. */
  llaveSecreta: string;
  bucket: string;
  fetch?: typeof fetch;
}

/**
 * Disco de `@nestjs/storage` sobre la API REST de Supabase Storage. El
 * `S3Disk` oficial no sirve: exige un endpoint sin ruta, y la API S3 de
 * Supabase vive en `/storage/v1/s3`.
 *
 * Las URLs firmadas las emite Supabase: la de descarga vence cuando se
 * pide; la de subida dura 2 horas y es para un solo archivo, sin
 * sobrescribir. El bucket rechaza archivos de más de 5 MB o de otro tipo, y
 * la API comprueba cada foto al confirmarla.
 */
export class DiscoSupabase extends StorageDisk {
  private readonly base: string;
  private readonly cabeceras: Record<string, string>;
  private readonly fetch: typeof fetch;

  constructor(private readonly opciones: OpcionesDiscoSupabase) {
    super();
    this.base = `${opciones.url.replace(/\/+$/, '')}/storage/v1`;
    this.cabeceras = {
      apikey: opciones.llaveSecreta,
      authorization: `Bearer ${opciones.llaveSecreta}`,
    };
    this.fetch = opciones.fetch ?? globalThis.fetch;
  }

  protected async writeObject(
    key: string,
    body: AsyncIterable<Buffer>,
    file: StorageObjectWrite,
  ): Promise<StorageWriteResult> {
    const partes: Buffer[] = [];
    for await (const parte of body) partes.push(parte);
    const contenido = Buffer.concat(partes);
    await this.pedir('put', `/object/${this.ruta(key)}`, {
      method: 'POST',
      headers: { 'content-type': file.contentType, 'x-upsert': 'true' },
      body: contenido,
      signal: file.signal,
    });
    return { key, size: contenido.length, contentType: file.contentType };
  }

  protected async readObject(
    key: string,
    range: StorageRange | undefined,
    options?: StorageSignalOptions,
  ): Promise<StorageDownload> {
    const respuesta = await this.pedir(
      'get',
      `/object/authenticated/${this.ruta(key)}`,
      {
        headers: range ? { range: rangoHttp(range) } : {},
        signal: options?.signal,
      },
      key,
    );
    return {
      ...this.archivo(key, respuesta),
      body: respuesta.body
        ? Readable.fromWeb(respuesta.body as never)
        : Readable.from([]),
    };
  }

  protected async headObject(
    key: string,
    options?: StorageSignalOptions,
  ): Promise<StorageFile> {
    const respuesta = await this.pedir(
      'stat',
      `/object/authenticated/${this.ruta(key)}`,
      { method: 'HEAD', signal: options?.signal },
      key,
    );
    return this.archivo(key, respuesta);
  }

  protected async deleteObjects(
    keys: string[],
    options?: StorageSignalOptions,
  ): Promise<void> {
    await this.pedir('delete', `/object/${this.opciones.bucket}`, {
      method: 'DELETE',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ prefixes: keys }),
      signal: options?.signal,
    });
  }

  protected async listObjects(options: {
    prefix: string;
    cursor?: string;
    limit: number;
    signal?: AbortSignal;
  }): Promise<StorageListPage> {
    const desde = Number(options.cursor ?? 0);
    const respuesta = await this.pedir(
      'list',
      `/object/list/${this.opciones.bucket}`,
      {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({
          prefix: options.prefix,
          limit: options.limit,
          offset: desde,
        }),
        signal: options.signal,
      },
    );
    const filas = (await respuesta.json()) as {
      name: string;
      metadata?: { size?: number; eTag?: string; lastModified?: string };
    }[];
    const carpeta = options.prefix.replace(/[^/]*$/, '');
    return {
      entries: filas.map((fila) => ({
        key: `${carpeta}${fila.name}`,
        size: fila.metadata?.size ?? 0,
        etag: fila.metadata?.eTag,
        lastModified: new Date(fila.metadata?.lastModified ?? 0),
      })),
      cursor:
        filas.length === options.limit
          ? String(desde + filas.length)
          : undefined,
    };
  }

  protected async copyObject(
    from: string,
    to: string,
    options?: StorageSignalOptions,
  ): Promise<StorageWriteResult> {
    await this.pedir('copy', '/object/copy', {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        bucketId: this.opciones.bucket,
        sourceKey: from,
        destinationKey: to,
      }),
      signal: options?.signal,
    });
    const archivo = await this.headObject(to, options);
    return {
      key: to,
      size: archivo.size,
      contentType: archivo.contentType,
      etag: archivo.etag,
    };
  }

  protected async presignGet(key: string, expiresAt: Date): Promise<string> {
    const segundos = Math.max(
      1,
      Math.ceil((expiresAt.getTime() - Date.now()) / 1000),
    );
    const respuesta = await this.pedir(
      'signedUrl',
      `/object/sign/${this.ruta(key)}`,
      {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ expiresIn: segundos }),
      },
      key,
    );
    const { signedURL } = (await respuesta.json()) as { signedURL: string };
    return `${this.base}${signedURL}`;
  }

  protected async presignPut(
    key: string,
    expiresAt: Date,
    request: StorageSignedUploadRequest,
  ): Promise<StorageSignedUpload> {
    const respuesta = await this.pedir(
      'signedUpload',
      `/object/upload/sign/${this.ruta(key)}`,
      {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: '{}',
      },
    );
    const { url } = (await respuesta.json()) as { url: string };
    return {
      url: `${this.base}${url}`,
      method: 'PUT',
      headers: { 'content-type': request.contentType, 'x-upsert': 'false' },
      expiresAt,
    };
  }

  private ruta(key: string) {
    const segmentos = key.split('/').map(encodeURIComponent).join('/');
    return `${this.opciones.bucket}/${segmentos}`;
  }

  private archivo(key: string, respuesta: Response): StorageFile {
    const largo =
      respuesta.headers.get('content-range')?.split('/')[1] ??
      respuesta.headers.get('content-length');
    return {
      key,
      size: Number(largo ?? 0),
      contentType:
        respuesta.headers.get('content-type') ?? 'application/octet-stream',
      etag: respuesta.headers.get('etag') ?? undefined,
      lastModified: new Date(respuesta.headers.get('last-modified') ?? 0),
      metadata: {},
    };
  }

  /**
   * Hace la petición con la llave secreta. Supabase responde 400 o 404
   * cuando el archivo no existe: con `key`, eso es `StorageFileNotFoundError`.
   */
  private async pedir(
    operacion: string,
    ruta: string,
    init: RequestInit,
    key?: string,
  ): Promise<Response> {
    const respuesta = await this.fetch(`${this.base}${ruta}`, {
      ...init,
      headers: { ...this.cabeceras, ...(init.headers as object) },
    });
    if (respuesta.ok) return respuesta;
    if (key !== undefined && [400, 404].includes(respuesta.status)) {
      throw new StorageFileNotFoundError(key);
    }
    throw new StorageServiceError({
      operation: operacion,
      code: `HTTP_${respuesta.status}`,
      message: `Supabase Storage respondió ${respuesta.status} en ${operacion}`,
      upstreamStatus: respuesta.status,
    });
  }
}

function rangoHttp(rango: StorageRange): string {
  if ('suffix' in rango) return `bytes=-${rango.suffix}`;
  return `bytes=${rango.start}-${rango.end ?? ''}`;
}
