import { randomUUID } from 'node:crypto';
import { AsistenciaAutomatica } from '../src/nucleo/asistencia/asistencia-automatica.js';
import { TareasDeudas } from '../src/modulos/deudas/tareas-deudas.js';
import { ReembolsosService } from '../src/modulos/pagos/reembolsos.service.js';
import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 9: agenda y asistencia, daños con fotos, deudas, multa, bloqueo y
 * pago de deudas. Reloj fijo el miércoles 10 de marzo de 2027 a las 10:00
 * (Bogotá); cada prueba usa su propio turno.
 */
const AHORA = new Date('2027-03-10T15:00:00Z');
const MINUTO = 60_000;
const HORA = 60 * MINUTO;
const como = (token: string) => ({ Authorization: `Bearer ${token}` });

const PNG = Buffer.concat([
  Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
  Buffer.from([0, 0, 0, 0x0d, 0x49, 0x48, 0x44, 0x52]),
  Buffer.alloc(200, 1),
]);

interface Reserva {
  id: string;
  inicio: string;
  fin: string;
  precioTotal: number;
}

describe('Asistencia, daños y deudas (e2e)', () => {
  let prueba: AppDePrueba;
  let cancha: string;
  let admin: { id: string; token: string };
  let coordinador: { id: string; token: string };
  const http = () => prueba.http();

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    prueba.festivos.porAnio.set(2027, [
      { fecha: '2027-03-22', nombre: 'Día de San José' },
    ]);
    const { rows } = await prueba.pg.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select (select id from sedes limit 1), id, 'F5 - Asistencia'
       from tipos_recurso where codigo = 'futbol_5' returning id`,
    );
    cancha = rows[0].id;
    admin = await prueba.crearUsuario('Admin', 'admin');
    coordinador = await prueba.crearUsuario('Coordinadora', 'coordinador');
  });

  beforeEach(() => {
    prueba.reloj.fijo = AHORA;
  });

  afterAll(() => prueba.cerrar());

  const fijarReloj = (base: string, desplazamientoMs: number) => {
    prueba.reloj.fijo = new Date(new Date(base).getTime() + desplazamientoMs);
  };

  async function reservar(token: string, fecha: string, hora: string) {
    const { body } = await http()
      .post('/api/reservas')
      .set(como(token))
      .send({ recursoId: cancha, fecha, hora, horas: 1 });
    return body as Reserva;
  }

  async function iniciarPago(token: string, cuerpo: object) {
    const { body } = await http()
      .post('/api/pagos')
      .set(como(token))
      .set('Idempotency-Key', randomUUID())
      .send(cuerpo)
      .expect(201);
    return body as { pagoId: string; monto: number };
  }

  const simularAprobado = (token: string, pagoId: string) =>
    http()
      .post(`/api/pagos/${pagoId}/simular`)
      .set(como(token))
      .send({ resultado: 'aprobado' })
      .expect(200);

  /** Un cliente nuevo con una reserva pagada (se reserva con el reloj en AHORA). */
  async function turnoPagado(nombre: string, fecha: string, hora: string) {
    prueba.reloj.fijo = AHORA;
    const cliente = await prueba.crearUsuario(nombre);
    const reserva = await reservar(cliente.token, fecha, hora);
    const pago = await iniciarPago(cliente.token, { reservaId: reserva.id });
    await simularAprobado(cliente.token, pago.pagoId);
    return { ...cliente, reserva };
  }

  const marcar = (token: string, id: string, asistio: boolean) =>
    http()
      .post(`/api/reservas/${id}/asistencia`)
      .set(como(token))
      .send({ asistio });

  const reportar = (reservaId: string, token = coordinador.token) =>
    http()
      .post('/api/danos')
      .set(como(token))
      .send({ reservaId, descripcion: 'Red del arco rota' });

  /**
   * Pide la URL firmada, sube el archivo a ella y confirma la foto; la
   * confirmación debe responder con `estado`.
   */
  async function subirFoto(
    reporteId: string,
    archivo: Buffer,
    estado: number,
    tipoMime = 'image/png',
  ) {
    const { body } = await http()
      .post(`/api/danos/${reporteId}/fotos`)
      .set(como(coordinador.token))
      .send({ tipoMime, tamanoBytes: archivo.length })
      .expect(201);
    const url = new URL(body.subida.url);
    await http()
      .put(url.pathname + url.search)
      .set(body.subida.cabeceras)
      .send(archivo)
      .expect(200);
    return http()
      .post(`/api/danos/${reporteId}/fotos/${body.id}/confirmar`)
      .set(como(coordinador.token))
      .expect(estado);
  }

  /** Un daño valorado sobre un turno ya jugado; devuelve la deuda. */
  async function deudaPorDano(nombre: string, hora: string, valor = 100_000) {
    const cliente = await turnoPagado(nombre, '2027-03-11', hora);
    fijarReloj(cliente.reserva.fin, 10 * MINUTO);
    const { body: reporte } = await reportar(cliente.reserva.id).expect(201);
    const { body } = await http()
      .post(`/api/danos/${reporte.id}/valorar`)
      .set(como(admin.token))
      .send({ valor })
      .expect(200);
    return { ...cliente, deudaId: body.deudaId as string };
  }

  // -------------------------------------------------------------
  describe('agenda y asistencia', () => {
    it('el coordinador ve quién tiene cada cancha; el cliente no ve la agenda', async () => {
      const ana = await turnoPagado('Ana Agenda', '2027-03-10', '18:00');

      const { body } = await http()
        .get('/api/agenda?fecha=2027-03-10')
        .set(como(coordinador.token))
        .expect(200);

      expect(body.reservas).toContainEqual(
        expect.objectContaining({
          id: ana.reserva.id,
          hora: '18:00',
          estado: 'confirmada',
          recurso: { id: cancha, nombre: 'F5 - Asistencia' },
          cliente: { nombre: 'Ana Agenda', telefono: null },
          asistencia: {
            marcadaEn: null,
            marcadaPor: null,
            puedeMarcar: { llego: false, noLlego: false },
          },
        }),
      );
      await http().get('/api/agenda').set(como(ana.token)).expect(403);
    });

    it('se marca durante el turno; "no llegó" solo después de los 15 minutos', async () => {
      const beto = await turnoPagado('Beto', '2027-03-10', '19:00');
      const { inicio } = beto.reserva;

      fijarReloj(inicio, -MINUTO);
      expect(
        (await marcar(coordinador.token, beto.reserva.id, true).expect(422))
          .body.regla,
      ).toBe('turno_no_empieza');

      fijarReloj(inicio, 5 * MINUTO);
      const { body: llego } = await marcar(
        coordinador.token,
        beto.reserva.id,
        true,
      ).expect(200);
      expect(llego.estado).toBe('asistio');
      expect(
        (await marcar(coordinador.token, beto.reserva.id, false).expect(422))
          .body.regla,
      ).toBe('tolerancia');

      // Se equivocó: a los 20 minutos corrige.
      fijarReloj(inicio, 20 * MINUTO);
      const { body: noLlego } = await marcar(
        coordinador.token,
        beto.reserva.id,
        false,
      ).expect(200);
      expect(noLlego.estado).toBe('no_asistio');

      fijarReloj(beto.reserva.fin, 0);
      expect(
        (await marcar(coordinador.token, beto.reserva.id, true).expect(422))
          .body.regla,
      ).toBe('turno_terminado');

      await marcar(beto.token, beto.reserva.id, true).expect(403);
    });

    it('al terminar el turno sin marcar, la tarea deja asistió', async () => {
      const caro = await turnoPagado('Caro', '2027-03-10', '20:00');
      fijarReloj(caro.reserva.fin, MINUTO);

      expect(
        await prueba.app.get(AsistenciaAutomatica).marcar(),
      ).toBeGreaterThanOrEqual(1);

      const { body } = await http()
        .get('/api/agenda?fecha=2027-03-10')
        .set(como(coordinador.token))
        .expect(200);
      const reserva = body.reservas.find(
        (r: { id: string }) => r.id === caro.reserva.id,
      );
      expect(reserva.estado).toBe('asistio');
      expect(reserva.asistencia.marcadaPor).toBeNull();
    });
  });

  // -------------------------------------------------------------
  describe('daños', () => {
    it('se reporta solo al terminar el turno, hasta 24 horas, y no si el cliente no llegó', async () => {
      const dani = await turnoPagado('Dani', '2027-03-11', '06:00');

      fijarReloj(dani.reserva.inicio, 30 * MINUTO);
      expect((await reportar(dani.reserva.id).expect(422)).body.regla).toBe(
        'turno_en_curso',
      );
      fijarReloj(dani.reserva.fin, 24 * HORA);
      expect((await reportar(dani.reserva.id).expect(422)).body.regla).toBe(
        'plazo_vencido',
      );

      const eli = await turnoPagado('Eli', '2027-03-11', '07:00');
      fijarReloj(eli.reserva.inicio, 20 * MINUTO);
      await marcar(coordinador.token, eli.reserva.id, false).expect(200);
      fijarReloj(eli.reserva.fin, MINUTO);
      expect((await reportar(eli.reserva.id).expect(422)).body.regla).toBe(
        'no_asistio',
      );

      await reportar(eli.reserva.id, admin.token).expect(403);
    });

    it('las fotos se suben con URL firmada, se verifican y se ven con un enlace temporal', async () => {
      const fer = await turnoPagado('Fer', '2027-03-11', '08:00');
      fijarReloj(fer.reserva.fin, 10 * MINUTO);
      const { body: reporte } = await reportar(fer.reserva.id).expect(201);
      expect(reporte).toMatchObject({
        estado: 'pendiente_valoracion',
        reportadoPor: 'Coordinadora',
        cliente: { nombre: 'Fer' },
        fotos: [],
      });

      const { body: foto } = await subirFoto(reporte.id, PNG, 200);
      expect(foto).toMatchObject({
        tipoMime: 'image/png',
        tamanoBytes: PNG.length,
      });

      const { body: visto } = await http()
        .get(`/api/danos/${reporte.id}`)
        .set(como(admin.token))
        .expect(200);
      expect(visto.fotos).toHaveLength(1);
      const enlace = new URL(visto.fotos[0].url);
      const descarga = await http()
        .get(enlace.pathname + enlace.search)
        .buffer(true)
        .parse((res, listo) => {
          const partes: Buffer[] = [];
          res.on('data', (parte: Buffer) => partes.push(parte));
          res.on('end', () => listo(null, Buffer.concat(partes)));
        })
        .expect(200);
      expect(Buffer.compare(descarga.body as Buffer, PNG)).toBe(0);

      // Sin firma no hay foto.
      await http()
        .get(
          `${enlace.pathname}?key=${encodeURIComponent(enlace.searchParams.get('key')!)}`,
        )
        .expect(403);
    });

    it('rechaza una foto que no es del tipo declarado y una que no se subió', async () => {
      const gabi = await turnoPagado('Gabi', '2027-03-11', '09:00');
      fijarReloj(gabi.reserva.fin, 10 * MINUTO);
      const { body: reporte } = await reportar(gabi.reserva.id).expect(201);

      // Dice ser JPEG pero los bytes son de un PNG.
      const { body: falsa } = await subirFoto(
        reporte.id,
        PNG,
        422,
        'image/jpeg',
      );
      expect(falsa.regla).toBe('foto_invalida');
      expect(
        prueba.almacen.keys().filter((k) => k.startsWith(reporte.id)),
      ).toEqual([]);

      const { body: pedida } = await http()
        .post(`/api/danos/${reporte.id}/fotos`)
        .set(como(coordinador.token))
        .send({ tipoMime: 'image/png', tamanoBytes: 1000 })
        .expect(201);
      const { body: sinSubir } = await http()
        .post(`/api/danos/${reporte.id}/fotos/${pedida.id}/confirmar`)
        .set(como(coordinador.token))
        .expect(422);
      expect(sinSubir.regla).toBe('foto_no_subida');

      // Una pendiente que nadie confirma se borra a las 3 horas.
      fijarReloj(gabi.reserva.fin, 2 * HORA);
      await prueba.app.get(TareasDeudas).limpiarFotos();
      expect(
        (
          await prueba.pg.query(
            'select 1 from evidencias_dano where reporte_id = $1',
            [reporte.id],
          )
        ).rows,
      ).toHaveLength(1);
      fijarReloj(gabi.reserva.fin, 3 * HORA + 15 * MINUTO);
      await prueba.app.get(TareasDeudas).limpiarFotos();
      const { rows } = await prueba.pg.query(
        'select 1 from evidencias_dano where reporte_id = $1',
        [reporte.id],
      );
      expect(rows).toEqual([]);
    });

    it('máximo 5 fotos por reporte, y solo quien lo hizo las sube', async () => {
      const hugo = await turnoPagado('Hugo', '2027-03-11', '10:00');
      fijarReloj(hugo.reserva.fin, 10 * MINUTO);
      const { body: reporte } = await reportar(hugo.reserva.id).expect(201);
      const pedir = (token = coordinador.token) =>
        http()
          .post(`/api/danos/${reporte.id}/fotos`)
          .set(como(token))
          .send({ tipoMime: 'image/webp', tamanoBytes: 2048 });

      for (let i = 0; i < 5; i++) await pedir().expect(201);
      expect((await pedir().expect(422)).body.regla).toBe('maximo_fotos');

      const otro = await prueba.crearUsuario('Otro coord', 'coordinador');
      await pedir(otro.token).expect(404);
      await http()
        .get(`/api/danos/${reporte.id}`)
        .set(como(otro.token))
        .expect(404);
      await http()
        .post(`/api/danos/${reporte.id}/fotos`)
        .set(como(coordinador.token))
        .send({ tipoMime: 'image/gif', tamanoBytes: 10 })
        .expect(400);
      await http()
        .post(`/api/danos/${reporte.id}/fotos`)
        .set(como(coordinador.token))
        .send({ tipoMime: 'image/png', tamanoBytes: 6 * 1024 * 1024 })
        .expect(400);
    });

    it('el admin valora una vez y nace una deuda a 72 horas; o descarta y no hay deuda', async () => {
      const ines = await turnoPagado('Ines', '2027-03-11', '11:00');
      fijarReloj(ines.reserva.fin, 10 * MINUTO);
      const { body: reporte } = await reportar(ines.reserva.id).expect(201);

      await http()
        .post(`/api/danos/${reporte.id}/valorar`)
        .set(como(coordinador.token))
        .send({ valor: 150_000 })
        .expect(403);
      const { body: valorado } = await http()
        .post(`/api/danos/${reporte.id}/valorar`)
        .set(como(admin.token))
        .send({ valor: 150_000 })
        .expect(200);
      expect(valorado).toMatchObject({ estado: 'valorado', valor: 150_000 });
      expect(
        (
          await http()
            .post(`/api/danos/${reporte.id}/valorar`)
            .set(como(admin.token))
            .send({ valor: 99_000 })
            .expect(422)
        ).body.regla,
      ).toBe('ya_revisado');

      const { body: deudas } = await http()
        .get('/api/deudas/mias')
        .set(como(ines.token))
        .expect(200);
      expect(deudas).toEqual([
        expect.objectContaining({
          id: valorado.deudaId,
          monto: 150_000,
          multa: 0,
          total: 150_000,
          estado: 'pendiente',
          venceEn: new Date(
            prueba.reloj.ahora().getTime() + 72 * HORA,
          ).toISOString(),
          reporte: { id: reporte.id, descripcion: 'Red del arco rota' },
        }),
      ]);

      const juan = await turnoPagado('Juan', '2027-03-11', '12:00');
      fijarReloj(juan.reserva.fin, 10 * MINUTO);
      const { body: otro } = await reportar(juan.reserva.id).expect(201);
      const { body: descartado } = await http()
        .post(`/api/danos/${otro.id}/descartar`)
        .set(como(admin.token))
        .expect(200);
      expect(descartado).toMatchObject({ estado: 'descartado', deudaId: null });
      await http()
        .post(`/api/danos/${otro.id}/fotos`)
        .set(como(coordinador.token))
        .send({ tipoMime: 'image/png', tamanoBytes: 10 })
        .expect(422);
    });
  });

  // -------------------------------------------------------------
  describe('deudas', () => {
    it('al vencer se suma la multa del 20 %, bloquea reservar y se paga por el total', async () => {
      const kata = await deudaPorDano('Kata', '13:00', 100_000);
      fijarReloj(kata.reserva.fin, 10 * MINUTO + 72 * HORA);

      await prueba.app.get(TareasDeudas).aplicarMultas();
      const { body: deuda } = await http()
        .get(`/api/deudas/${kata.deudaId}`)
        .set(como(kata.token))
        .expect(200);
      expect(deuda).toMatchObject({
        multa: 20_000,
        total: 120_000,
        estado: 'vencida',
      });

      const bloqueada = await http()
        .post('/api/reservas')
        .set(como(kata.token))
        .send({
          recursoId: cancha,
          fecha: '2027-03-20',
          hora: '10:00',
          horas: 1,
        })
        .expect(422);
      expect(bloqueada.body.regla).toBe('deuda_vencida');

      const pago = await iniciarPago(kata.token, { deudaId: kata.deudaId });
      expect(pago.monto).toBe(120_000);
      const { body: aprobado } = await simularAprobado(kata.token, pago.pagoId);
      expect(aprobado).toMatchObject({
        estado: 'aprobado',
        deuda: { id: kata.deudaId, pagada: true },
      });

      await http()
        .post('/api/reservas')
        .set(como(kata.token))
        .send({
          recursoId: cancha,
          fecha: '2027-03-20',
          hora: '10:00',
          horas: 1,
        })
        .expect(201);
      expect(
        (
          await http()
            .post('/api/pagos')
            .set(como(kata.token))
            .set('Idempotency-Key', randomUUID())
            .send({ deudaId: kata.deudaId })
            .expect(422)
        ).body.regla,
      ).toBe('ya_pagada');
    });

    it('si empezó a pagar antes del vencimiento, se salda sin multa', async () => {
      const leo = await deudaPorDano('Leo', '14:00', 100_000);
      fijarReloj(leo.reserva.fin, 10 * MINUTO + 72 * HORA - MINUTO);
      const pago = await iniciarPago(leo.token, { deudaId: leo.deudaId });

      // Mientras paga, vence y la tarea aplica la multa.
      fijarReloj(leo.reserva.fin, 10 * MINUTO + 72 * HORA + 5 * MINUTO);
      await prueba.app.get(TareasDeudas).aplicarMultas();
      await simularAprobado(leo.token, pago.pagoId);

      const { body } = await http()
        .get(`/api/deudas/${leo.deudaId}`)
        .set(como(leo.token))
        .expect(200);
      expect(body).toMatchObject({
        estado: 'pagada',
        multa: 0,
        total: 100_000,
      });
    });

    it('un cobro empezado después del vencimiento, sin la multa, se reembolsa', async () => {
      const lu = await deudaPorDano('Lu', '17:00', 100_000);
      // Venció hace un minuto y la tarea aún no corre.
      fijarReloj(lu.reserva.fin, 10 * MINUTO + 72 * HORA + MINUTO);
      const pago = await iniciarPago(lu.token, { deudaId: lu.deudaId });
      expect(pago.monto).toBe(100_000);

      await prueba.app.get(TareasDeudas).aplicarMultas();
      const { body } = await simularAprobado(lu.token, pago.pagoId);
      expect(body).toMatchObject({
        requiereReembolso: true,
        motivoReembolso: 'monto_desactualizado',
        deuda: { pagada: false },
      });

      // Al volver a pagar, el cobro es por el total con la multa.
      expect((await iniciarPago(lu.token, { deudaId: lu.deudaId })).monto).toBe(
        120_000,
      );
    });

    it('el admin registra un pago en efectivo; si después se aprueba el cobro en línea, se reembolsa', async () => {
      const mona = await deudaPorDano('Mona', '15:00', 80_000);
      const pago = await iniciarPago(mona.token, { deudaId: mona.deudaId });

      await http()
        .post(`/api/deudas/${mona.deudaId}/pago-efectivo`)
        .set(como(mona.token))
        .expect(403);
      const { body } = await http()
        .post(`/api/deudas/${mona.deudaId}/pago-efectivo`)
        .set(como(admin.token))
        .expect(200);
      expect(body).toMatchObject({ estado: 'pagada', total: 80_000 });
      await http()
        .post(`/api/deudas/${mona.deudaId}/pago-efectivo`)
        .set(como(admin.token))
        .expect(409);

      const { body: tardio } = await simularAprobado(mona.token, pago.pagoId);
      expect(tardio).toMatchObject({
        requiereReembolso: true,
        motivoReembolso: 'deuda_ya_pagada',
      });
      await prueba.app.get(ReembolsosService).ejecutarPendientes();
      const { rows } = await prueba.pg.query<{
        proveedor: string;
        estado: string;
        tipo: string;
      }>(
        `select tipo, proveedor, estado from pagos
         where deuda_id = $1 order by creado_en, tipo`,
        [mona.deudaId],
      );
      expect(rows).toEqual(
        expect.arrayContaining([
          { tipo: 'cobro', proveedor: 'efectivo', estado: 'aprobado' },
          { tipo: 'reembolso', proveedor: 'simulada', estado: 'aprobado' },
        ]),
      );
    });

    it('cada quien ve sus deudas; el admin las ve todas y filtra por estado', async () => {
      const nico = await deudaPorDano('Nico', '16:00', 50_000);
      const otro = await prueba.crearUsuario('Sin deudas');

      await http()
        .get(`/api/deudas/${nico.deudaId}`)
        .set(como(otro.token))
        .expect(404);
      await http().get('/api/deudas').set(como(nico.token)).expect(403);
      const { body } = await http()
        .get('/api/deudas?estado=pendiente')
        .set(como(admin.token))
        .expect(200);
      expect(body.map((d: { id: string }) => d.id)).toContain(nico.deudaId);
      expect(
        body.every((d: { estado: string }) => d.estado === 'pendiente'),
      ).toBe(true);
      // El admin ve a quién cobrarle.
      const deNico = body.find((d: { id: string }) => d.id === nico.deudaId);
      expect(deNico.cliente).toEqual({
        id: nico.id,
        nombre: expect.any(String),
      });
    });
  });
});
