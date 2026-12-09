import { createHash, timingSafeEqual } from 'node:crypto';
import { z } from 'zod';
import {
  ErrorPasarela,
  ESTADOS_REEMBOLSO,
  ESTADOS_TRANSACCION,
  type EventoPasarela,
  EventoInvalido,
  type PasarelaDePagos,
  type ReembolsoPasarela,
  type SolicitudCheckout,
  type SolicitudReembolso,
  type TransaccionPasarela,
} from './pasarela.js';

export interface ConfiguracionWompi {
  llavePublica: string;
  llavePrivada: string;
  secretoEventos: string;
  secretoIntegridad: string;
  /** https://sandbox.wompi.co/v1 o https://production.wompi.co/v1 */
  urlApi: string;
  /** https://checkout.wompi.co/p/ */
  urlCheckout: string;
  urlRetorno?: string;
}

const transaccionWompi = z.object({
  id: z.string().min(1),
  reference: z.string().min(1),
  status: z.enum(ESTADOS_TRANSACCION),
  amount_in_cents: z.number().int(),
  currency: z.string(),
  created_at: z.string().optional(),
});

// El id llega como número al crear el reembolso y como texto después.
const reembolsoWompi = z.object({
  id: z.union([z.string().min(1), z.number().int()]).transform(String),
  transaction_id: z.string().min(1),
  status: z.enum(ESTADOS_REEMBOLSO),
  amount_in_cents: z.number().int(),
  references: z.array(z.string()).nullish(),
});

const eventoWompi = z.object({
  event: z.string(),
  data: z.record(z.string(), z.unknown()),
  environment: z.enum(['test', 'prod']),
  signature: z.object({
    properties: z.array(z.string().min(1)).min(1),
    checksum: z.string().min(1),
  }),
  timestamp: z.number().int(),
});

/**
 * Adaptador de Wompi (https://docs.wompi.co): Web Checkout con firma de
 * integridad, eventos firmados con el secreto de eventos y consulta de
 * transacciones con la llave privada.
 */
export class PasarelaWompi implements PasarelaDePagos {
  readonly nombre = 'wompi';
  private readonly ambiente: 'test' | 'prod';

  constructor(private readonly config: ConfiguracionWompi) {
    this.ambiente = config.llavePublica.startsWith('pub_prod_')
      ? 'prod'
      : 'test';
  }

  urlDeCheckout({
    referencia,
    montoCentavos,
    venceEn,
  }: SolicitudCheckout): string {
    const moneda = 'COP';
    const vence = venceEn.toISOString();
    const firma = firmaDeIntegridad(
      { referencia, montoCentavos, moneda, venceEn: vence },
      this.config.secretoIntegridad,
    );

    const url = new URL(this.config.urlCheckout);
    url.searchParams.set('public-key', this.config.llavePublica);
    url.searchParams.set('currency', moneda);
    url.searchParams.set('amount-in-cents', String(montoCentavos));
    url.searchParams.set('reference', referencia);
    url.searchParams.set('expiration-time', vence);
    url.searchParams.set('signature:integrity', firma);
    if (this.config.urlRetorno) {
      url.searchParams.set('redirect-url', this.config.urlRetorno);
    }
    return url.toString();
  }

  async buscarPorReferencia(
    referencia: string,
    signal?: AbortSignal,
  ): Promise<TransaccionPasarela | null> {
    const url = this.url('/transactions');
    url.searchParams.set('reference', referencia);

    const respuesta = await fetch(url, {
      signal,
      headers: this.cabeceras(),
    });
    if (!respuesta.ok) {
      throw new ErrorPasarela(respuesta.status);
    }

    const { data } = z
      .object({ data: z.array(transaccionWompi) })
      .parse(await respuesta.json());
    const coincidentes = data.filter((t) => t.reference === referencia);
    const elegida =
      coincidentes.find((t) => t.status === 'APPROVED') ??
      coincidentes.sort((a, b) =>
        (b.created_at ?? '').localeCompare(a.created_at ?? ''),
      )[0];
    return elegida ? aTransaccion(elegida) : null;
  }

