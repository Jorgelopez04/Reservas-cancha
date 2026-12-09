import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 5: disponibilidad por día y deporte, y cotización.
 * El reloj queda fijo el miércoles 10 de marzo de 2027 a las 10:00 (Bogotá).
 */
describe('Disponibilidad y cotización (e2e)', () => {
  let prueba: AppDePrueba;
  let cliente: string;
  let idCliente: string;
  let cancha1: string;
  let cancha2: string;
  let canchaInactiva: string;
  const http = () => prueba.http();
  const como = (token: string) => ({ Authorization: `Bearer ${token}` });

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    prueba.reloj.fijo = new Date('2027-03-10T15:00:00Z');
    prueba.festivos.porAnio.set(2027, [
      { fecha: '2027-01-01', nombre: 'Año Nuevo' },
      { fecha: '2027-03-22', nombre: 'Día de San José' },
    ]);
    ({ id: idCliente, token: cliente } = await prueba.crearUsuario('Cliente'));

    const crear = async (nombre: string, tipo: string, activo = true) => {
      const { rows } = await prueba.pg.query<{ id: string }>(
        `insert into recursos (sede_id, tipo_recurso_id, nombre, activo)
         select (select id from sedes limit 1), id, $1, $3
         from tipos_recurso where codigo = $2 returning id`,
        [nombre, tipo, activo],
      );
      return rows[0].id;
    };
    cancha1 = await crear('F5 - Cancha 1', 'futbol_5');
    cancha2 = await crear('F5 - Cancha 2', 'futbol_5');
    canchaInactiva = await crear('F5 - Cerrada', 'futbol_5', false);
    await crear('Tenis 1', 'tenis');
  });

  afterAll(() => prueba.cerrar());

  async function reservar(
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

  const estados = (cancha: { horas: { hora: string; estado: string }[] }) =>
    Object.fromEntries(cancha.horas.map((h) => [h.hora, h.estado]));

  // -------------------------------------------------------------
  describe('disponibilidad', () => {
    it('muestra las canchas activas del deporte con sus 17 turnos', async () => {
      const { body } = await http()
        .get('/api/disponibilidad?fecha=2027-03-11&tipo=futbol_5')
        .set(como(cliente))
        .expect(200);

      expect(body).toMatchObject({
        fecha: '2027-03-11',
        tipo: { codigo: 'futbol_5', nombre: 'Fútbol 5' },
        tipoDia: 'entre_semana',
        precioHora: 100000,
      });
      expect(body.canchas.map((c: { nombre: string }) => c.nombre)).toEqual([
        'F5 - Cancha 1',
        'F5 - Cancha 2',
      ]);
      expect(body.canchas[0].horas).toHaveLength(17);
      expect(body.canchas[0].horas[0]).toEqual({
        hora: '06:00',
        inicio: '2027-03-11T11:00:00.000Z',
        fin: '2027-03-11T12:00:00.000Z',
        estado: 'libre',
      });
    });

    it('marca ocupados los turnos con reservas vigentes, sin decir de quién', async () => {
      // 18:00–20:00 en la cancha 1; 19:00 pendiente vigente en la cancha 2.
      await reservar(cancha1, '2027-03-12T23:00:00Z', '2027-03-13T01:00:00Z');
      await reservar(
        cancha2,
        '2027-03-13T00:00:00Z',
        '2027-03-13T01:00:00Z',
        'pendiente_pago',
        '2027-03-12T21:00:00Z',
      );
      // Cancelada y pendiente con el pago vencido: no ocupan.
      await reservar(
        cancha2,
        '2027-03-12T22:00:00Z',
        '2027-03-12T23:00:00Z',
        'cancelada',
      );
      await reservar(
        cancha2,
        '2027-03-13T01:00:00Z',
        '2027-03-13T02:00:00Z',
        'pendiente_pago',
        '2027-03-10T14:00:00Z',
      );

      const { body } = await http()
        .get('/api/disponibilidad?fecha=2027-03-12&tipo=futbol_5')
        .set(como(cliente))
        .expect(200);

      const [primera, segunda] = body.canchas.map(estados);
      expect([
        primera['17:00'],
        primera['18:00'],
        primera['19:00'],
        primera['20:00'],
      ]).toEqual(['libre', 'ocupado', 'ocupado', 'libre']);
      expect([segunda['17:00'], segunda['19:00'], segunda['20:00']]).toEqual([
        'libre',
        'ocupado',
        'libre',
      ]);
      expect(JSON.stringify(body)).not.toContain(idCliente);
    });

    it('hoy, los turnos que ya empezaron salen como pasados', async () => {
      const { body } = await http()
        .get('/api/disponibilidad?fecha=2027-03-10&tipo=futbol_5')
        .set(como(cliente))
        .expect(200);

      const hoy = estados(body.canchas[0]);
      expect([hoy['09:00'], hoy['10:00'], hoy['11:00']]).toEqual([
        'pasado',
        'pasado',
        'libre',
      ]);
    });

    it('sábados y festivos usan la tarifa de fin de semana', async () => {
      const sabado = await http()
        .get('/api/disponibilidad?fecha=2027-03-13&tipo=futbol_5')
        .set(como(cliente))
        .expect(200);
      const festivo = await http()
        .get('/api/disponibilidad?fecha=2027-03-22&tipo=futbol_5')
        .set(como(cliente))
        .expect(200);

      expect(sabado.body).toMatchObject({
        tipoDia: 'fin_de_semana_festivo',
        precioHora: 130000,
      });
      expect(festivo.body).toMatchObject({
        tipoDia: 'fin_de_semana_festivo',
        precioHora: 130000,
      });
    });

    it('se puede ver cualquier día hasta 30 días después, no más', async () => {
      await http()
        .get('/api/disponibilidad?fecha=2027-04-09&tipo=futbol_5')
        .set(como(cliente))
        .expect(200);

      const despues = await http()
        .get('/api/disponibilidad?fecha=2027-04-10&tipo=futbol_5')
        .set(como(cliente))
        .expect(422);
      expect(despues.body.regla).toBe('fuera_de_antelacion');

      const antes = await http()
        .get('/api/disponibilidad?fecha=2027-03-09&tipo=futbol_5')
        .set(como(cliente))
        .expect(422);
      expect(antes.body.regla).toBe('fecha_pasada');
    });

    it('valida el deporte y la fecha', async () => {
      await http()
        .get('/api/disponibilidad?fecha=2027-03-11&tipo=padel')
        .set(como(cliente))
        .expect(404);
      await http()
        .get('/api/disponibilidad?fecha=11-03-2027&tipo=futbol_5')
        .set(como(cliente))
        .expect(400);
      await http()
        .get('/api/disponibilidad?fecha=2027-03-11')
        .set(como(cliente))
        .expect(400);
    });

    it('si los festivos del año no se pueden obtener, responde 503', async () => {
      prueba.reloj.fijo = new Date('2031-12-20T15:00:00Z');
      prueba.festivos.fallaCon = 500;
      try {
        await http()
          .get('/api/disponibilidad?fecha=2032-01-05&tipo=futbol_5')
          .set(como(cliente))
          .expect(503);
      } finally {
        prueba.festivos.fallaCon = null;
        prueba.reloj.fijo = new Date('2027-03-10T15:00:00Z');
      }
    });
  });

  // -------------------------------------------------------------
  describe('cotización', () => {
    const cotizar = (cuerpo: object) =>
      http().post('/api/cotizaciones').set(como(cliente)).send(cuerpo);

    it('desglosa el precio de un sábado con alquileres', async () => {
      const { body } = await cotizar({
        recursoId: cancha1,
        fecha: '2027-03-13',
        hora: '18:00',
        horas: 2,
        alquileres: [
          { codigo: 'balon', cantidad: 1 },
          { codigo: 'petos', cantidad: 2 },
        ],
      }).expect(200);

      expect(body).toMatchObject({
        recurso: {
          id: cancha1,
          nombre: 'F5 - Cancha 1',
          tipo: { codigo: 'futbol_5' },
        },
        fecha: '2027-03-13',
        hora: '18:00',
        horas: 2,
        inicio: '2027-03-13T23:00:00.000Z',
        fin: '2027-03-14T01:00:00.000Z',
        tipoDia: 'fin_de_semana_festivo',
        precioHora: 130000,
        disponible: true,
        precioRecurso: 260000,
        precioAlquileres: 20000,
        precioTotal: 280000,
      });
      expect(body.alquileres).toEqual([
        {
          codigo: 'balon',
          nombre: 'Balón',
          cantidad: 1,
          precioUnitario: 10000,
          subtotal: 10000,
        },
        {
          codigo: 'petos',
          nombre: 'Juego de petos',
          cantidad: 2,
          precioUnitario: 5000,
          subtotal: 10000,
        },
      ]);
    });

    it('avisa si el turno ya está ocupado, sin reservar nada', async () => {
      const { body } = await cotizar({
        recursoId: cancha1,
        fecha: '2027-03-12',
        hora: '19:00',
        horas: 1,
      }).expect(200);

      expect(body).toMatchObject({ disponible: false, precioTotal: 100000 });
    });

    it.each([
      [{ hora: '18:30', horas: 1 }, 'hora_en_punto'],
      [{ hora: '18:00', horas: 4 }, 'duracion'],
      [{ hora: '22:00', horas: 2 }, 'fuera_de_horario'],
      [{ fecha: '2027-03-10', hora: '09:00', horas: 1 }, 'ya_empezo'],
      [{ fecha: '2027-04-12', hora: '18:00', horas: 1 }, 'fuera_de_antelacion'],
      [
        {
          hora: '18:00',
          horas: 1,
          alquileres: [{ codigo: 'raqueta', cantidad: 1 }],
        },
        'alquiler_no_disponible',
      ],
    ])('rechaza %o con 422 (%s)', async (cambios, regla) => {
      const { body } = await cotizar({
        recursoId: cancha1,
        fecha: '2027-03-11',
        ...cambios,
      }).expect(422);

      expect(body.regla).toBe(regla);
    });

    it('no cotiza canchas inactivas o inexistentes', async () => {
      const pedido = { fecha: '2027-03-11', hora: '18:00', horas: 1 };

      await cotizar({ ...pedido, recursoId: canchaInactiva }).expect(404);
      await cotizar({ ...pedido, recursoId: crypto.randomUUID() }).expect(404);
    });

    it('valida la forma del pedido', async () => {
      const base = {
        recursoId: cancha1,
        fecha: '2027-03-11',
        hora: '18:00',
        horas: 1,
      };

      await cotizar({ ...base, horas: 1.5 }).expect(400);
      await cotizar({
        ...base,
        alquileres: [
          { codigo: 'balon', cantidad: 1 },
          { codigo: 'balon', cantidad: 1 },
        ],
      }).expect(400);
      await cotizar({
        ...base,
        alquileres: [{ codigo: 'balon', cantidad: 21 }],
      }).expect(400);
    });

    it('pide sesión', async () => {
      await http().post('/api/cotizaciones').send({}).expect(401);
    });
  });
});
