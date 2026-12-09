import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 4: lo que administra el admin (sede, canchas, tarifas, alquileres y
 * festivos) y lo que los demás roles pueden consultar.
 */
describe('Gestión del administrador (e2e)', () => {
  let prueba: AppDePrueba;
  let admin: string;
  let cliente: string;
  let coordinador: string;
  let idCliente: string;
  const http = () => prueba.http();

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    admin = (await prueba.crearUsuario('Admin', 'admin')).token;
    coordinador = (await prueba.crearUsuario('Coordinador', 'coordinador'))
      .token;
    ({ id: idCliente, token: cliente } = await prueba.crearUsuario('Cliente'));
  });

  afterAll(() => prueba.cerrar());

  const como = (token: string) => ({ Authorization: `Bearer ${token}` });

  /** Crea una cancha directo en la base (sin pasar por la API). */
  async function crearCancha(nombre: string, tipo = 'futbol_5') {
    const { rows } = await prueba.pg.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select (select id from sedes limit 1), id, $1
       from tipos_recurso where codigo = $2
       returning id`,
      [nombre, tipo],
    );
    return rows[0].id;
  }

  /** Inserta una reserva. Las horas van en UTC (Bogotá = UTC-5). */
  async function crearReserva(
    recursoId: string,
    inicio: string,
    fin: string,
    estado = 'confirmada',
    pagoVenceEn: string | null = null,
  ) {
    await prueba.pg.query(
      `insert into reservas (cliente_id, recurso_id, inicio, fin, estado, precio_recurso, pago_vence_en, cancelada_en, asistencia_marcada_en)
       values ($1, $2, $3, $4, $5::text, 100000, $6,
               case when $5::text = 'cancelada' then now() end,
               case when $5::text in ('asistio', 'no_asistio') then now() end)`,
      [idCliente, recursoId, inicio, fin, estado, pagoVenceEn],
    );
  }

  // -------------------------------------------------------------
  describe('festivos', () => {
    beforeAll(() => {
      prueba.festivos.porAnio.set(2027, [
        { fecha: '2027-01-01', nombre: 'Año Nuevo' },
        { fecha: '2027-01-11', nombre: 'Día de los Reyes Magos' },
        { fecha: '2027-12-25', nombre: 'Navidad' },
      ]);
    });

    it('descarga el año la primera vez y después lo lee de la base', async () => {
      prueba.festivos.llamadas = 0;

      const respuesta = await http()
        .get('/api/festivos?anio=2027')
        .set(como(cliente))
        .expect(200);
      await http()
        .get('/api/festivos?anio=2027')
        .set(como(cliente))
        .expect(200);

      expect(respuesta.body).toHaveLength(3);
      expect(respuesta.body[1]).toEqual({
        fecha: '2027-01-11',
        nombre: 'Día de los Reyes Magos',
        fuente: 'nager',
      });
      expect(prueba.festivos.llamadas).toBe(1);
    });

    it('si Nager falla, reintenta 3 veces y responde 503 en vez de adivinar', async () => {
      prueba.festivos.llamadas = 0;
      prueba.festivos.fallaCon = 500;
      try {
        const respuesta = await http()
          .get('/api/festivos?anio=2031')
          .set(como(cliente))
          .expect(503);

        expect(respuesta.body.message).toContain('2031');
        expect(prueba.festivos.llamadas).toBe(3);
      } finally {
        prueba.festivos.fallaCon = null;
      }
    });

    it('no reintenta cuando Nager rechaza la petición (4xx)', async () => {
      prueba.festivos.llamadas = 0;
      prueba.festivos.fallaCon = 404;
      try {
        await http()
          .get('/api/festivos?anio=2032')
          .set(como(cliente))
          .expect(503);

        expect(prueba.festivos.llamadas).toBe(1);
      } finally {
        prueba.festivos.fallaCon = null;
      }
    });

    it('el admin agrega un festivo local y no puede duplicarlo', async () => {
      const nuevo = { fecha: '2027-08-20', nombre: 'Fiestas del municipio' };

      await http()
        .post('/api/festivos')
        .set(como(admin))
        .send(nuevo)
        .expect(201)
        .expect((r) => expect(r.body).toEqual({ ...nuevo, fuente: 'manual' }));
      await http()
        .post('/api/festivos')
        .set(como(admin))
        .send(nuevo)
        .expect(409);
    });

    it('solo el admin gestiona festivos', async () => {
      const nuevo = { fecha: '2027-09-01', nombre: 'Festivo inventado' };

      await http()
        .post('/api/festivos')
        .set(como(cliente))
        .send(nuevo)
        .expect(403);
      await http()
        .post('/api/festivos')
        .set(como(coordinador))
        .send(nuevo)
        .expect(403);
    });

    it('resincronizar respeta los manuales y quita los oficiales que ya no están', async () => {
      await http()
        .post('/api/festivos')
        .set(como(admin))
        .send({ fecha: '2027-12-24', nombre: 'Nochebuena (sede)' })
        .expect(201);
      prueba.festivos.porAnio.set(2027, [
        { fecha: '2027-01-01', nombre: 'Año Nuevo' },
        { fecha: '2027-12-24', nombre: 'Nochebuena' },
        { fecha: '2027-12-25', nombre: 'Navidad' },
      ]);

      await http()
        .post('/api/festivos/sincronizar')
        .set(como(admin))
        .send({ anio: 2027 })
        .expect(200)
        .expect((r) => expect(r.body).toEqual({ anio: 2027, festivos: 3 }));

      const { body } = await http()
        .get('/api/festivos?anio=2027')
        .set(como(admin))
        .expect(200);
      const porFecha = Object.fromEntries(
        body.map((f: { fecha: string }) => [f.fecha, f]),
      );
      expect(porFecha['2027-01-11']).toBeUndefined();
      expect(porFecha['2027-12-24']).toMatchObject({
        nombre: 'Nochebuena (sede)',
        fuente: 'manual',
      });
      expect(porFecha['2027-08-20'].fuente).toBe('manual');
    });

    it('borra festivos manuales, pero no los oficiales', async () => {
      await http()
        .delete('/api/festivos/2027-08-20')
        .set(como(admin))
        .expect(204);
      await http()
        .delete('/api/festivos/2027-12-25')
        .set(como(admin))
        .expect(409);
      await http()
        .delete('/api/festivos/2027-08-20')
        .set(como(admin))
        .expect(404);
    });

    it('valida el año y la fecha', async () => {
      await http()
        .get('/api/festivos?anio=1800')
        .set(como(cliente))
        .expect(400);
      await http()
        .delete('/api/festivos/20-08-2027')
        .set(como(admin))
        .expect(400);
      await http()
        .post('/api/festivos/sincronizar')
        .set(como(admin))
        .send({ anio: '2027' })
        .expect(400);
    });
  });

  // -------------------------------------------------------------
  describe('sede', () => {
    it('cualquier rol ve el horario de la sede', async () => {
      const { body } = await http()
        .get('/api/sede')
        .set(como(cliente))
        .expect(200);

      expect(body).toMatchObject({
        nombre: 'Sede Principal',
        zonaHoraria: 'America/Bogota',
        horaApertura: '06:00',
        horaCierre: '23:00',
      });
    });

    it('el admin cambia la dirección; el coordinador no puede', async () => {
      await http()
        .patch('/api/sede')
        .set(como(admin))
        .send({ direccion: 'Calle 10 # 20-30' })
        .expect(200)
        .expect((r) => expect(r.body.direccion).toBe('Calle 10 # 20-30'));
      await http()
        .patch('/api/sede')
        .set(como(coordinador))
        .send({ direccion: 'Otra' })
        .expect(403);
    });

    it('el horario usa horas en punto y el cierre va después de la apertura', async () => {
      const cambiar = (cuerpo: object) =>
        http().patch('/api/sede').set(como(admin)).send(cuerpo);

      await cambiar({ horaApertura: '06:30' }).expect(400);
      await cambiar({ horaApertura: '23:00' }).expect(400);
      await cambiar({}).expect(400);
    });

    it('no deja un horario nuevo que deje por fuera reservas vigentes', async () => {
      const cancha = await crearCancha('Cancha horario');
      // 06:00–07:00 en Bogotá.
      await crearReserva(
        cancha,
        '2099-03-10T11:00:00Z',
        '2099-03-10T12:00:00Z',
      );
      // Pendiente con el pago vencido: ya no cuenta.
      await crearReserva(
        cancha,
        '2099-03-11T11:00:00Z',
        '2099-03-11T12:00:00Z',
        'pendiente_pago',
        '2020-01-01T00:00:00Z',
      );

      const { body } = await http()
        .patch('/api/sede')
        .set(como(admin))
        .send({ horaApertura: '07:00' })
        .expect(409);
      expect(body.reservasAfectadas).toBe(1);

      // Cerrar a las 22:00 no afecta esa reserva.
      await http()
        .patch('/api/sede')
        .set(como(admin))
        .send({ horaCierre: '22:00' })
        .expect(200)
        .expect((r) => expect(r.body.horaCierre).toBe('22:00'));
      await http()
        .patch('/api/sede')
        .set(como(admin))
        .send({ horaCierre: '23:00' })
        .expect(200);
    });
  });

  // -------------------------------------------------------------
  describe('canchas', () => {
    let idCancha: string;

    it('el admin crea una cancha de un tipo existente', async () => {
      const { body } = await http()
        .post('/api/recursos')
        .set(como(admin))
        .send({
          nombre: 'Fútbol 5 - Cancha 1',
          tipo: 'futbol_5',
          ubicacion: 'Bloque A',
        })
        .expect(201);

      expect(body).toMatchObject({
        nombre: 'Fútbol 5 - Cancha 1',
        ubicacion: 'Bloque A',
        activo: true,
        tipo: { codigo: 'futbol_5', nombre: 'Fútbol 5' },
      });
      idCancha = body.id;
    });

    it('rechaza nombres repetidos, tipos desconocidos y otros roles', async () => {
      const crear = (token: string, cuerpo: object) =>
        http().post('/api/recursos').set(como(token)).send(cuerpo);

      await crear(admin, {
        nombre: 'Fútbol 5 - Cancha 1',
        tipo: 'futbol_5',
      }).expect(409);
      await crear(admin, { nombre: 'Cancha de pádel', tipo: 'padel' }).expect(
        400,
      );
      await crear(cliente, { nombre: 'Mía', tipo: 'tenis' }).expect(403);
    });

    it('cualquier rol lista las canchas y puede filtrar por tipo', async () => {
      await crearCancha('Tenis - Cancha 1', 'tenis');

      const { body } = await http()
        .get('/api/recursos?tipo=tenis')
        .set(como(cliente))
        .expect(200);

      expect(body.map((c: { nombre: string }) => c.nombre)).toEqual([
        'Tenis - Cancha 1',
      ]);
    });

    it('el admin renombra una cancha, pero no cambia su tipo', async () => {
      await http()
        .patch(`/api/recursos/${idCancha}`)
        .set(como(admin))
        .send({ nombre: 'Fútbol 5 - Norte' })
        .expect(200)
        .expect((r) => expect(r.body.nombre).toBe('Fútbol 5 - Norte'));
      await http()
        .patch(`/api/recursos/${idCancha}`)
        .set(como(admin))
        .send({ tipo: 'futbol_7' })
        .expect(400);
    });

    it('no se desactiva con reservas vigentes a futuro', async () => {
      await crearReserva(
        idCancha,
        '2099-05-01T20:00:00Z',
        '2099-05-01T21:00:00Z',
      );
      // Una cancelada y una pasada no cuentan.
      await crearReserva(
        idCancha,
        '2099-05-02T20:00:00Z',
        '2099-05-02T21:00:00Z',
        'cancelada',
      );
      await crearReserva(
        idCancha,
        '2020-05-01T20:00:00Z',
        '2020-05-01T21:00:00Z',
        'asistio',
      );

      const { body } = await http()
        .post(`/api/recursos/${idCancha}/desactivar`)
        .set(como(admin))
        .expect(409);
      expect(body.reservasVigentes).toBe(1);
    });

    it('sin reservas vigentes se desactiva y deja de verse para el cliente', async () => {
      await prueba.pg.query(
        `update reservas set estado = 'cancelada', cancelada_en = now()
         where recurso_id = $1 and estado = 'confirmada'`,
        [idCancha],
      );

      await http()
        .post(`/api/recursos/${idCancha}/desactivar`)
        .set(como(admin))
        .expect(200)
        .expect((r) => expect(r.body.activo).toBe(false));

      const lista = await http()
        .get('/api/recursos')
        .set(como(cliente))
        .expect(200);
      expect(lista.body.map((c: { id: string }) => c.id)).not.toContain(
        idCancha,
      );
      await http()
        .get(`/api/recursos/${idCancha}`)
        .set(como(cliente))
        .expect(404);

      // El cliente no puede pedir las inactivas; el admin sí.
      const pidiendoInactivas = await http()
        .get('/api/recursos?incluirInactivos=true')
        .set(como(cliente))
        .expect(200);
      expect(
        pidiendoInactivas.body.map((c: { id: string }) => c.id),
      ).not.toContain(idCancha);
      const delAdmin = await http()
        .get('/api/recursos?incluirInactivos=true')
        .set(como(admin))
        .expect(200);
      expect(delAdmin.body.map((c: { id: string }) => c.id)).toContain(
        idCancha,
      );
    });

    it('el admin la vuelve a activar', async () => {
      await http()
        .post(`/api/recursos/${idCancha}/activar`)
        .set(como(admin))
        .expect(200)
        .expect((r) => expect(r.body.activo).toBe(true));
    });

    it('responde 404 para una cancha que no existe', async () => {
      await http()
        .post(`/api/recursos/${crypto.randomUUID()}/desactivar`)
        .set(como(admin))
        .expect(404);
    });
  });

  // -------------------------------------------------------------
  describe('tarifas y alquileres', () => {
    it('cualquier rol ve las tarifas de los 6 deportes', async () => {
      const { body } = await http()
        .get('/api/tarifas')
        .set(como(cliente))
        .expect(200);

      expect(body).toHaveLength(6);
      expect(body).toContainEqual({
        codigo: 'futbol_5',
        nombre: 'Fútbol 5',
        entreSemana: 100000,
        finDeSemanaFestivo: 130000,
      });
    });

    it('el admin cambia una tarifa sin tocar la otra', async () => {
      await http()
        .patch('/api/tarifas/futbol_5')
        .set(como(admin))
        .send({ entreSemana: 110000 })
        .expect(200)
        .expect((r) =>
          expect(r.body).toMatchObject({
            entreSemana: 110000,
            finDeSemanaFestivo: 130000,
          }),
        );
    });

    it('valida la tarifa y el permiso', async () => {
      const cambiar = (token: string, codigo: string, cuerpo: object) =>
        http().patch(`/api/tarifas/${codigo}`).set(como(token)).send(cuerpo);

      await cambiar(cliente, 'futbol_5', { entreSemana: 1 }).expect(403);
      await cambiar(admin, 'futbol_5', { entreSemana: -5 }).expect(400);
      await cambiar(admin, 'futbol_5', { entreSemana: 1000.5 }).expect(400);
      await cambiar(admin, 'padel', { entreSemana: 50000 }).expect(404);
    });

    it('el admin cambia el precio del balón y desactiva los petos', async () => {
      const { body: inicial } = await http()
        .get('/api/alquileres')
        .set(como(cliente))
        .expect(200);
      expect(inicial).toEqual([
        { codigo: 'balon', nombre: 'Balón', precio: 10000, activo: true },
        {
          codigo: 'petos',
          nombre: 'Juego de petos',
          precio: 5000,
          activo: true,
        },
      ]);

      await http()
        .patch('/api/alquileres/balon')
        .set(como(admin))
        .send({ precio: 12000 })
        .expect(200)
        .expect((r) => expect(r.body.precio).toBe(12000));
      await http()
        .patch('/api/alquileres/petos')
        .set(como(admin))
        .send({ activo: false })
        .expect(200);

      const { body: delCliente } = await http()
        .get('/api/alquileres?incluirInactivos=true')
        .set(como(cliente))
        .expect(200);
      expect(delCliente.map((a: { codigo: string }) => a.codigo)).toEqual([
        'balon',
      ]);
      const { body: delAdmin } = await http()
        .get('/api/alquileres?incluirInactivos=true')
        .set(como(admin))
        .expect(200);
      expect(delAdmin).toHaveLength(2);
    });

    it('responde 404 para un implemento que no existe', async () => {
      await http()
        .patch('/api/alquileres/raqueta')
        .set(como(admin))
        .send({ precio: 8000 })
        .expect(404);
    });
  });
});
