import { createHash, randomUUID } from 'node:crypto';
import { PasarelaWompi } from '../src/modulos/pagos/pasarela-wompi.js';
import { ReembolsosService } from '../src/modulos/pagos/reembolsos.service.js';
import { ExpiracionReservas } from '../src/nucleo/reservas/expiracion-reservas.js';
import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 7: pagos. Reloj fijo el miércoles 10 de marzo de 2027 a las 10:00
 * (Bogotá). Cada prueba usa un cliente nuevo y un turno propio.
 */
const AHORA = new Date('2027-03-10T15:00:00Z');
const como = (token: string) => ({ Authorization: `Bearer ${token}` });

/** Festivos de 2027 (la fuente falsa no tiene ninguno) y una cancha nueva. */
async function prepararDatos(prueba: {
  pg: AppDePrueba['pg'];
  festivos: AppDePrueba['festivos'];
}) {
  prueba.festivos.porAnio.set(2027, [
    { fecha: '2027-03-22', nombre: 'Día de San José' },
  ]);
  const { rows } = await prueba.pg.query<{ id: string }>(
    `insert into recursos (sede_id, tipo_recurso_id, nombre, activo)
     select (select id from sedes limit 1), id, $1, true
     from tipos_recurso where codigo = 'futbol_5' returning id`,
    [`F5 - ${randomUUID()}`],
  );
  return rows[0].id;
}

