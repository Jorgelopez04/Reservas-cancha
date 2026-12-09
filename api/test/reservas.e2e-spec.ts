import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 6: crear y consultar reservas. Reloj fijo el miércoles 10 de marzo de
 * 2027 a las 10:00 (Bogotá). La concurrencia real se prueba aparte contra
 * Supabase (`npm run test:concurrencia`).
 */
describe('Reservas (e2e)', () => {
  let prueba: AppDePrueba;
  let cancha: string;
  let canchaInactiva: string;
  const http = () => prueba.http();
  const como = (token: string) => ({ Authorization: `Bearer ${token}` });

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    prueba.reloj.fijo = new Date('2027-03-10T15:00:00Z');
    prueba.festivos.porAnio.set(2027, [
      { fecha: '2027-03-22', nombre: 'Día de San José' },
    ]);

    const crear = async (nombre: string, activo = true) => {
      const { rows } = await prueba.pg.query<{ id: string }>(
        `insert into recursos (sede_id, tipo_recurso_id, nombre, activo)
         select (select id from sedes limit 1), id, $1, $2
         from tipos_recurso where codigo = 'futbol_5' returning id`,
        [nombre, activo],
      );
      return rows[0].id;
    };
    cancha = await crear('F5 - Cancha 1');
    canchaInactiva = await crear('F5 - Cerrada', false);
  });

  afterAll(() => prueba.cerrar());

  const reservar = (token: string, cuerpo: object) =>
    http()
      .post('/api/reservas')
      .set(como(token))
      .send({ recursoId: cancha, ...cuerpo });

  it('aparta un turno en pendiente de pago con el precio de ese momento', async () => {
    const { token } = await prueba.crearUsuario('Ana');

    const { body } = await reservar(token, {
      fecha: '2027-03-13',
      hora: '18:00',
      horas: 2,
      alquileres: [{ codigo: 'balon', cantidad: 1 }],
    }).expect(201);

    expect(body).toMatchObject({
      estado: 'pendiente_pago',
      fecha: '2027-03-13',
      hora: '18:00',
      horas: 2,
      inicio: '2027-03-13T23:00:00.000Z',
      fin: '2027-03-14T01:00:00.000Z',
      precioRecurso: 260000,
      precioAlquileres: 10000,
      precioTotal: 270000,
      // Se libera 2 horas antes del turno si no se paga.
      pagoVenceEn: '2027-03-13T21:00:00.000Z',
      recurso: {
        id: cancha,
        nombre: 'F5 - Cancha 1',
        tipo: { codigo: 'futbol_5' },
      },
      alquileres: [
        {
          codigo: 'balon',
          nombre: 'Balón',
          cantidad: 1,
          precioUnitario: 10000,
        },
      ],
    });
    expect(body).not.toHaveProperty('clienteId');
  });

  it('nadie más puede tomar ese turno ni uno que lo cruce', async () => {
    const { token } = await prueba.crearUsuario('Beto');

    await reservar(token, {
      fecha: '2027-03-13',
      hora: '18:00',
      horas: 2,
    }).expect(409);
    await reservar(token, {
      fecha: '2027-03-13',
      hora: '19:00',
      horas: 1,
    }).expect(409);
    // Contiguo sí se puede.
    await reservar(token, {
      fecha: '2027-03-13',
      hora: '20:00',
      horas: 1,
    }).expect(201);
  });

  it('a menos de 2 horas del turno, da 10 minutos para pagar', async () => {
    const { token } = await prueba.crearUsuario('Carla');

    const { body } = await reservar(token, {
      fecha: '2027-03-10',
      hora: '11:00',
      horas: 1,
    }).expect(201);
    expect(body.pagoVenceEn).toBe('2027-03-10T15:10:00.000Z');
  });

  it('una pendiente vencida libera el turno y queda marcada como expirada', async () => {
    const dueno = await prueba.crearUsuario('Dueño anterior');
    await prueba.pg.query(
      `insert into reservas (cliente_id, recurso_id, inicio, fin, estado, precio_recurso, pago_vence_en)
       values ($1, $2, '2027-03-15T23:00:00Z', '2027-03-16T00:00:00Z', 'pendiente_pago', 100000, '2027-03-10T14:00:00Z')`,
      [dueno.id, cancha],
    );
    const { token } = await prueba.crearUsuario('Nuevo');

    await reservar(token, {
      fecha: '2027-03-15',
      hora: '18:00',
      horas: 1,
    }).expect(201);

    const { rows } = await prueba.pg.query<{ estado: string }>(
      'select estado from reservas where cliente_id = $1',
      [dueno.id],
    );
    expect(rows[0].estado).toBe('expirada');
  });

  it('máximo 2 reservas sin pagar por cliente', async () => {
    const { token } = await prueba.crearUsuario('Acaparador');

    await reservar(token, {
      fecha: '2027-03-16',
      hora: '08:00',
      horas: 1,
    }).expect(201);
    await reservar(token, {
      fecha: '2027-03-16',
      hora: '09:00',
      horas: 1,
    }).expect(201);
    const { body } = await reservar(token, {
      fecha: '2027-03-16',
      hora: '10:00',
      horas: 1,
    }).expect(422);
    expect(body.regla).toBe('pendientes_maximos');
  });

  it('con una deuda vencida no deja reservar', async () => {
    const deudor = await prueba.crearUsuario('Deudor');
    const coordinador = await prueba.crearUsuario('Coordinador', 'coordinador');
    await prueba.pg.query(
      `with r as (
         insert into reservas (cliente_id, recurso_id, inicio, fin, estado, precio_recurso, asistencia_marcada_en)
         values ($1, $2, '2027-02-01T20:00:00Z', '2027-02-01T21:00:00Z', 'asistio', 100000, '2027-02-01T21:00:00Z')
         returning id
       ), d as (
         insert into reportes_dano (reserva_id, reportado_por, descripcion, estado, valor)
         select id, $3, 'Red de la portería rota', 'valorado', 80000 from r
         returning id
       )
       insert into deudas (cliente_id, reporte_dano_id, monto, vence_en)
       select $1, id, 80000, '2027-03-01T00:00:00Z' from d`,
      [deudor.id, cancha, coordinador.id],
    );

    const { body } = await reservar(deudor.token, {
      fecha: '2027-03-17',
      hora: '18:00',
      horas: 1,
    }).expect(422);
    expect(body.regla).toBe('deuda_vencida');
  });

  it('aplica las mismas reglas que la cotización', async () => {
    const { token } = await prueba.crearUsuario('Reglas');

    const { body } = await reservar(token, {
      fecha: '2027-03-17',
      hora: '18:00',
      horas: 4,
    }).expect(422);
    expect(body.regla).toBe('duracion');
    await reservar(token, {
      recursoId: canchaInactiva,
      fecha: '2027-03-17',
      hora: '18:00',
      horas: 1,
    }).expect(404);
  });

  it('el admin y el coordinador no reservan', async () => {
    const admin = await prueba.crearUsuario('Admin', 'admin');
    const coordinador = await prueba.crearUsuario('Coord', 'coordinador');

    await reservar(admin.token, {
      fecha: '2027-03-18',
      hora: '18:00',
      horas: 1,
    }).expect(403);
    await reservar(coordinador.token, {
      fecha: '2027-03-18',
      hora: '18:00',
      horas: 1,
    }).expect(403);
  });

  // -------------------------------------------------------------
  describe('consulta', () => {
    it('cada cliente ve solo sus reservas, de la más lejana a la más cercana', async () => {
      const ana = await prueba.crearUsuario('Ana 2');
      const otro = await prueba.crearUsuario('Otro');
      await reservar(ana.token, {
        fecha: '2027-03-19',
        hora: '07:00',
        horas: 1,
      }).expect(201);
      await reservar(ana.token, {
        fecha: '2027-03-20',
        hora: '07:00',
        horas: 1,
      }).expect(201);
      await reservar(otro.token, {
        fecha: '2027-03-21',
        hora: '07:00',
        horas: 1,
      }).expect(201);

      const { body } = await http()
        .get('/api/reservas/mias')
        .set(como(ana.token))
        .expect(200);

      expect(body.map((r: { fecha: string }) => r.fecha)).toEqual([
        '2027-03-20',
        '2027-03-19',
      ]);
    });

    it('una pendiente vencida se muestra como expirada aunque no se haya marcado', async () => {
      const yo = await prueba.crearUsuario('Olvidadizo');
      await prueba.pg.query(
        `insert into reservas (cliente_id, recurso_id, inicio, fin, estado, precio_recurso, pago_vence_en)
         values ($1, $2, '2027-03-25T23:00:00Z', '2027-03-26T00:00:00Z', 'pendiente_pago', 130000, '2027-03-10T14:59:00Z')`,
        [yo.id, cancha],
      );

      const { body } = await http()
        .get('/api/reservas/mias')
        .set(como(yo.token))
        .expect(200);

      expect(body[0]).toMatchObject({ estado: 'expirada', pagoVenceEn: null });
    });

    it('una reserva ajena no se ve; el admin sí la ve', async () => {
      const duena = await prueba.crearUsuario('Dueña');
      const curioso = await prueba.crearUsuario('Curioso');
      const coordinador = await prueba.crearUsuario('Coord 2', 'coordinador');
      const admin = await prueba.crearUsuario('Admin 2', 'admin');
      const { body: reserva } = await reservar(duena.token, {
        fecha: '2027-03-23',
        hora: '07:00',
        horas: 1,
      }).expect(201);
      const ver = (token: string) =>
        http().get(`/api/reservas/${reserva.id}`).set(como(token));

      await ver(duena.token).expect(200);
      await ver(curioso.token).expect(404);
      await ver(coordinador.token).expect(404);
      await ver(admin.token).expect(200);
      await http()
        .get('/api/reservas/no-es-uuid')
        .set(como(admin.token))
        .expect(400);
    });

    it('un cambio de tarifa no altera las reservas ya hechas', async () => {
      const yo = await prueba.crearUsuario('Precio fijo');
      const admin = await prueba.crearUsuario('Admin 3', 'admin');
      const { body: reserva } = await reservar(yo.token, {
        fecha: '2027-03-24',
        hora: '07:00',
        horas: 1,
      }).expect(201);

      await http()
        .patch('/api/tarifas/futbol_5')
        .set(como(admin.token))
        .send({ entreSemana: 150000 })
        .expect(200);

      const { body } = await http()
        .get(`/api/reservas/${reserva.id}`)
        .set(como(yo.token))
        .expect(200);
      expect(body.precioRecurso).toBe(100000);
    });
  });
});
