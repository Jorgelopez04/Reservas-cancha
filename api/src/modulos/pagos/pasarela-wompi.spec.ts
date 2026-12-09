import { createHash } from 'node:crypto';
import { EventoInvalido } from './pasarela.js';
import { firmaDeIntegridad, PasarelaWompi } from './pasarela-wompi.js';

const config = {
  llavePublica: 'pub_prod_Kw4aC0rZVgLZQn209NbEKPuXLzBD28Zx',
  llavePrivada: 'prv_prod_434092Xa65F54dd6a181D1f87DFa03CzS',
  secretoEventos: 'prod_events_OcHnIzeBl5socpwByQ4hA52Em3USQ93Z',
  secretoIntegridad: 'prod_integrity_Z5mMke9x0k8gpErbDqwrJXMqsI6SFli6',
  urlApi: 'https://production.wompi.co/v1',
  urlCheckout: 'https://checkout.wompi.co/p/',
};

/**
 * El evento de ejemplo de la documentación de Wompi. El checksum que
 * publica es ilustrativo (no corresponde a sus datos), así que se calcula
 * con la fórmula documentada: valores de `properties`, timestamp y secreto.
 */
const eventoDeLaDocumentacion = () => {
  const evento = {
    event: 'transaction.updated',
    data: {
      transaction: {
        id: '1234-1610641025-49201',
        amount_in_cents: 4490000,
        reference: 'MZQ3X2DE2SMX',
        customer_email: 'juan.perez@gmail.com',
        currency: 'COP',
        payment_method_type: 'NEQUI',
        redirect_url: 'https://mitienda.com.co/pagos/redireccion',
        status: 'APPROVED',
      },
    },
    environment: 'prod',
    signature: {
      properties: [
        'transaction.id',
        'transaction.status',
        'transaction.amount_in_cents',
      ],
      checksum: '',
    },
    timestamp: 1530291411,
    sent_at: '2018-07-20T16:45:05.000Z',
  };
  evento.signature.checksum = createHash('sha256')
    .update(
      `1234-1610641025-49201APPROVED44900001530291411${config.secretoEventos}`,
    )
    .digest('hex')
    .toUpperCase();
  return evento;
};