describe('Pagos con la pasarela simulada (e2e)', () => {
  let prueba: AppDePrueba;
  let cancha: string;
  const http = () => prueba.http();

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    cancha = await prepararDatos(prueba);
  });

  beforeEach(() => {
    prueba.reloj.fijo = AHORA;
  });

  afterAll(() => prueba.cerrar());

  async function reservar(token: string, fecha: string, hora: string) {
    const { body } = await http()
      .post('/api/reservas')
      .set(como(token))
      .send({ recursoId: cancha, fecha, hora, horas: 1 })
      .expect(201);
    return body as { id: string; precioTotal: number; pagoVenceEn: string };
  }

  const iniciar = (token: string, reservaId: string, clave = randomUUID()) =>
    http()
      .post('/api/pagos')
      .set(como(token))
      .set('Idempotency-Key', clave)
      .send({ reservaId });

  const simular = (token: string, pagoId: string, resultado: string) =>
    http()
      .post(`/api/pagos/${pagoId}/simular`)
      .set(como(token))
      .send({ resultado });

  const estadoReserva = async (token: string, id: string) =>
    (await http().get(`/api/reservas/${id}`).set(como(token)).expect(200)).body
      .estado;

  it('prepara el cobro y devuelve la URL del checkout', async () => {
    const { token } = await prueba.crearUsuario('Ana');
    const reserva = await reservar(token, '2027-03-13', '08:00');

    const { body } = await iniciar(token, reserva.id).expect(201);

    expect(body).toMatchObject({
      referencia: expect.stringMatching(/^R-/),
      monto: reserva.precioTotal,
      moneda: 'COP',
      venceEn: reserva.pagoVenceEn,
      pasarela: 'simulada',
      urlCheckout: `simulada://checkout/${body.referencia}`,
    });
  });

  it('exige Idempotency-Key', async () => {
    const { token } = await prueba.crearUsuario('Sin clave');
    const reserva = await reservar(token, '2027-03-13', '09:00');

    const { body } = await http()
      .post('/api/pagos')
      .set(como(token))
      .send({ reservaId: reserva.id })
      .expect(400);
    expect(JSON.stringify(body)).toContain('IDEMPOTENCY_KEY_REQUIRED');
  });

  it('un doble clic con la misma clave repite la respuesta sin crear otro cobro', async () => {
    const { token } = await prueba.crearUsuario('Doble clic');
    const reserva = await reservar(token, '2027-03-13', '10:00');
    const clave = randomUUID();

    const primero = await iniciar(token, reserva.id, clave).expect(201);
    const repetido = await iniciar(token, reserva.id, clave)
      .expect(201)
      .expect('Idempotent-Replayed', 'true');
    expect(repetido.body).toEqual(primero.body);

    // Con otra clave (otro intento), se reutiliza el mismo cobro pendiente.
    const otraVez = await iniciar(token, reserva.id).expect(201);
    expect(otraVez.body.pagoId).toBe(primero.body.pagoId);

    const { rows } = await prueba.pg.query(
      'select id from pagos where reserva_id = $1',
      [reserva.id],
    );
    expect(rows).toHaveLength(1);
  });

  it('solo el dueño paga su reserva; el coordinador no paga', async () => {
    const { token } = await prueba.crearUsuario('Dueña');
    const otro = await prueba.crearUsuario('Otro');
    const coordinador = await prueba.crearUsuario('Coord', 'coordinador');
    const reserva = await reservar(token, '2027-03-13', '11:00');

    await iniciar(otro.token, reserva.id).expect(404);
    await iniciar(coordinador.token, reserva.id).expect(403);

    const { body } = await iniciar(token, reserva.id).expect(201);
    await simular(otro.token, body.pagoId, 'aprobado').expect(404);
  });

  it('un pago aprobado confirma la reserva y ya no se puede volver a pagar', async () => {
    const { token } = await prueba.crearUsuario('Paga');
    const reserva = await reservar(token, '2027-03-13', '12:00');
    const { body: inicio } = await iniciar(token, reserva.id).expect(201);

    const { body } = await simular(token, inicio.pagoId, 'aprobado').expect(
      200,
    );

    expect(body).toMatchObject({
      estado: 'aprobado',
      requiereReembolso: false,
      reserva: { id: reserva.id, estado: 'confirmada' },
    });
    expect(await estadoReserva(token, reserva.id)).toBe('confirmada');

    const { body: error } = await iniciar(token, reserva.id).expect(422);
    expect(error.regla).toBe('ya_pagada');
  });

  it('un pago rechazado deja la reserva pendiente y permite intentar de nuevo', async () => {
    const { token } = await prueba.crearUsuario('Rechazo');
    const reserva = await reservar(token, '2027-03-13', '13:00');
    const { body: primero } = await iniciar(token, reserva.id).expect(201);

    const { body } = await simular(token, primero.pagoId, 'rechazado').expect(
      200,
    );
    expect(body).toMatchObject({
      estado: 'rechazado',
      reserva: { estado: 'pendiente_pago' },
    });

    const { body: segundo } = await iniciar(token, reserva.id).expect(201);
    expect(segundo.referencia).not.toBe(primero.referencia);
    await simular(token, segundo.pagoId, 'aprobado').expect(200);
    expect(await estadoReserva(token, reserva.id)).toBe('confirmada');
  });

  it('no deja abrir el pago cuando el plazo ya venció', async () => {
    const { token } = await prueba.crearUsuario('Tarde');
    const reserva = await reservar(token, '2027-03-13', '14:00');
    prueba.reloj.fijo = new Date(reserva.pagoVenceEn);

    const { body } = await iniciar(token, reserva.id).expect(422);
    expect(body.regla).toBe('plazo_vencido');
  });

  it('un pago tardío confirma la reserva si nadie tomó el turno', async () => {
    const { token } = await prueba.crearUsuario('Tardío con suerte');
    const reserva = await reservar(token, '2027-03-12', '18:00');
    const { body: inicio } = await iniciar(token, reserva.id).expect(201);

    // Wompi aprueba después del plazo (el cliente pagó justo a tiempo).
    prueba.reloj.fijo = new Date('2027-03-12T21:30:00Z');
    const { body } = await simular(token, inicio.pagoId, 'aprobado').expect(
      200,
    );

    expect(body).toMatchObject({
      estado: 'aprobado',
      requiereReembolso: false,
      reserva: { estado: 'confirmada' },
    });
  });

  it('un pago tardío cuyo turno ya tomó otro queda por reembolsar', async () => {
    const ana = await prueba.crearUsuario('Tardío sin suerte');
    const beto = await prueba.crearUsuario('Llegó después');
    const reserva = await reservar(ana.token, '2027-03-12', '20:00');
    const { body: inicio } = await iniciar(ana.token, reserva.id).expect(201);

    // Vence el plazo de Ana y Beto toma el turno liberado.
    prueba.reloj.fijo = new Date('2027-03-12T23:30:00Z');
    const deBeto = await reservar(beto.token, '2027-03-12', '20:00');

    const { body } = await simular(ana.token, inicio.pagoId, 'aprobado').expect(
      200,
    );

    expect(body).toMatchObject({
      estado: 'aprobado',
      requiereReembolso: true,
      motivoReembolso: 'turno_ocupado',
      reserva: { estado: 'expirada' },
    });
    expect(await estadoReserva(beto.token, deBeto.id)).toBe('pendiente_pago');
  });

  it('verificar consulta la pasarela cuando el webhook no llegó', async () => {
    const { token } = await prueba.crearUsuario('Verifica');
    const reserva = await reservar(token, '2027-03-13', '15:00');
    const { body: inicio } = await iniciar(token, reserva.id).expect(201);

    // Sin intento de pago todavía: sigue pendiente.
    const { body: antes } = await http()
      .post(`/api/pagos/${inicio.pagoId}/verificar`)
      .set(como(token))
      .expect(200);
    expect(antes.estado).toBe('pendiente');

    // El cliente pagó en el checkout, pero el aviso no llegó a la API.
    prueba.pasarela.registrar(
      inicio.referencia,
      inicio.monto * 100,
      'APPROVED',
    );
    const { body } = await http()
      .post(`/api/pagos/${inicio.pagoId}/verificar`)
      .set(como(token))
      .expect(200);
    expect(body).toMatchObject({
      estado: 'aprobado',
      reserva: { estado: 'confirmada' },
    });
  });

  it('la tarea programada guarda como expiradas las pendientes vencidas', async () => {
    const { token } = await prueba.crearUsuario('Olvidó pagar');
    const reserva = await reservar(token, '2027-03-14', '08:00');
    prueba.reloj.fijo = new Date('2027-03-14T11:00:00Z');

    const cambiadas = await prueba.app.get(ExpiracionReservas).expirar();

    expect(cambiadas).toBeGreaterThanOrEqual(1);
    const { rows } = await prueba.pg.query<{ estado: string }>(
      'select estado from reservas where id = $1',
      [reserva.id],
    );
    expect(rows[0].estado).toBe('expirada');
  });

  it('con la pasarela simulada el webhook no acepta nada', async () => {
    await http()
      .post('/api/pagos/webhook')
      .send({ event: 'transaction.updated' })
      .expect(401);
  });
});

