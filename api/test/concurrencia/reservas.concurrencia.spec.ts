import type { INestApplication } from '@nestjs/common';
import { getDrizzleToken } from '@nestjs/drizzle';
import { InMemoryMailTransport, MailTransport } from '@nestjs/mail';
import { STORAGE_MODULE_OPTIONS } from '@nestjs/storage';
import { Test } from '@nestjs/testing';
import { sql } from 'drizzle-orm';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { DISCO_EVIDENCIAS } from '../../src/config/almacenamiento.js';
import { configurarApp } from '../../src/configurar-app.js';
import type { BaseDeDatos } from '../../src/database/base-de-datos.js';
import { VERIFICADOR_TOKENS } from '../../src/modulos/auth/verificador-tokens.js';
import { FUENTE_FESTIVOS } from '../../src/modulos/festivos/fuente-festivos.js';
import { Recordatorios } from '../../src/modulos/notificaciones/recordatorios.js';
import { PASARELA_DE_PAGOS } from '../../src/modulos/pagos/pasarela.js';
import { NotificacionesAppModule } from '../../src/servicio-notificaciones/notificaciones-app.module.js';
import type { PasarelaSimulada } from '../../src/modulos/pagos/pasarela-simulada.js';
import { ReembolsosService } from '../../src/modulos/pagos/reembolsos.service.js';
import { fechaLocal, sumarDias } from '../../src/nucleo/dominio/tiempo.js';
import {
  crearAlmacenDePrueba,
  FuenteFestivosFalsa,
} from '../soporte/app-de-prueba.js';
import { crearEmisorDeTokens } from '../soporte/tokens-de-prueba.js';

/**
 * Concurrencia real: muchas peticiones al mismo tiempo contra PostgreSQL en
 * Supabase (proyecto `reservas-test`). Cada corrida crea sus propios
 * usuarios y canchas, y los borra al terminar.
 */
