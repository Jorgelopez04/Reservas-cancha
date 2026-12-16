import { randomUUID } from 'node:crypto';
import { MailProviderError } from '@nestjs/mail';
import { OutboxDeadLetters, OutboxRelay } from '@nestjs/outbox';
import { TIPOS_DE_EVENTO } from '../src/comun/avisos/contrato.js';
import { TareasDeudas } from '../src/modulos/deudas/tareas-deudas.js';
import { Recordatorios } from '../src/modulos/notificaciones/recordatorios.js';
import { ReembolsosService } from '../src/modulos/pagos/reembolsos.service.js';
import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 10: correos al cliente por el outbox. Desde el paso 23 los envía el
 * servicio de notificaciones: las transacciones del monolito dejan el
 * evento, `enviarAvisos()` lo lleva al servicio como webhook firmado y
 * `entregarCorreos()` hace todo el camino hasta el buzón en memoria. Reloj fijo el miércoles 10 de marzo de 2027 a las 10:00
 * (Bogotá); cada prueba usa un cliente nuevo y filtra su buzón por correo.
 */
const AHORA = new Date('2027-03-10T15:00:00Z');
const MINUTO = 60_000;
const HORA = 60 * MINUTO;
const como = (token: string) => ({ Authorization: `Bearer ${token}` });

interface Reserva {
  id: string;
  inicio: string;
  fin: string;
  precioTotal: number;
  pagoVenceEn: string;
}