  leerEvento(cuerpo: unknown): EventoPasarela | null {
    const evento = eventoWompi.safeParse(cuerpo);
    if (!evento.success) {
      throw new EventoInvalido('El evento no tiene el formato de Wompi');
    }
    const { data, signature, timestamp, environment } = evento.data;

    // Checksum = SHA-256 de los valores de `properties` (en ese orden),
    // el timestamp y el secreto de eventos. Las propiedades vienen en el
    // evento: no se asumen fijas.
    const valores = signature.properties.map((ruta) => valorEn(data, ruta));
    const esperado = sha256(
      `${valores.join('')}${timestamp}${this.config.secretoEventos}`,
    );
    if (!igualesEnTiempoConstante(esperado, signature.checksum)) {
      throw new EventoInvalido('La firma del evento no coincide');
    }
    // Un evento de sandbox nunca confirma un pago de producción, ni al revés.
    if (environment !== this.ambiente) {
      throw new EventoInvalido('El evento es de otro ambiente');
    }

    switch (evento.data.event) {
      case 'transaction.updated':
        return {
          tipo: 'transaccion',
          transaccion: aTransaccion(transaccionWompi.parse(data.transaction)),
        };
      case 'refund.updated':
        return {
          tipo: 'reembolso',
          reembolso: aReembolso(reembolsoWompi.parse(data.refund)),
        };
      default:
        return null;
    }
  }

  async reembolsar(
    { idTransaccion, montoCentavos, referencia }: SolicitudReembolso,
    signal?: AbortSignal,
  ): Promise<ReembolsoPasarela> {
    const respuesta = await fetch(this.url('/refunds'), {
      method: 'POST',
      signal,
      headers: { ...this.cabeceras(), 'content-type': 'application/json' },
      body: JSON.stringify({
        transaction_id: idTransaccion,
        amount_in_cents: montoCentavos,
        references: [referencia],
      }),
    });
    return this.leerReembolso(respuesta);
  }

  async consultarReembolso(
    id: string,
    signal?: AbortSignal,
  ): Promise<ReembolsoPasarela> {
    const respuesta = await fetch(
      this.url(`/refunds/${encodeURIComponent(id)}`),
      { signal, headers: this.cabeceras() },
    );
    return this.leerReembolso(respuesta);
  }

  private async leerReembolso(respuesta: Response) {
    if (!respuesta.ok) {
      throw new ErrorPasarela(respuesta.status);
    }
    const { data } = z
      .object({ data: reembolsoWompi })
      .parse(await respuesta.json());
    return aReembolso(data);
  }

  private url(ruta: string) {
    return new URL(`${this.config.urlApi.replace(/\/$/, '')}${ruta}`);
  }

  private cabeceras() {
    return {
      accept: 'application/json',
      authorization: `Bearer ${this.config.llavePrivada}`,
    };
  }
}

/**
 * Firma de integridad del Web Checkout: SHA-256 de referencia, monto en
 * centavos, moneda, vencimiento (si se envía) y secreto, en ese orden.
 */
export function firmaDeIntegridad(
  partes: {
    referencia: string;
    montoCentavos: number;
    moneda: string;
    venceEn?: string;
  },
  secreto: string,
): string {
  const { referencia, montoCentavos, moneda, venceEn = '' } = partes;
  return sha256(`${referencia}${montoCentavos}${moneda}${venceEn}${secreto}`);
}

function aTransaccion(
  t: z.infer<typeof transaccionWompi>,
): TransaccionPasarela {
  return {
    id: t.id,
    referencia: t.reference,
    estado: t.status,
    montoCentavos: t.amount_in_cents,
    moneda: t.currency,
  };
}

function aReembolso(r: z.infer<typeof reembolsoWompi>): ReembolsoPasarela {
  return {
    id: r.id,
    idTransaccion: r.transaction_id,
    estado: r.status,
    montoCentavos: r.amount_in_cents,
    ...(r.references && { referencias: r.references }),
  };
}

/** Lee `transaction.amount_in_cents` dentro de `data`. */
function valorEn(data: Record<string, unknown>, ruta: string): string {
  let actual: unknown = data;
  for (const parte of ruta.split('.')) {
    if (actual === null || typeof actual !== 'object') {
      throw new EventoInvalido(`El evento no trae ${ruta}`);
    }
    actual = (actual as Record<string, unknown>)[parte];
  }
  if (
    typeof actual !== 'string' &&
    typeof actual !== 'number' &&
    typeof actual !== 'boolean'
  ) {
    throw new EventoInvalido(`El evento no trae ${ruta}`);
  }
  return String(actual);
}

function sha256(texto: string): string {
  return createHash('sha256').update(texto).digest('hex');
}

function igualesEnTiempoConstante(a: string, b: string): boolean {
  const x = Buffer.from(a.toLowerCase());
  const y = Buffer.from(b.toLowerCase());
  return x.length === y.length && timingSafeEqual(x, y);
}
