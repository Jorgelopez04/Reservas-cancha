import { randomUUID } from 'node:crypto';
import { ReembolsosService } from '../src/modulos/pagos/reembolsos.service.js';
import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 8: cancelación y reembolsos, con la pasarela simulada. Reloj fijo el
 * miércoles 10 de marzo de 2027 a las 10:00 (Bogotá); cada prueba usa un
 * cliente nuevo y un turno propio.
 */
const AHORA = new Date('2027-03-10T15:00:00Z');
const como = (token: string) => ({ Authorization: `Bearer ${token}` });

describe('Cancelación y reembolsos (e2e)', () => {
  let prueba: AppDePrueba;
  let cancha: string;
  let admin: { id: string; token: string };
  const http = () => prueba.http();
  const ejecutarReembolsos = () =>
    prueba.app.get(ReembolsosService).ejecutarPendientes();

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    prueba.festivos.porAnio.set(2027, [
      { fecha: '2027-03-22', nombre: 'Día de San José' },
    ]);
    const { rows } = await prueba.pg.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select (select id from sedes limit 1), id, 'F5 - Cancelaciones'
       from tipos_recurso where codigo = 'futbol_5' returning id`,
    );
    cancha = rows[0].id;
    admin = await prueba.crearUsuario('Admin', 'admin');
  });

  beforeEach(() => {
    prueba.reloj.fijo = AHORA;
    prueba.pasarela.reembolsosResponden = 'aprobar';
  });

  afterAll(() => prueba.cerrar());

  async function reservar(token: string, fecha: string, hora: string) {
    const { body } = await http()
      .post('/api/reservas')
      .set(como(token))
      .send({ recursoId: cancha, fecha, hora, horas: 1 })
      .expect(201);
    return body as { id: string; precioTotal: number; inicio: string };
  }

  /** Reserva y la paga con la pasarela simulada. */
  async function reservaPagada(nombre: string, fecha: string, hora: string) {
    const usuario = await prueba.crearUsuario(nombre);
    const reserva = await reservar(usuario.token, fecha, hora);
    const { body: pago } = await http()
      .post('/api/pagos')
      .set(como(usuario.token))
      .set('Idempotency-Key', randomUUID())
      .send({ reservaId: reserva.id })
      .expect(201);
    await http()
      .post(`/api/pagos/${pago.pagoId}/simular`)
      .set(como(usuario.token))
      .send({ resultado: 'aprobado' })
      .expect(200);
    return { ...usuario, reserva, pago };
  }

  const cancelar = (token: string, id: string, cuerpo: object = {}) =>
    http().post(`/api/reservas/${id}/cancelar`).set(como(token)).send(cuerpo);

  const reembolsosDe = async (reservaId: string) =>
    (
      await prueba.pg.query<{
        id: string;
        estado: string;
        monto: number;
        intentos: number;
        ultimo_error: string | null;
      }>(
        `select id, estado, monto, intentos, ultimo_error from pagos
         where reserva_id = $1 and tipo = 'reembolso'`,
        [reservaId],
      )
    ).rows;

  it('la dueña cancela con 5 horas o más: devolución total y el turno se libera', async () => {
    const ana = await reservaPagada('Ana', '2027-03-13', '08:00');

    const { body } = await cancelar(ana.token, ana.reserva.id).expect(200);

    expect(body).toMatchObject({
      estado: 'cancelada',
      devolucion: { tipo: 'total', monto: ana.reserva.precioTotal },
    });
    expect(await reembolsosDe(ana.reserva.id)).toMatchObject([
      { estado: 'pendiente', monto: ana.reserva.precioTotal },
    ]);

    // La tarea envía el reembolso a la pasarela.
    await ejecutarReembolsos();
    expect(await reembolsosDe(ana.reserva.id)).toMatchObject([
      { estado: 'aprobado' },
    ]);
    expect(prueba.pasarela.reembolsosRecibidos.at(-1)).toMatchObject({
      montoCentavos: ana.reserva.precioTotal * 100,
      referencia: expect.stringMatching(/^D-/),
    });

    // Otro cliente puede tomar el turno.
    const beto = await prueba.crearUsuario('Beto');
    await reservar(beto.token, '2027-03-13', '08:00');
  });

  it('con menos de 5 horas cancela sin devolución, y el turno igual se libera', async () => {
    const ana = await reservaPagada('Tarde', '2027-03-10', '18:00');
    // El turno empieza a las 23:00 UTC; faltan 4 horas.
    prueba.reloj.fijo = new Date('2027-03-10T19:00:00Z');

    const { body } = await cancelar(ana.token, ana.reserva.id).expect(200);

    expect(body.devolucion).toEqual({ tipo: 'ninguna', monto: 0 });
    expect(await reembolsosDe(ana.reserva.id)).toEqual([]);
    const beto = await prueba.crearUsuario('Aprovecha');
    await reservar(beto.token, '2027-03-10', '18:00');
  });

  it('una pendiente sin pagar se cancela y su cobro queda anulado', async () => {
    const { token } = await prueba.crearUsuario('Sin pagar');
    const reserva = await reservar(token, '2027-03-13', '09:00');
    const { body: pago } = await http()
      .post('/api/pagos')
      .set(como(token))
      .set('Idempotency-Key', randomUUID())
      .send({ reservaId: reserva.id })
      .expect(201);

    const { body } = await cancelar(token, reserva.id).expect(200);
    expect(body.devolucion).toEqual({ tipo: 'sin_pago', monto: 0 });

    // Si termina de pagar en la pasarela después de cancelar, se reembolsa.
    const { body: tardio } = await http()
      .post(`/api/pagos/${pago.pagoId}/simular`)
      .set(como(token))
      .send({ resultado: 'aprobado' })
      .expect(200);
    expect(tardio).toMatchObject({
      estado: 'aprobado',
      requiereReembolso: true,
      motivoReembolso: 'reserva_no_pagable',
      reserva: { estado: 'cancelada' },
    });
    expect(await reembolsosDe(reserva.id)).toHaveLength(1);
  });

  it('cancelar dos veces no reembolsa dos veces', async () => {
    const ana = await reservaPagada('Dos veces', '2027-03-13', '10:00');

    await cancelar(ana.token, ana.reserva.id).expect(200);
    const { body } = await cancelar(ana.token, ana.reserva.id).expect(422);

    expect(body.regla).toBe('no_cancelable');
    expect(await reembolsosDe(ana.reserva.id)).toHaveLength(1);
  });

  it('no se cancela una reserva que ya empezó ni una expirada', async () => {
    const ana = await reservaPagada('Empezó', '2027-03-10', '19:00');
    prueba.reloj.fijo = new Date(ana.reserva.inicio);
    expect(
      (await cancelar(ana.token, ana.reserva.id).expect(422)).body.regla,
    ).toBe('ya_empezo');

    prueba.reloj.fijo = AHORA;
    const { token } = await prueba.crearUsuario('Expiró');
    const reserva = await reservar(token, '2027-03-12', '08:00');
    prueba.reloj.fijo = new Date('2027-03-12T11:30:00Z');
    expect((await cancelar(token, reserva.id).expect(422)).body.regla).toBe(
      'no_cancelable',
    );
  });

  it('el admin cancela con motivo y siempre devuelve todo, aunque falten menos de 5 horas', async () => {
    const ana = await reservaPagada('Lluvia', '2027-03-10', '20:00');
    prueba.reloj.fijo = new Date('2027-03-10T22:00:00Z');

    const { body: sinMotivo } = await cancelar(
      admin.token,
      ana.reserva.id,
    ).expect(422);
    expect(sinMotivo.regla).toBe('motivo_requerido');

    const { body } = await cancelar(admin.token, ana.reserva.id, {
      motivo: 'Mantenimiento de la cancha',
    }).expect(200);
    expect(body).toMatchObject({
      estado: 'cancelada',
      motivoCancelacion: 'Mantenimiento de la cancha',
      devolucion: { tipo: 'total', monto: ana.reserva.precioTotal },
    });

    // La dueña ve el motivo en su reserva.
    const { body: vista } = await http()
      .get(`/api/reservas/${ana.reserva.id}`)
      .set(como(ana.token))
      .expect(200);
    expect(vista.motivoCancelacion).toBe('Mantenimiento de la cancha');
  });

  it('nadie más cancela una reserva ajena', async () => {
    const ana = await reservaPagada('Ajena', '2027-03-13', '11:00');
    const otro = await prueba.crearUsuario('Otro');
    const coordinador = await prueba.crearUsuario('Coord', 'coordinador');

    await cancelar(otro.token, ana.reserva.id).expect(404);
    await cancelar(coordinador.token, ana.reserva.id).expect(404);
  });

  it('si la pasarela falla, el reembolso se reintenta con espera creciente', async () => {
    const ana = await reservaPagada('Caída', '2027-03-13', '12:00');
    await cancelar(ana.token, ana.reserva.id).expect(200);

    prueba.pasarela.reembolsosResponden = 503;
    await ejecutarReembolsos();
    expect(await reembolsosDe(ana.reserva.id)).toMatchObject([
      {
        estado: 'pendiente',
        intentos: 1,
        ultimo_error: 'La pasarela de pagos respondió con estado 503',
      },
    ]);

    // Antes de la espera (1 minuto) no se vuelve a intentar.
    prueba.pasarela.reembolsosResponden = 'aprobar';
    prueba.reloj.fijo = new Date(AHORA.getTime() + 30_000);
    await ejecutarReembolsos();
    expect(await reembolsosDe(ana.reserva.id)).toMatchObject([
      { estado: 'pendiente', intentos: 1 },
    ]);

    prueba.reloj.fijo = new Date(AHORA.getTime() + 61_000);
    await ejecutarReembolsos();
    expect(await reembolsosDe(ana.reserva.id)).toMatchObject([
      { estado: 'aprobado' },
    ]);
  });

  it('un reembolso en proceso en la pasarela se consulta hasta que termina', async () => {
    const ana = await reservaPagada('En proceso', '2027-03-13', '13:00');
    await cancelar(ana.token, ana.reserva.id).expect(200);

    prueba.pasarela.reembolsosResponden = 'pendiente';
    await ejecutarReembolsos();
    const { rows } = await prueba.pg.query<{
      id_transaccion_proveedor: string;
      referencia: string;
    }>(
      `select id_transaccion_proveedor, referencia from pagos
       where reserva_id = $1 and tipo = 'reembolso'`,
      [ana.reserva.id],
    );
    const idProveedor = rows[0].id_transaccion_proveedor;
    expect(idProveedor).toMatch(/^simr_/);

    prueba.pasarela.resolverReembolso(idProveedor, 'APPROVED');
    prueba.reloj.fijo = new Date(AHORA.getTime() + 61_000);
    await ejecutarReembolsos();

    expect(await reembolsosDe(ana.reserva.id)).toMatchObject([
      { estado: 'aprobado' },
    ]);
    // Se consultó, no se pidió un segundo reembolso.
    expect(
      prueba.pasarela.reembolsosRecibidos.filter(
        (r) => r.referencia === rows[0].referencia,
      ),
    ).toHaveLength(1);
  });

  it('un reembolso rechazado queda para el admin, que lo puede reintentar', async () => {
    const ana = await reservaPagada('Rechazado', '2027-03-13', '14:00');
    await cancelar(ana.token, ana.reserva.id).expect(200);

    prueba.pasarela.reembolsosResponden = 'rechazar';
    await ejecutarReembolsos();
    const [reembolso] = await reembolsosDe(ana.reserva.id);
    expect(reembolso.estado).toBe('rechazado');

    const { body: lista } = await http()
      .get('/api/pagos/reembolsos?estado=rechazado')
      .set(como(admin.token))
      .expect(200);
    expect(lista).toContainEqual(
      expect.objectContaining({
        id: reembolso.id,
        reservaId: ana.reserva.id,
        motivo: 'cancelada_por_cliente',
        ultimoError: 'La pasarela respondió DECLINED',
      }),
    );
    await http().get('/api/pagos/reembolsos').set(como(ana.token)).expect(403);

    await http()
      .post(`/api/pagos/reembolsos/${reembolso.id}/reintentar`)
      .set(como(admin.token))
      .expect(200);
    prueba.pasarela.reembolsosResponden = 'aprobar';
    await ejecutarReembolsos();
    expect(await reembolsosDe(ana.reserva.id)).toMatchObject([
      { estado: 'aprobado' },
    ]);

    // Solo se reintenta un rechazado.
    await http()
      .post(`/api/pagos/reembolsos/${reembolso.id}/reintentar`)
      .set(como(admin.token))
      .expect(409);
  });

  it('un pago tardío cuyo turno tomó otro queda en la cola de reembolsos', async () => {
    const ana = await prueba.crearUsuario('Tardía');
    const reserva = await reservar(ana.token, '2027-03-12', '20:00');
    const { body: pago } = await http()
      .post('/api/pagos')
      .set(como(ana.token))
      .set('Idempotency-Key', randomUUID())
      .send({ reservaId: reserva.id })
      .expect(201);
    prueba.reloj.fijo = new Date('2027-03-12T23:30:00Z');
    const beto = await prueba.crearUsuario('Ganó el turno');
    await reservar(beto.token, '2027-03-12', '20:00');

    await http()
      .post(`/api/pagos/${pago.pagoId}/simular`)
      .set(como(ana.token))
      .send({ resultado: 'aprobado' })
      .expect(200);

    expect(await reembolsosDe(reserva.id)).toMatchObject([
      { estado: 'pendiente', monto: reserva.precioTotal },
    ]);
    await ejecutarReembolsos();
    expect(await reembolsosDe(reserva.id)).toMatchObject([
      { estado: 'aprobado' },
    ]);
  });
});