describe('Concurrencia de reservas, pagos, cancelaciones y deudas (Supabase)', () => {
  let app: INestApplication<App>;
  let servicio: INestApplication;
  let db: BaseDeDatos;
  let firmar: Awaited<ReturnType<typeof crearEmisorDeTokens>>['firmar'];
  const usuarios: string[] = [];
  const canchas: string[] = [];
  const marca = crypto.randomUUID().slice(0, 8);
  // Los mensajes de los outbox de esta corrida se borran al terminar.
  const inicioCorrida = Date.now();
  // Un día de la próxima semana, entre semana o no da igual.
  const fecha = sumarDias(fechaLocal(new Date(), 'America/Bogota'), 7);

  beforeAll(async () => {
    const emisor = await crearEmisorDeTokens();
    firmar = emisor.firmar;
    const festivos = new FuenteFestivosFalsa();
    const anio = Number(fecha.slice(0, 4));
    festivos.porAnio.set(anio, [{ fecha: `${anio}-12-25`, nombre: 'Navidad' }]);

    const modulo = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(VERIFICADOR_TOKENS)
      .useValue(emisor.verificador)
      .overrideProvider(FUENTE_FESTIVOS)
      .useValue(festivos)
      .overrideProvider(STORAGE_MODULE_OPTIONS)
      .useValue({
        default: DISCO_EVIDENCIAS,
        disks: { [DISCO_EVIDENCIAS]: crearAlmacenDePrueba() },
      })
      // Nunca se envía un correo real (el relay además está apagado).
      .overrideProvider(MailTransport)
      .useValue(new InMemoryMailTransport())
      .compile();
    app = modulo.createNestApplication();
    configurarApp(app);
    await app.listen(0);
    db = app.get(getDrizzleToken());

    // El servicio de notificaciones, para sus recordatorios. Con la misma
    // base; nunca envía un correo real.
    const delServicio = await Test.createTestingModule({
      imports: [NotificacionesAppModule],
    })
      .overrideProvider(MailTransport)
      .useValue(new InMemoryMailTransport())
      .compile();
    servicio = delServicio.createNestApplication();
    await servicio.init();
  });

  afterAll(async () => {
    if (db) {
      await db.execute(sql`
        delete from nest_outbox.messages where created_at >= ${inicioCorrida}`);
      await db.execute(sql`
        delete from notificaciones_outbox.messages
        where created_at >= ${inicioCorrida}`);
      await db.execute(sql`
        delete from notificaciones_recordatorios
        where creado_en >= ${new Date(inicioCorrida)}`);
      if (canchas.length > 0) {
        // Daños y deudas (paso 9): pagos, deudas y reportes antes que las
        // reservas; las fotos se borran en cascada con su reporte.
        const reportes = sql`(select d.id from reportes_dano d
          join reservas r on r.id = d.reserva_id where r.recurso_id in ${canchas})`;
        await db.execute(sql`
          delete from pagos where tipo = 'reembolso' and deuda_id in
            (select id from deudas where reporte_dano_id in ${reportes})`);
        await db.execute(sql`
          delete from pagos where deuda_id in
            (select id from deudas where reporte_dano_id in ${reportes})`);
        await db.execute(
          sql`delete from deudas where reporte_dano_id in ${reportes}`,
        );
        await db.execute(
          sql`delete from reportes_dano where id in ${reportes}`,
        );
        // Primero los reembolsos: apuntan a sus cobros.
        await db.execute(sql`
          delete from pagos where tipo = 'reembolso' and reserva_id in
            (select id from reservas where recurso_id in ${canchas})`);
        await db.execute(sql`
          delete from pagos where reserva_id in
            (select id from reservas where recurso_id in ${canchas})`);
        await db.execute(
          sql`delete from reservas where recurso_id in ${canchas}`,
        );
        await db.execute(sql`delete from recursos where id in ${canchas}`);
      }
      if (usuarios.length > 0) {
        await db.execute(
          sql`delete from reservas where cliente_id in ${usuarios}`,
        );
        await db.execute(sql`delete from auth.users where id in ${usuarios}`);
        // Las claves de idempotencia llevan el id del usuario como prefijo.
        await db.execute(sql`
          delete from idempotency_keys
          where key like any (array[${sql.join(
            usuarios.map((id) => sql`${`%${id}%`}`),
            sql`, `,
          )}])`);
      }
    }
    await app?.close();
    await servicio?.close();
  });

  async function crearCliente(i: number) {
    const id = crypto.randomUUID();
    await db.execute(sql`
      insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, created_at, updated_at)
      values ('00000000-0000-0000-0000-000000000000', ${id}, 'authenticated', 'authenticated',
              ${`concurrencia-${marca}-${i}@prueba.co`}, ${JSON.stringify({ nombre: `Cliente ${i}` })}::jsonb,
              now(), now())`);
    usuarios.push(id);
    return { id, token: await firmar(id) };
  }

  async function crearCancha(nombre: string) {
    const resultado = await db.execute<{ id: string }>(sql`
      insert into recursos (sede_id, tipo_recurso_id, nombre)
      select (select id from sedes where activa order by creado_en limit 1), id, ${`${nombre} ${marca}`}
      from tipos_recurso where codigo = 'futbol_5'
      returning id`);
    const id = resultado.rows[0].id;
    canchas.push(id);
    return id;
  }

  const reservar = (token: string, cuerpo: object) =>
    request(app.getHttpServer())
      .post('/api/reservas')
      .set('Authorization', `Bearer ${token}`)
      .send(cuerpo);

  it('20 clientes piden el mismo turno a la vez: solo uno lo consigue', async () => {
    const cancha = await crearCancha('Carrera');
    const clientes = await Promise.all(
      Array.from({ length: 20 }, (_, i) => crearCliente(i)),
    );

    const respuestas = await Promise.all(
      clientes.map((c) =>
        reservar(c.token, {
          recursoId: cancha,
          fecha,
          hora: '18:00',
          horas: 2,
        }),
      ),
    );

    const estados = respuestas.map((r) => r.status);
    const detalle = JSON.stringify(
      respuestas.map((r) => [r.status, r.body?.message]),
    );
    expect(
      estados.filter((s) => s === 201),
      detalle,
    ).toHaveLength(1);
    expect(
      estados.filter((s) => s === 409),
      detalle,
    ).toHaveLength(19);

    const filas = await db.execute<{ total: number }>(sql`
      select count(*)::int as total from reservas
      where recurso_id = ${cancha} and estado = 'pendiente_pago'`);
    expect(filas.rows[0].total).toBe(1);
  });

  it('turnos que se cruzan parcialmente también compiten', async () => {
    const cancha = await crearCancha('Cruce');
    const clientes = await Promise.all(
      Array.from({ length: 6 }, (_, i) => crearCliente(100 + i)),
    );
    // 18–20, 19–21 y 19–20 se cruzan todos entre sí; cada pedido va dos veces.
    const pedidos = [
      { hora: '18:00', horas: 2 },
      { hora: '19:00', horas: 2 },
      { hora: '19:00', horas: 1 },
    ];

    const respuestas = await Promise.all(
      clientes.map((c, i) =>
        reservar(c.token, {
          recursoId: cancha,
          fecha,
          ...pedidos[i % pedidos.length],
        }),
      ),
    );

    expect(respuestas.filter((r) => r.status === 201)).toHaveLength(1);
    const solapes = await db.execute<{ total: number }>(sql`
      select count(*)::int as total
      from reservas a join reservas b
        on a.recurso_id = b.recurso_id and a.id < b.id
       and tstzrange(a.inicio, a.fin, '[)') && tstzrange(b.inicio, b.fin, '[)')
      where a.recurso_id = ${cancha}
        and a.estado = 'pendiente_pago' and b.estado = 'pendiente_pago'`);
    expect(solapes.rows[0].total).toBe(0);
  });

  it('un cliente que pide 5 turnos a la vez no pasa de 2 sin pagar', async () => {
    const cancha = await crearCancha('Acaparador');
    const cliente = await crearCliente(200);

    const respuestas = await Promise.all(
      ['08:00', '09:00', '10:00', '11:00', '12:00'].map((hora) =>
        reservar(cliente.token, { recursoId: cancha, fecha, hora, horas: 1 }),
      ),
    );

    const estados = respuestas.map((r) => r.status);
    expect(estados.filter((s) => s === 201)).toHaveLength(2);
    expect(estados.filter((s) => s === 422)).toHaveLength(3);
  });

  it('desactivar una cancha mientras llegan reservas no deja reservas en una cancha inactiva', async () => {
    const cancha = await crearCancha('Desactivar');
    const admin = await crearCliente(300);
    await db.execute(
      sql`update perfiles set rol = 'admin' where id = ${admin.id}`,
    );
    const clientes = await Promise.all(
      Array.from({ length: 8 }, (_, i) => crearCliente(400 + i)),
    );
    const horas = [
      '06:00',
      '07:00',
      '08:00',
      '09:00',
      '10:00',
      '11:00',
      '12:00',
      '13:00',
    ];

    await Promise.all([
      ...clientes.map((c, i) =>
        reservar(c.token, {
          recursoId: cancha,
          fecha,
          hora: horas[i],
          horas: 1,
        }),
      ),
      request(app.getHttpServer())
        .post(`/api/recursos/${cancha}/desactivar`)
        .set('Authorization', `Bearer ${admin.token}`),
    ]);

    const estado = await db.execute<{ activo: boolean; vigentes: number }>(sql`
      select r.activo,
             (select count(*)::int from reservas
               where recurso_id = r.id and estado = 'pendiente_pago') as vigentes
      from recursos r where r.id = ${cancha}`);
    const { activo, vigentes } = estado.rows[0];
    // O se desactivó sin reservas, o quedó activa (con las que entraron primero).
    expect(activo === false && vigentes > 0).toBe(false);
  });

  // -------------------------------------------------------------
  // Pagos (paso 7), con la pasarela simulada
  // -------------------------------------------------------------
  const http = () => request(app.getHttpServer());

  async function reservaPendiente(
    nombre: string,
    cliente: number,
    hora: string,
  ) {
    const cancha = await crearCancha(nombre);
    const { id, token } = await crearCliente(cliente);
    const { body, status } = await reservar(token, {
      recursoId: cancha,
      fecha,
      hora,
      horas: 1,
    });
    expect(status).toBe(201);
    return { cancha, clienteId: id, token, reservaId: body.id as string };
  }

  const iniciarPago = (token: string, reservaId: string, clave: string) =>
    http()
      .post('/api/pagos')
      .set('Authorization', `Bearer ${token}`)
      .set('Idempotency-Key', clave)
      .send({ reservaId });

  const contarPagos = async (reservaId: string) =>
    (
      await db.execute<{ total: number }>(sql`
        select count(*)::int as total from pagos where reserva_id = ${reservaId}`)
    ).rows[0].total;

  it('10 doble clics con la misma clave de idempotencia: un solo cobro', async () => {
    const { token, reservaId } = await reservaPendiente(
      'Doble clic',
      500,
      '08:00',
    );
    const clave = crypto.randomUUID();

    const respuestas = await Promise.all(
      Array.from({ length: 10 }, () => iniciarPago(token, reservaId, clave)),
    );

    // La primera corre; las demás esperan con 409 (en curso) o reciben la
    // misma respuesta repetida.
    const detalle = JSON.stringify(respuestas.map((r) => [r.status, r.body]));
    for (const r of respuestas) expect([201, 409], detalle).toContain(r.status);
    const exitosas = respuestas.filter((r) => r.status === 201);
    expect(exitosas.length, detalle).toBeGreaterThanOrEqual(1);
    expect(new Set(exitosas.map((r) => r.body.pagoId)).size).toBe(1);
    expect(await contarPagos(reservaId)).toBe(1);
  });

  it('10 aperturas del pago con claves distintas reutilizan el mismo cobro', async () => {
    const { token, reservaId } = await reservaPendiente(
      'Reintentos',
      501,
      '09:00',
    );

    const respuestas = await Promise.all(
      Array.from({ length: 10 }, () =>
        iniciarPago(token, reservaId, crypto.randomUUID()),
      ),
    );

    const detalle = JSON.stringify(respuestas.map((r) => [r.status, r.body]));
    expect(
      respuestas.every((r) => r.status === 201),
      detalle,
    ).toBe(true);
    expect(new Set(respuestas.map((r) => r.body.pagoId)).size).toBe(1);
    expect(await contarPagos(reservaId)).toBe(1);
  });

  it('el mismo pago aprobado 10 veces a la vez confirma la reserva una sola vez', async () => {
    const { token, reservaId } = await reservaPendiente(
      'Webhooks',
      502,
      '10:00',
    );
    const { body: pago } = await iniciarPago(
      token,
      reservaId,
      crypto.randomUUID(),
    );

    // Como si el webhook (con sus reintentos) y la verificación llegaran juntos.
    const respuestas = await Promise.all(
      Array.from({ length: 10 }, () =>
        http()
          .post(`/api/pagos/${pago.pagoId}/simular`)
          .set('Authorization', `Bearer ${token}`)
          .send({ resultado: 'aprobado' }),
      ),
    );

    const detalle = JSON.stringify(respuestas.map((r) => [r.status, r.body]));
    for (const r of respuestas) {
      expect(r.status, detalle).toBe(200);
      expect(r.body).toMatchObject({
        estado: 'aprobado',
        requiereReembolso: false,
        reserva: { estado: 'confirmada' },
      });
    }
    expect(await contarPagos(reservaId)).toBe(1);
    expect(await mensajes(reservaId, 'reserva.confirmada')).toBe(1);
  });

  it('un pago tardío y una reserva nueva del mismo turno: nunca ganan los dos', async () => {
    for (const [i, hora] of ['11:00', '12:00', '13:00'].entries()) {
      const ana = await reservaPendiente(`Tardío ${i}`, 510 + i, hora);
      const { body: pago } = await iniciarPago(
        ana.token,
        ana.reservaId,
        crypto.randomUUID(),
      );
      // Vence el plazo de Ana sin que la tarea programada la haya marcado.
      await db.execute(sql`
        update reservas set pago_vence_en = now() - interval '1 minute'
        where id = ${ana.reservaId}`);
      const beto = await crearCliente(520 + i);

      const [deBeto, aprobacion] = await Promise.all([
        reservar(beto.token, { recursoId: ana.cancha, fecha, hora, horas: 1 }),
        http()
          .post(`/api/pagos/${pago.pagoId}/simular`)
          .set('Authorization', `Bearer ${ana.token}`)
          .send({ resultado: 'aprobado' }),
      ]);

      const detalle = JSON.stringify([
        [deBeto.status, deBeto.body],
        [aprobacion.status, aprobacion.body],
      ]);
      expect(aprobacion.status, detalle).toBe(200);
      if (deBeto.status === 201) {
        // Beto tomó el turno: el pago de Ana queda por reembolsar.
        expect(aprobacion.body, detalle).toMatchObject({
          requiereReembolso: true,
          motivoReembolso: 'turno_ocupado',
        });
      } else {
        // El pago llegó primero: Ana conserva su turno y Beto recibe 409.
        expect(deBeto.status, detalle).toBe(409);
        expect(aprobacion.body.reserva.estado, detalle).toBe('confirmada');
      }

      const ocupan = await db.execute<{ total: number }>(sql`
        select count(*)::int as total from reservas
        where recurso_id = ${ana.cancha}
          and estado in ('pendiente_pago', 'confirmada')`);
      expect(ocupan.rows[0].total, detalle).toBe(1);
    }
  });

  // -------------------------------------------------------------
  // Cancelaciones y reembolsos (paso 8)
  // -------------------------------------------------------------
  const simularPago = (token: string, pagoId: string) =>
    http()
      .post(`/api/pagos/${pagoId}/simular`)
      .set('Authorization', `Bearer ${token}`)
      .send({ resultado: 'aprobado' });

  const cancelar = (token: string, reservaId: string) =>
    http()
      .post(`/api/reservas/${reservaId}/cancelar`)
      .set('Authorization', `Bearer ${token}`)
      .send({});

  async function reservaPagada(nombre: string, cliente: number, hora: string) {
    const datos = await reservaPendiente(nombre, cliente, hora);
    const { body: pago } = await iniciarPago(
      datos.token,
      datos.reservaId,
      crypto.randomUUID(),
    );
    expect((await simularPago(datos.token, pago.pagoId)).status).toBe(200);
    return { ...datos, pagoId: pago.pagoId as string };
  }

  /**
   * Eventos para notificaciones de esa reserva o deuda y de ese tema. El
   * monolito los guarda en su outbox como mensajes de @nestjs/webhooks: el
   * tipo va en el mensaje y los datos en el cuerpo que se firma.
   */
  const mensajes = async (clave: string, tema: string) =>
    (
      await db.execute<{ total: number }>(sql`
        select count(*)::int as total from nest_outbox.messages m,
          lateral (select (m.payload->>'body')::jsonb->'data' as datos) d
        where m.topic = 'nestjs.webhooks.message'
          and m.payload->>'type' = ${tema}
          and coalesce(d.datos->>'reservaId', d.datos->>'deudaId') = ${clave}`)
    ).rows[0].total;

  /** Mensajes del outbox del servicio con esa clave y ese tema. */
  const mensajesDelServicio = async (clave: string, tema: string) =>
    (
      await db.execute<{ total: number }>(sql`
        select count(*)::int as total from notificaciones_outbox.messages
        where key = ${clave} and topic = ${tema}`)
    ).rows[0].total;

  const reembolsosDe = async (reservaId: string) =>
    (
      await db.execute<{ referencia: string; estado: string }>(sql`
        select referencia, estado from pagos
        where reserva_id = ${reservaId} and tipo = 'reembolso'`)
    ).rows;

  it('5 cancelaciones simultáneas de la misma reserva: un solo reembolso', async () => {
    const { token, reservaId } = await reservaPagada('Cancela', 600, '14:00');

    const respuestas = await Promise.all(
      Array.from({ length: 5 }, () => cancelar(token, reservaId)),
    );

    const detalle = JSON.stringify(respuestas.map((r) => [r.status, r.body]));
    const estados = respuestas.map((r) => r.status);
    expect(
      estados.filter((e) => e === 200),
      detalle,
    ).toHaveLength(1);
    expect(
      estados.filter((e) => e === 422),
      detalle,
    ).toHaveLength(4);
    expect(await reembolsosDe(reservaId)).toHaveLength(1);
    expect(await mensajes(reservaId, 'reserva.cancelada')).toBe(1);
  });

  it('cancelar mientras llega la aprobación del pago: la reserva queda cancelada y se reembolsa una vez', async () => {
    for (const [i, hora] of ['15:00', '16:00', '17:00'].entries()) {
      const { token, reservaId } = await reservaPendiente(
        `Cancela y paga ${i}`,
        610 + i,
        hora,
      );
      const { body: pago } = await iniciarPago(
        token,
        reservaId,
        crypto.randomUUID(),
      );

      const [cancelacion, aprobacion] = await Promise.all([
        cancelar(token, reservaId),
        simularPago(token, pago.pagoId),
      ]);

      const detalle = JSON.stringify([
        [cancelacion.status, cancelacion.body],
        [aprobacion.status, aprobacion.body],
      ]);
      expect(cancelacion.status, detalle).toBe(200);
      expect(aprobacion.status, detalle).toBe(200);
      expect(aprobacion.body.estado, detalle).toBe('aprobado');
      const estado = await db.execute<{ estado: string }>(sql`
        select estado from reservas where id = ${reservaId}`);
      expect(estado.rows[0].estado, detalle).toBe('cancelada');
      // Pagó antes o después de cancelar: en ambos casos se le devuelve una vez.
      expect(await reembolsosDe(reservaId), detalle).toHaveLength(1);
    }
  });

  it('tres pasadas de la tarea a la vez envían cada reembolso una sola vez', async () => {
    const reservas = await Promise.all(
      ['06:00', '07:00', '18:00', '19:00', '20:00', '21:00'].map((hora, i) =>
        reservaPagada(`Tarea ${i}`, 620 + i, hora),
      ),
    );
    for (const r of reservas) {
      expect((await cancelar(r.token, r.reservaId)).status).toBe(200);
    }
    const referencias = (
      await Promise.all(reservas.map((r) => reembolsosDe(r.reservaId)))
    )
      .flat()
      .map((r) => r.referencia);
    expect(referencias).toHaveLength(6);

    const servicio = app.get(ReembolsosService);
    await Promise.all([
      servicio.ejecutarPendientes(),
      servicio.ejecutarPendientes(),
      servicio.ejecutarPendientes(),
    ]);

    const pasarela = app.get<PasarelaSimulada>(PASARELA_DE_PAGOS);
    for (const referencia of referencias) {
      expect(
        pasarela.reembolsosRecibidos.filter((r) => r.referencia === referencia),
        referencia,
      ).toHaveLength(1);
    }
    const estados = (
      await Promise.all(reservas.map((r) => reembolsosDe(r.reservaId)))
    ).flat();
    expect(estados.every((r) => r.estado === 'aprobado')).toBe(true);
  });

  // -------------------------------------------------------------
  // Daños y deudas (paso 9)
  // -------------------------------------------------------------
  async function conRol(i: number, rol: 'coordinador' | 'admin') {
    const usuario = await crearCliente(i);
    await db.execute(
      sql`update perfiles set rol = ${rol} where id = ${usuario.id}`,
    );
    return usuario;
  }

  /**
   * Un turno que terminó hace una hora, en el que el cliente llegó, y un
   * reporte de daño sobre él. Se inserta directo: la API no reserva en el
   * pasado.
   */
  async function reporteDeDano(nombre: string, cliente: number) {
    const cancha = await crearCancha(nombre);
    const duena = await crearCliente(cliente);
    const coordinador = await conRol(cliente + 1, 'coordinador');
    const admin = await conRol(cliente + 2, 'admin');
    const reserva = await db.execute<{ id: string }>(sql`
      insert into reservas (cliente_id, recurso_id, inicio, fin, estado, precio_recurso, asistencia_marcada_en)
      values (${duena.id}, ${cancha}, now() - interval '2 hours', now() - interval '1 hour',
              'asistio', 100000, now() - interval '1 hour')
      returning id`);
    const { body, status } = await http()
      .post('/api/danos')
      .set('Authorization', `Bearer ${coordinador.token}`)
      .send({
        reservaId: reserva.rows[0].id,
        descripcion: 'Malla del arco rota',
      });
    expect(status, JSON.stringify(body)).toBe(201);
    return { duena, coordinador, admin, reporteId: body.id as string };
  }

  it('dos admins valoran el mismo daño a la vez: una sola deuda', async () => {
    const { admin, reporteId } = await reporteDeDano('Valorar', 700);

    const respuestas = await Promise.all(
      [120_000, 90_000].map((valor) =>
        http()
          .post(`/api/danos/${reporteId}/valorar`)
          .set('Authorization', `Bearer ${admin.token}`)
          .send({ valor }),
      ),
    );

    const detalle = JSON.stringify(respuestas.map((r) => [r.status, r.body]));
    expect(
      respuestas.map((r) => r.status).sort((a, b) => a - b),
      detalle,
    ).toEqual([200, 422]);
    const deudas = await db.execute<{ total: number }>(sql`
      select count(*)::int as total from deudas where reporte_dano_id = ${reporteId}`);
    expect(deudas.rows[0].total, detalle).toBe(1);
    const deuda = await db.execute<{ id: string }>(sql`
      select id from deudas where reporte_dano_id = ${reporteId}`);
    expect(await mensajes(deuda.rows[0].id, 'deuda.creada')).toBe(1);
  });

  it('tres pasadas de los recordatorios a la vez encolan cada uno una sola vez', async () => {
    const { reservaId } = await reservaPendiente('Recordar', 800, '16:00');
    // El aviso de pago que programa la agenda, como si el pago venciera en
    // 10 minutos.
    await db.execute(sql`
      insert into notificaciones_recordatorios
        (tipo, referencia_id, cliente_nombre, datos, enviar_desde, vigente_hasta)
      values ('pago', ${reservaId}, 'Recordar', '{"cancha": "-"}'::jsonb,
              now() - interval '5 minutes', now() + interval '10 minutes')`);

    const recordatorios = servicio.get(Recordatorios);
    await Promise.all([1, 2, 3].map(() => recordatorios.encolar()));

    expect(
      await mensajesDelServicio(reservaId, 'reserva.recordatorio_pago'),
    ).toBe(1);
    const recordatorio = await db.execute<{ estado: string }>(sql`
      select estado from notificaciones_recordatorios
      where tipo = 'pago' and referencia_id = ${reservaId}`);
    expect(recordatorio.rows[0].estado).toBe('enviado');
  });

  it('8 fotos pedidas a la vez para un reporte: solo entran 5', async () => {
    const { coordinador, reporteId } = await reporteDeDano('Fotos', 710);

    const respuestas = await Promise.all(
      Array.from({ length: 8 }, () =>
        http()
          .post(`/api/danos/${reporteId}/fotos`)
          .set('Authorization', `Bearer ${coordinador.token}`)
          .send({ tipoMime: 'image/jpeg', tamanoBytes: 1024 }),
      ),
    );

    const detalle = JSON.stringify(respuestas.map((r) => [r.status, r.body]));
    const estados = respuestas.map((r) => r.status);
    expect(
      estados.filter((e) => e === 201),
      detalle,
    ).toHaveLength(5);
    expect(
      estados.filter((e) => e === 422),
      detalle,
    ).toHaveLength(3);
  });

  it('pago en efectivo mientras se aprueba el cobro en línea: la deuda se salda una vez', async () => {
    for (let i = 0; i < 3; i++) {
      const { duena, admin, reporteId } = await reporteDeDano(
        `Efectivo ${i}`,
        720 + i * 3,
      );
      const { body: valorado } = await http()
        .post(`/api/danos/${reporteId}/valorar`)
        .set('Authorization', `Bearer ${admin.token}`)
        .send({ valor: 50_000 })
        .expect(200);
      const { body: pago } = await http()
        .post('/api/pagos')
        .set('Authorization', `Bearer ${duena.token}`)
        .set('Idempotency-Key', crypto.randomUUID())
        .send({ deudaId: valorado.deudaId })
        .expect(201);

      const [efectivo, enLinea] = await Promise.all([
        http()
          .post(`/api/deudas/${valorado.deudaId}/pago-efectivo`)
          .set('Authorization', `Bearer ${admin.token}`),
        simularPago(duena.token, pago.pagoId),
      ]);

      const detalle = JSON.stringify([
        [efectivo.status, efectivo.body],
        [enLinea.status, enLinea.body],
      ]);
      expect(enLinea.status, detalle).toBe(200);
      const deuda = await db.execute<{ pagada: boolean }>(sql`
        select pagada_en is not null as pagada from deudas where id = ${valorado.deudaId}`);
      expect(deuda.rows[0].pagada, detalle).toBe(true);
      const reembolsos = await db.execute<{ total: number }>(sql`
        select count(*)::int as total from pagos
        where deuda_id = ${valorado.deudaId} and tipo = 'reembolso'`);
      // Si el efectivo llegó primero, el cobro en línea se devuelve; si no,
      // el efectivo se rechaza por ya pagada. Nunca se cobra dos veces.
      if (efectivo.status === 200) {
        expect(reembolsos.rows[0].total, detalle).toBe(1);
      } else {
        expect(efectivo.status, detalle).toBe(409);
        expect(reembolsos.rows[0].total, detalle).toBe(0);
      }
    }
  });
});