describe('Correos (e2e)', () => {
  let prueba: AppDePrueba;
  let cancha: string;
  let admin: { id: string; token: string };
  let coordinador: { id: string; token: string };
  const http = () => prueba.http();
  const buzon = (email: string) => prueba.correos.filter({ to: email });
  const asuntos = (email: string) => buzon(email).map((c) => c.subject);

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    prueba.festivos.porAnio.set(2027, [
      { fecha: '2027-03-22', nombre: 'Día de San José' },
    ]);
    const { rows } = await prueba.pg.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select (select id from sedes limit 1), id, 'F5 - Correos'
       from tipos_recurso where codigo = 'futbol_5' returning id`,
    );
    cancha = rows[0].id;
    admin = await prueba.crearUsuario('Admin', 'admin');
    coordinador = await prueba.crearUsuario('Coordinadora', 'coordinador');
  });

  beforeEach(async () => {
    prueba.reloj.fijo = AHORA;
    prueba.pasarela.reembolsosResponden = 'aprobar';
    await prueba.entregarCorreos();
    prueba.correos.clear();
  });

  afterAll(() => prueba.cerrar());

  async function reservar(token: string, fecha: string, hora: string) {
    const { body } = await http()
      .post('/api/reservas')
      .set(como(token))
      .send({ recursoId: cancha, fecha, hora, horas: 1 })
      .expect(201);
    return body as Reserva;
  }

  async function pagar(token: string, reservaId: string) {
    const { body: pago } = await http()
      .post('/api/pagos')
      .set(como(token))
      .set('Idempotency-Key', randomUUID())
      .send({ reservaId })
      .expect(201);
    const aprobar = () =>
      http()
        .post(`/api/pagos/${pago.pagoId}/simular`)
        .set(como(token))
        .send({ resultado: 'aprobado' })
        .expect(200);
    await aprobar();
    return { pagoId: pago.pagoId as string, aprobar };
  }

  async function reservaPagada(nombre: string, fecha: string, hora: string) {
    prueba.reloj.fijo = AHORA;
    const cliente = await prueba.crearUsuario(nombre);
    const reserva = await reservar(cliente.token, fecha, hora);
    const pago = await pagar(cliente.token, reserva.id);
    return { ...cliente, reserva, pago };
  }

  /** Reserva pagada, turno jugado, daño reportado y valorado: nace la deuda. */
  async function deudaPorDano(nombre: string, hora: string, valor = 100_000) {
    const cliente = await reservaPagada(nombre, '2027-03-11', hora);
    prueba.reloj.fijo = new Date(
      new Date(cliente.reserva.fin).getTime() + 10 * MINUTO,
    );
    const { body: reporte } = await http()
      .post('/api/danos')
      .set(como(coordinador.token))
      .send({ reservaId: cliente.reserva.id, descripcion: 'Red del arco rota' })
      .expect(201);
    const { body } = await http()
      .post(`/api/danos/${reporte.id}/valorar`)
      .set(como(admin.token))
      .send({ valor })
      .expect(200);
    return { ...cliente, deudaId: body.deudaId as string };
  }

  /** Lo que espera en el outbox del servicio, en el orden en que llegó. */
  const mensajesEnOutbox = async (clave: string) =>
    (
      await prueba.pg.query<{ topic: string }>(
        `select topic from notificaciones_outbox.messages
         where key = $1 order by seq`,
        [clave],
      )
    ).rows.map((m) => m.topic);

  // -------------------------------------------------------------
  it('el pago aprobado envía la confirmación una sola vez, con los datos del turno', async () => {
    const ana = await reservaPagada('Ana', '2027-03-13', '08:00');

    // Mientras los avisos no se entregan, el correo no sale.
    expect(buzon(ana.email)).toEqual([]);
    // Los eventos llegan al servicio con los datos: no lee la reserva.
    await prueba.enviarAvisos();
    expect(buzon(ana.email)).toEqual([]);
    expect(await mensajesEnOutbox(ana.reserva.id)).toEqual([
      'reserva.creada',
      'reserva.confirmada',
    ]);

    await prueba.entregarCorreos();
    const [correo] = buzon(ana.email);
    expect(correo.subject).toBe('Tu reserva está confirmada');
    expect(correo.to).toEqual([{ name: 'Ana', address: ana.email }]);
    expect(correo.html).toContain('F5 - Correos');
    expect(correo.html).toContain('Hola, Ana.');
    expect(correo.text).toContain('sábado, 13 de marzo de 2027');

    // El mismo evento otra vez (Wompi reintenta) no encola otro correo.
    await ana.pago.aprobar();
    await prueba.entregarCorreos();
    expect(asuntos(ana.email)).toEqual(['Tu reserva está confirmada']);
  });

  it('un pago aprobado que no confirma la reserva no envía confirmación', async () => {
    const beto = await prueba.crearUsuario('Beto');
    const reserva = await reservar(beto.token, '2027-03-13', '09:00');
    const { body: pago } = await http()
      .post('/api/pagos')
      .set(como(beto.token))
      .set('Idempotency-Key', randomUUID())
      .send({ reservaId: reserva.id })
      .expect(201);
    // La aprobación llega cuando el turno ya empezó: se reembolsa.
    prueba.reloj.fijo = new Date(new Date(reserva.inicio).getTime() + MINUTO);
    await http()
      .post(`/api/pagos/${pago.pagoId}/simular`)
      .set(como(beto.token))
      .send({ resultado: 'aprobado' })
      .expect(200);

    await prueba.entregarCorreos();
    expect(asuntos(beto.email)).toEqual([]);

    await prueba.app.get(ReembolsosService).ejecutarPendientes();
    await prueba.entregarCorreos();
    expect(asuntos(beto.email)).toEqual(['Reembolso hecho']);
  });

  it('cancelar con devolución avisa el monto, y después el reembolso hecho', async () => {
    const caro = await reservaPagada('Caro', '2027-03-13', '10:00');
    await prueba.entregarCorreos();
    prueba.correos.clear();

    await http()
      .post(`/api/reservas/${caro.reserva.id}/cancelar`)
      .set(como(caro.token))
      .send({})
      .expect(200);
    await prueba.entregarCorreos();
    const [cancelacion] = buzon(caro.email);
    expect(cancelacion.subject).toBe('Tu reserva fue cancelada');
    expect(cancelacion.text).toContain('Te devolveremos $');
    expect(cancelacion.text).not.toContain('administrador');

    await prueba.app.get(ReembolsosService).ejecutarPendientes();
    await prueba.entregarCorreos();
    expect(asuntos(caro.email)).toEqual([
      'Tu reserva fue cancelada',
      'Reembolso hecho',
    ]);
  });

  it('la cancelación del admin lleva su motivo, sale después de la confirmación pendiente y el reembolso rechazado avisa', async () => {
    const dani = await reservaPagada('Dani', '2027-03-13', '11:00');
    prueba.pasarela.reembolsosResponden = 'rechazar';
    // La confirmación aún no salió cuando se cancela. Sale igual, y antes
    // que la cancelación: consistencia eventual, cada correo cuenta lo que
    // pasó en su momento.
    await http()
      .post(`/api/reservas/${dani.reserva.id}/cancelar`)
      .set(como(admin.token))
      .send({ motivo: 'Mantenimiento de la grama' })
      .expect(200);
    await prueba.app.get(ReembolsosService).ejecutarPendientes();
    await prueba.entregarCorreos();

    // Los correos de una misma reserva salen en orden; el del reembolso
    // (otra clave) puede salir antes o después.
    expect(asuntos(dani.email).sort()).toEqual([
      'Tu reembolso tuvo un problema',
      'Tu reserva está confirmada',
      'Tu reserva fue cancelada',
    ]);
    expect(
      asuntos(dani.email).filter((asunto) => asunto.startsWith('Tu reserva')),
    ).toEqual(['Tu reserva está confirmada', 'Tu reserva fue cancelada']);
    const cancelada = prueba.correos.assertSent({
      to: dani.email,
      subject: 'Tu reserva fue cancelada',
    });
    expect(cancelada.text).toContain(
      'El administrador la canceló por este motivo: Mantenimiento de la grama',
    );
  });

  it('cancelar con menos de 5 horas avisa que no hay devolución', async () => {
    const eli = await reservaPagada('Eli', '2027-03-10', '18:00');
    prueba.reloj.fijo = new Date('2027-03-10T19:00:00Z');

    await http()
      .post(`/api/reservas/${eli.reserva.id}/cancelar`)
      .set(como(eli.token))
      .send({})
      .expect(200);
    await prueba.entregarCorreos();
    expect(buzon(eli.email).at(-1)?.text).toContain('no hay devolución');
  });

  // -------------------------------------------------------------
  describe('recordatorios', () => {
    const encolar = () => prueba.servicio.get(Recordatorios).encolar();

    it('pago que vence en 15 minutos: un solo recordatorio', async () => {
      const fer = await prueba.crearUsuario('Fer');
      const sinPagar = await reservar(fer.token, '2027-03-14', '08:00');
      // La agenda recibe "reserva creada", con los datos, y programa el
      // aviso. El relay borra del outbox lo que entrega.
      await prueba.enviarAvisos();
      expect(await mensajesEnOutbox(sinPagar.id)).toEqual(['reserva.creada']);
      await prueba.entregarCorreos();

      // 20 minutos antes de vencer todavía no toca.
      prueba.reloj.fijo = new Date(
        new Date(sinPagar.pagoVenceEn).getTime() - 20 * MINUTO,
      );
      await encolar();
      expect(await mensajesEnOutbox(sinPagar.id)).toEqual([]);

      prueba.reloj.fijo = new Date(
        new Date(sinPagar.pagoVenceEn).getTime() - 10 * MINUTO,
      );
      await encolar();
      await encolar();
      expect(await mensajesEnOutbox(sinPagar.id)).toEqual([
        'reserva.recordatorio_pago',
      ]);
      await prueba.entregarCorreos();
      expect(asuntos(fer.email)).toEqual([
        'Tu reserva vence pronto: falta el pago',
      ]);
    });

    it('pagar anula el recordatorio que no ha salido; el ya encolado sale', async () => {
      const gabi = await prueba.crearUsuario('Gabi');
      const pagaTemprano = await reservar(gabi.token, '2027-03-14', '09:00');
      const pagaTarde = await reservar(gabi.token, '2027-03-14', '10:00');
      await prueba.entregarCorreos();

      // Paga la primera antes de la hora del aviso: la agenda lo anula.
      await pagar(gabi.token, pagaTemprano.id);
      await prueba.entregarCorreos();
      prueba.reloj.fijo = new Date(
        new Date(pagaTemprano.pagoVenceEn).getTime() - 10 * MINUTO,
      );
      await encolar();
      expect(await mensajesEnOutbox(pagaTemprano.id)).toEqual([]);

      // La segunda la paga cuando el aviso ya está en el outbox: sale, y
      // después la confirmación (los mensajes de una reserva van en orden).
      prueba.reloj.fijo = new Date(
        new Date(pagaTarde.pagoVenceEn).getTime() - 10 * MINUTO,
      );
      await encolar();
      await pagar(gabi.token, pagaTarde.id);
      await prueba.enviarAvisos();
      expect(await mensajesEnOutbox(pagaTarde.id)).toEqual([
        'reserva.recordatorio_pago',
        'reserva.confirmada',
      ]);
      await prueba.entregarCorreos();
      // La primera, ya confirmada, también recibe el aviso de su turno, que
      // a esta hora empieza en menos de 2 horas. Ninguna recibe el aviso de
      // pago después de que la agenda supo del pago.
      expect(asuntos(gabi.email).sort()).toEqual([
        'Tu reserva está confirmada',
        'Tu reserva está confirmada',
        'Tu reserva vence pronto: falta el pago',
        'Tu turno empieza en 2 horas',
      ]);
    });

    it('turno que empieza en 2 horas: recordatorio solo para las confirmadas', async () => {
      const hugo = await reservaPagada('Hugo', '2027-03-15', '08:00');
      const inicio = new Date(hugo.reserva.inicio).getTime();
      // La agenda recibe "reserva confirmada" y programa el aviso.
      await prueba.entregarCorreos();

      prueba.reloj.fijo = new Date(inicio - 3 * HORA);
      await encolar();
      prueba.reloj.fijo = new Date(inicio - 90 * MINUTO);
      await encolar();
      await encolar();
      await prueba.entregarCorreos();

      expect(asuntos(hugo.email)).toEqual([
        'Tu reserva está confirmada',
        'Tu turno empieza en 2 horas',
      ]);
    });

    it('deuda: aviso al nacer, recordatorio 24 horas antes, correo de la multa y nada más al pagarla', async () => {
      const ivan = await deudaPorDano('Ivan', '13:00', 100_000);
      await prueba.entregarCorreos();
      // La confirmación de la reserva y el cobro tienen claves distintas:
      // pueden salir en cualquier orden.
      const deuda = prueba.correos.assertSent({
        to: ivan.email,
        subject: 'Tienes un cobro por un daño',
      });
      expect(deuda.text).toContain('Red del arco rota');
      expect(deuda.text).toMatch(/100\.000/);

      const venceEn =
        new Date(ivan.reserva.fin).getTime() + 10 * MINUTO + 72 * HORA;
      prueba.reloj.fijo = new Date(venceEn - 23 * HORA);
      await encolar();
      await encolar();
      await prueba.entregarCorreos();
      prueba.reloj.fijo = new Date(venceEn + MINUTO);
      await prueba.app.get(TareasDeudas).aplicarMultas();
      await prueba.entregarCorreos();

      expect(
        asuntos(ivan.email).filter((a) => a !== 'Tu reserva está confirmada'),
      ).toEqual([
        'Tienes un cobro por un daño',
        'Tu deuda vence en 24 horas',
        'Tu deuda venció: se sumó la multa',
      ]);
      expect(buzon(ivan.email).at(-1)!.text).toMatch(/120\.000/);

      // Pagarla anula su agenda y no envía otro correo.
      await http()
        .post(`/api/deudas/${ivan.deudaId}/pago-efectivo`)
        .set(como(admin.token))
        .expect(200);
      await prueba.entregarCorreos();
      expect(prueba.entregados).toContainEqual(
        expect.objectContaining({ tipo: 'deuda.pagada', estado: 204 }),
      );
      expect(buzon(ivan.email)).toHaveLength(4);
    });
  });

  // -------------------------------------------------------------
  describe('entrega', () => {
    it('un fallo pasajero de Resend se reintenta; uno permanente va a dead letters', async () => {
      const relay = prueba.servicio.get(OutboxRelay);

      const juli = await reservaPagada('Juli', '2027-03-16', '08:00');
      await prueba.enviarAvisos();
      prueba.correos.failNext(
        new MailProviderError({ provider: 'resend', status: 503 }),
      );
      expect(await relay.runOnce()).toMatchObject({ retried: 1 });
      expect(buzon(juli.email)).toEqual([]);

      // El reintento espera; el relay usa la hora real (Date.now).
      const ahoraReal = Date.now();
      const reloj = vi.spyOn(Date, 'now').mockReturnValue(ahoraReal + HORA);
      try {
        await prueba.entregarCorreos();
      } finally {
        reloj.mockRestore();
      }
      expect(asuntos(juli.email)).toEqual(['Tu reserva está confirmada']);

      const kike = await reservaPagada('Kike', '2027-03-16', '09:00');
      await prueba.enviarAvisos();
      prueba.correos.failNext(
        new MailProviderError({ provider: 'resend', status: 422 }),
      );
      expect(await relay.runOnce()).toMatchObject({ deadLettered: 1 });
      const [muerto] = await prueba.servicio
        .get(OutboxDeadLetters)
        .list({ key: kike.reserva.id });
      expect(muerto).toMatchObject({
        topic: 'reserva.confirmada',
        reason: 'rejected',
      });
      expect(buzon(kike.email)).toEqual([]);
    });

    it('lo que escribe el cliente se escapa en el HTML', async () => {
      const raro = await reservaPagada(
        '<img src=x onerror=alert(1)>',
        '2027-03-16',
        '10:00',
      );
      await prueba.entregarCorreos();
      const [correo] = buzon(raro.email);
      expect(correo.html).not.toContain('<img');
      expect(correo.html).toContain('&lt;img src=x onerror=alert(1)&gt;');
    });
  });

  // Prueba de contrato del lado del monolito: los flujos de arriba publican
  // cada tipo de evento, y el servicio los aceptó todos con su esquema.
  // (`cerrar` además falla si el servicio rechazó alguno.)
  it('cada tipo de evento del contrato llegó al servicio y lo cumplió', () => {
    const aceptados = new Set(
      prueba.entregados.filter((e) => e.estado === 204).map((e) => e.tipo),
    );
    expect(TIPOS_DE_EVENTO.filter((tipo) => !aceptados.has(tipo))).toEqual([]);
  });
});