describe('Pagos con Wompi (e2e, sin red)', () => {
  const secretoEventos = 'test_events_e2e';
  const secretoIntegridad = 'test_integrity_e2e';
  let prueba: AppDePrueba<PasarelaWompi>;
  let cancha: string;
  const http = () => prueba.http();

  beforeAll(async () => {
    prueba = await crearAppDePrueba({
      pasarela: new PasarelaWompi({
        llavePublica: 'pub_test_e2e',
        llavePrivada: 'prv_test_e2e',
        secretoEventos,
        secretoIntegridad,
        urlApi: 'https://sandbox.wompi.co/v1',
        urlCheckout: 'https://checkout.wompi.co/p/',
      }),
    });
    prueba.reloj.fijo = AHORA;
    cancha = await prepararDatos(prueba);
  });

  afterEach(() => vi.restoreAllMocks());
  afterAll(() => prueba.cerrar());

  /** Evento `transaction.updated` firmado como lo firma Wompi. */
  function evento(
    transaccion: {
      id: string;
      reference: string;
      status: string;
      amount_in_cents: number;
    },
    secreto = secretoEventos,
  ) {
    const timestamp = 1_804_000_000;
    const checksum = createHash('sha256')
      .update(
        `${transaccion.id}${transaccion.status}${transaccion.amount_in_cents}${timestamp}${secreto}`,
      )
      .digest('hex');
    return {
      event: 'transaction.updated',
      data: { transaction: { ...transaccion, currency: 'COP' } },
      environment: 'test',
      signature: {
        properties: [
          'transaction.id',
          'transaction.status',
          'transaction.amount_in_cents',
        ],
        checksum,
      },
      timestamp,
      sent_at: '2027-03-10T15:00:00.000Z',
    };
  }

  async function pagoIniciado(nombre: string, hora: string) {
    const { token } = await prueba.crearUsuario(nombre);
    const { body: reserva } = await http()
      .post('/api/reservas')
      .set(como(token))
      .send({ recursoId: cancha, fecha: '2027-03-13', hora, horas: 1 })
      .expect(201);
    const { body: pago } = await http()
      .post('/api/pagos')
      .set(como(token))
      .set('Idempotency-Key', randomUUID())
      .send({ reservaId: reserva.id })
      .expect(201);
    return { token, reserva, pago };
  }

  const estadoReserva = async (token: string, id: string) =>
    (await http().get(`/api/reservas/${id}`).set(como(token)).expect(200)).body
      .estado;

  it('la URL del checkout lleva la firma de integridad con el vencimiento', async () => {
    const { reserva, pago } = await pagoIniciado('Checkout', '08:00');
    const url = new URL(pago.urlCheckout);

    const centavos = String(reserva.precioTotal * 100);
    expect(url.searchParams.get('amount-in-cents')).toBe(centavos);
    expect(url.searchParams.get('expiration-time')).toBe(reserva.pagoVenceEn);
    expect(url.searchParams.get('signature:integrity')).toBe(
      createHash('sha256')
        .update(
          `${pago.referencia}${centavos}COP${reserva.pagoVenceEn}${secretoIntegridad}`,
        )
        .digest('hex'),
    );
  });

  it('un evento firmado de pago aprobado confirma la reserva, aunque llegue dos veces', async () => {
    const { token, reserva, pago } = await pagoIniciado('Webhook', '09:00');
    const aprobado = evento({
      id: 'wompi-tx-1',
      reference: pago.referencia,
      status: 'APPROVED',
      amount_in_cents: pago.monto * 100,
    });

    const { body } = await http()
      .post('/api/pagos/webhook')
      .send(aprobado)
      .expect(200);
    expect(body).toEqual({ recibido: true, resultado: 'confirmada' });
    expect(await estadoReserva(token, reserva.id)).toBe('confirmada');

    // Wompi reintenta si no recibe 200 a tiempo: el segundo no cambia nada.
    const { body: repetido } = await http()
      .post('/api/pagos/webhook')
      .send(aprobado)
      .expect(200);
    expect(repetido.resultado).toBe('sin_cambios');
  });

  it('rechaza un evento con firma falsa o alterado', async () => {
    const { token, reserva, pago } = await pagoIniciado('Fraude', '10:00');
    const datos = {
      id: 'wompi-tx-2',
      reference: pago.referencia,
      status: 'APPROVED',
      amount_in_cents: pago.monto * 100,
    };

    await http()
      .post('/api/pagos/webhook')
      .send(evento(datos, 'test_events_adivinado'))
      .expect(401);

    const alterado = evento({ ...datos, status: 'DECLINED' });
    alterado.data.transaction.status = 'APPROVED';
    await http().post('/api/pagos/webhook').send(alterado).expect(401);

    expect(await estadoReserva(token, reserva.id)).toBe('pendiente_pago');
  });

  it('no confirma un pago por un monto distinto al de la reserva', async () => {
    const { token, reserva, pago } = await pagoIniciado('Monto', '11:00');

    const { body } = await http()
      .post('/api/pagos/webhook')
      .send(
        evento({
          id: 'wompi-tx-3',
          reference: pago.referencia,
          status: 'APPROVED',
          amount_in_cents: 100,
        }),
      )
      .expect(200);

    expect(body.resultado).toBe('monto_invalido');
    expect(await estadoReserva(token, reserva.id)).toBe('pendiente_pago');
  });

  it('verificar consulta la transacción en Wompi con la llave privada', async () => {
    const { token, reserva, pago } = await pagoIniciado('Verifica', '12:00');
    const fetch = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      Response.json({
        data: [
          {
            id: 'wompi-tx-4',
            reference: pago.referencia,
            status: 'APPROVED',
            amount_in_cents: pago.monto * 100,
            currency: 'COP',
          },
        ],
      }),
    );

    const { body } = await http()
      .post(`/api/pagos/${pago.pagoId}/verificar`)
      .set(como(token))
      .expect(200);

    expect(body.reserva).toEqual({ id: reserva.id, estado: 'confirmada' });
    expect((fetch.mock.calls[0][0] as URL).href).toContain(
      `/transactions?reference=${pago.referencia}`,
    );
  });

  it('si Wompi no responde, verificar responde 503', async () => {
    const { token, pago } = await pagoIniciado('Caída', '13:00');
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      new Response(null, { status: 503 }),
    );

    await http()
      .post(`/api/pagos/${pago.pagoId}/verificar`)
      .set(como(token))
      .expect(503);
  });

  it('el simulador no existe con Wompi', async () => {
    const { token, pago } = await pagoIniciado('Simula', '14:00');

    await http()
      .post(`/api/pagos/${pago.pagoId}/simular`)
      .set(como(token))
      .send({ resultado: 'aprobado' })
      .expect(404);
  });

  it('el reembolso se crea en Wompi y se confirma con su evento, aunque cambie el formato del id', async () => {
    const { token, reserva, pago } = await pagoIniciado('Reembolso', '15:00');
    const centavos = pago.monto * 100;
    await http()
      .post('/api/pagos/webhook')
      .send(
        evento({
          id: 'wompi-tx-r',
          reference: pago.referencia,
          status: 'APPROVED',
          amount_in_cents: centavos,
        }),
      )
      .expect(200);
    await http()
      .post(`/api/reservas/${reserva.id}/cancelar`)
      .set(como(token))
      .send({})
      .expect(200);

    // Wompi acepta el reembolso y lo deja en proceso.
    const fetch = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      Response.json(
        {
          data: {
            id: 1523,
            transaction_id: 'wompi-tx-r',
            status: 'PENDING',
            amount_in_cents: centavos,
          },
        },
        { status: 201 },
      ),
    );
    await prueba.app.get(ReembolsosService).ejecutarPendientes();
    const enviado = JSON.parse(fetch.mock.calls[0][1]?.body as string);
    expect(enviado).toMatchObject({
      transaction_id: 'wompi-tx-r',
      amount_in_cents: centavos,
    });

    // El evento llega con un id de texto distinto; se enlaza por la referencia.
    const timestamp = 1_804_000_100;
    const refund = {
      id: 'COa7Bk9m1',
      transaction_id: 'wompi-tx-r',
      status: 'APPROVED',
      amount_in_cents: centavos,
      references: enviado.references,
    };
    const { body } = await http()
      .post('/api/pagos/webhook')
      .send({
        event: 'refund.updated',
        data: { refund },
        environment: 'test',
        signature: {
          properties: ['refund.id', 'refund.status', 'refund.amount_in_cents'],
          checksum: createHash('sha256')
            .update(`COa7Bk9m1APPROVED${centavos}${timestamp}${secretoEventos}`)
            .digest('hex'),
        },
        timestamp,
      })
      .expect(200);

    expect(body.resultado).toBe('reembolso_actualizado');
    const { rows } = await prueba.pg.query<{ estado: string }>(
      `select estado from pagos where reserva_id = $1 and tipo = 'reembolso'`,
      [reserva.id],
    );
    expect(rows).toEqual([{ estado: 'aprobado' }]);
  });
});
