import type { INestApplication } from '@nestjs/common';
import { getDrizzleToken } from '@nestjs/drizzle';
import { Test } from '@nestjs/testing';
import { sql } from 'drizzle-orm';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { configurarApp } from '../../src/configurar-app.js';
import type { BaseDeDatos } from '../../src/database/base-de-datos.js';
import { VERIFICADOR_TOKENS } from '../../src/modulos/auth/verificador-tokens.js';
import { FUENTE_FESTIVOS } from '../../src/modulos/festivos/fuente-festivos.js';
import { fechaLocal, sumarDias } from '../../src/nucleo/dominio/tiempo.js';
import { FuenteFestivosFalsa } from '../soporte/app-de-prueba.js';
import { crearEmisorDeTokens } from '../soporte/tokens-de-prueba.js';

/**
 * Concurrencia real: muchas peticiones al mismo tiempo contra PostgreSQL en
 * Supabase (proyecto `reservas-test`). Cada corrida crea sus propios
 * usuarios y canchas, y los borra al terminar.
 */
describe('Concurrencia de reservas (Supabase)', () => {
  let app: INestApplication<App>;
  let db: BaseDeDatos;
  let firmar: Awaited<ReturnType<typeof crearEmisorDeTokens>>['firmar'];
  const usuarios: string[] = [];
  const canchas: string[] = [];
  const marca = crypto.randomUUID().slice(0, 8);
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
      .compile();
    app = modulo.createNestApplication();
    configurarApp(app);
    await app.listen(0);
    db = app.get(getDrizzleToken());
  });

  afterAll(async () => {
    if (db) {
      if (canchas.length > 0) {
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
      }
    }
    await app?.close();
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
});