describe('PasarelaWompi', () => {
  const wompi = new PasarelaWompi(config);

  afterEach(() => vi.restoreAllMocks());

  it('calcula la firma de integridad como la documentación de Wompi', () => {
    expect(
      firmaDeIntegridad(
        {
          referencia: 'sk8-438k4-xmxm392-sn2m',
          montoCentavos: 2490000,
          moneda: 'COP',
        },
        config.secretoIntegridad,
      ),
    ).toBe('37c8407747e595535433ef8f6a811d853cd943046624a0ec04662b17bbf33bf5');
  });

  it('arma la URL del checkout con el vencimiento dentro de la firma', () => {
    const venceEn = new Date('2027-03-13T21:00:00Z');
    const url = new URL(
      wompi.urlDeCheckout({
        referencia: 'R-1',
        montoCentavos: 27_000_000,
        venceEn,
      }),
    );

    expect(url.origin + url.pathname).toBe('https://checkout.wompi.co/p/');
    expect(Object.fromEntries(url.searchParams)).toEqual({
      'public-key': config.llavePublica,
      currency: 'COP',
      'amount-in-cents': '27000000',
      reference: 'R-1',
      'expiration-time': '2027-03-13T21:00:00.000Z',
      'signature:integrity': createHash('sha256')
        .update(
          `R-127000000COP2027-03-13T21:00:00.000Z${config.secretoIntegridad}`,
        )
        .digest('hex'),
    });
  });

  it('acepta un evento bien firmado', () => {
    expect(wompi.leerEvento(eventoDeLaDocumentacion())).toEqual({
      tipo: 'transaccion',
      transaccion: {
        id: '1234-1610641025-49201',
        referencia: 'MZQ3X2DE2SMX',
        estado: 'APPROVED',
        montoCentavos: 4490000,
        moneda: 'COP',
      },
    });
  });

  it('rechaza un evento alterado, sin firma o de otro ambiente', () => {
    const alterado = eventoDeLaDocumentacion();
    alterado.data.transaction.amount_in_cents = 100;
    expect(() => wompi.leerEvento(alterado)).toThrow(EventoInvalido);

    const { signature: _firma, ...sinFirma } = eventoDeLaDocumentacion();
    expect(() => wompi.leerEvento(sinFirma)).toThrow(EventoInvalido);

    const sandbox = new PasarelaWompi({
      ...config,
      llavePublica: 'pub_test_x',
    });
    expect(() => sandbox.leerEvento(eventoDeLaDocumentacion())).toThrow(
      'otro ambiente',
    );
  });

  it('consulta las transacciones de una referencia con la llave privada', async () => {
    const fetch = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      Response.json({
        data: [
          {
            id: 't1',
            reference: 'R-1',
            status: 'DECLINED',
            amount_in_cents: 100,
            currency: 'COP',
            created_at: '2027-03-10T15:00:00Z',
          },
          {
            id: 't2',
            reference: 'R-1',
            status: 'APPROVED',
            amount_in_cents: 100,
            currency: 'COP',
            created_at: '2027-03-10T15:01:00Z',
          },
        ],
      }),
    );

    await expect(wompi.buscarPorReferencia('R-1')).resolves.toMatchObject({
      id: 't2',
      estado: 'APPROVED',
    });
    const [url, init] = fetch.mock.calls[0];
    expect((url as URL).href).toBe(
      'https://production.wompi.co/v1/transactions?reference=R-1',
    );
    expect(init?.headers).toMatchObject({
      authorization: `Bearer ${config.llavePrivada}`,
    });
  });

  it('informa el estado HTTP cuando Wompi falla', async () => {
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      new Response(null, { status: 503 }),
    );
    await expect(wompi.buscarPorReferencia('R-1')).rejects.toMatchObject({
      status: 503,
    });
  });

  it('crea un reembolso con nuestra referencia y la llave privada', async () => {
    const fetch = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      Response.json(
        {
          data: {
            id: 1523,
            transaction_id: 't1',
            status: 'PENDING',
            amount_in_cents: 50000,
          },
        },
        { status: 201 },
      ),
    );

    await expect(
      wompi.reembolsar({
        idTransaccion: 't1',
        montoCentavos: 50000,
        referencia: 'D-1',
      }),
    ).resolves.toEqual({
      // Wompi devuelve el id como número al crear: se guarda como texto.
      id: '1523',
      idTransaccion: 't1',
      estado: 'PENDING',
      montoCentavos: 50000,
    });
    const [url, init] = fetch.mock.calls[0];
    expect((url as URL).href).toBe('https://production.wompi.co/v1/refunds');
    expect(init?.method).toBe('POST');
    expect(JSON.parse(init?.body as string)).toEqual({
      transaction_id: 't1',
      amount_in_cents: 50000,
      references: ['D-1'],
    });
    expect(init?.headers).toMatchObject({
      authorization: `Bearer ${config.llavePrivada}`,
    });
  });

  it('consulta un reembolso por su id', async () => {
    const fetch = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      Response.json({
        data: {
          id: 'COa7Bk9m1',
          transaction_id: 't1',
          status: 'APPROVED',
          amount_in_cents: 50000,
        },
      }),
    );

    await expect(wompi.consultarReembolso('COa7Bk9m1')).resolves.toMatchObject({
      id: 'COa7Bk9m1',
      estado: 'APPROVED',
    });
    expect((fetch.mock.calls[0][0] as URL).href).toBe(
      'https://production.wompi.co/v1/refunds/COa7Bk9m1',
    );
  });

  it('informa el 422 de Wompi cuando ya hay un reembolso en proceso', async () => {
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      new Response(null, { status: 422 }),
    );
    await expect(
      wompi.reembolsar({
        idTransaccion: 't1',
        montoCentavos: 1,
        referencia: 'D',
      }),
    ).rejects.toMatchObject({ status: 422 });
  });

  it('lee un evento firmado de reembolso con nuestras referencias', () => {
    const refund = {
      id: 'COa7Bk9m1',
      transaction_id: 't1',
      status: 'DECLINED',
      amount_in_cents: 50000,
      references: ['D-1'],
    };
    const timestamp = 1_804_000_000;
    const evento = {
      event: 'refund.updated',
      data: { refund },
      environment: 'prod',
      signature: {
        properties: ['refund.id', 'refund.status'],
        checksum: createHash('sha256')
          .update(`COa7Bk9m1DECLINED${timestamp}${config.secretoEventos}`)
          .digest('hex'),
      },
      timestamp,
    };

    expect(wompi.leerEvento(evento)).toEqual({
      tipo: 'reembolso',
      reembolso: {
        id: 'COa7Bk9m1',
        idTransaccion: 't1',
        estado: 'DECLINED',
        montoCentavos: 50000,
        referencias: ['D-1'],
      },
    });
  });
});
