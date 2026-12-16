import { randomBytes, randomUUID } from 'node:crypto';
import request from 'supertest';
import { WebhookEndpoints } from '@nestjs/webhooks';
import { signWebhook } from '@nestjs/webhooks/testing';
import {
  type PayloadDe,
  TEMAS,
  TIPOS_DE_EVENTO,
} from '../src/comun/avisos/contrato.js';
import { DestinoDeNotificaciones } from '../src/comun/avisos/destino-notificaciones.js';
import { DESTINO_NOTIFICACIONES } from '../src/comun/avisos/notificador.js';
import { type AppDePrueba, crearAppDePrueba } from './soporte/app-de-prueba.js';

/**
 * Paso 23: el servicio de notificaciones recibe los eventos del monolito
 * como webhooks firmados (Standard Webhooks). Aquí se le habla directo,
 * como lo haría el monolito, y se revisa del lado del monolito que el
 * destino quede registrado como dice el entorno.
 */
const SECRETO = process.env.NOTIFICACIONES_SECRETO!;
const alfabetico = (a: string, b: string) => a.localeCompare(b);
const AHORA = new Date('2027-03-10T15:00:00Z');

function deudaCreada(deudaId: string): PayloadDe<typeof TEMAS.deudaCreada> {
  return {
    deudaId,
    cliente: { nombre: 'Lu', email: 'lu@prueba.co' },
    deuda: {
      descripcion: 'Red del arco rota',
      cancha: 'F5 - Servicio',
      monto: 100_000,
      multa: 20_000,
      venceEn: '2027-03-14T15:00:00.000Z',
      zona: 'America/Bogota',
    },
  };
}

describe('Servicio de notificaciones (e2e)', () => {
  let prueba: AppDePrueba;
  const servicio = () => prueba.servicio.getHttpServer();

  beforeAll(async () => {
    prueba = await crearAppDePrueba();
    prueba.reloj.fijo = AHORA;
  });

  afterAll(() => prueba.cerrar());

  /** Envía un evento firmado, como el monolito. */
  function enviar(
    type: string,
    data: object,
    opciones: { id?: string; secreto?: string; timestamp?: Date } = {},
  ) {
    const { body, headers } = signWebhook({
      scheme: 'standard',
      secret: opciones.secreto ?? SECRETO,
      payload: { type, timestamp: new Date().toISOString(), data },
      id: opciones.id,
      timestamp: opciones.timestamp,
    });
    return request(servicio()).post('/eventos').set(headers).send(body);
  }

  const enOutbox = async (clave: string) =>
    (
      await prueba.pg.query<{ topic: string }>(
        `select topic from notificaciones_outbox.messages
         where key = $1 order by seq`,
        [clave],
      )
    ).rows.map((m) => m.topic);

  const recordatorio = async (referenciaId: string) =>
    (
      await prueba.pg.query<{ estado: string }>(
        `select estado from notificaciones_recordatorios
         where referencia_id = $1`,
        [referenciaId],
      )
    ).rows.map((r) => r.estado);

  it('responde sus sondeos de salud', async () => {
    await request(servicio()).get('/health').expect(200, { status: 'ok' });
    await request(servicio()).get('/ready').expect(200);
  });

  it('guarda un evento firmado en su outbox, una sola vez aunque llegue repetido', async () => {
    const deudaId = randomUUID();
    const id = `msg_${randomUUID()}`;

    await enviar(TEMAS.deudaCreada, deudaCreada(deudaId), { id }).expect(204);
    // El monolito reintenta si no recibió respuesta: el mismo id responde
    // bien y no se guarda otra vez.
    await enviar(TEMAS.deudaCreada, deudaCreada(deudaId), { id }).expect(204);
    expect(await enOutbox(deudaId)).toEqual(['deuda.creada']);

    await prueba.entregarCorreos();
    expect(await recordatorio(deudaId)).toEqual(['pendiente']);
    prueba.correos.assertSent({
      to: 'lu@prueba.co',
      subject: 'Tienes un cobro por un daño',
    });
  });

  it('rechaza un evento sin firma, con otra firma o viejo, sin guardarlo', async () => {
    const deudaId = randomUUID();
    const otroSecreto = `whsec_${randomBytes(32).toString('base64')}`;

    await request(servicio())
      .post('/eventos')
      .send({ type: TEMAS.deudaCreada, data: deudaCreada(deudaId) })
      .expect(401);
    await enviar(TEMAS.deudaCreada, deudaCreada(deudaId), {
      secreto: otroSecreto,
    }).expect(401);
    await enviar(TEMAS.deudaCreada, deudaCreada(deudaId), {
      timestamp: new Date(Date.now() - 10 * 60_000),
    }).expect(401);

    expect(await enOutbox(deudaId)).toEqual([]);
  });

  it('rechaza con 422 un tipo que no conoce, para que el monolito lo reintente', async () => {
    const deudaId = randomUUID();
    await enviar('deuda.inventada', { deudaId }).expect(422);
    expect(await enOutbox(deudaId)).toEqual([]);
  });

  it('rechaza datos que no cumplen el contrato, sin mostrar sus valores, y acepta el reintento corregido', async () => {
    const deudaId = randomUUID();
    const id = `msg_${randomUUID()}`;
    const malo = deudaCreada(deudaId);
    const { deuda } = malo;

    const respuesta = await enviar(
      TEMAS.deudaCreada,
      {
        ...malo,
        cliente: { nombre: 'Lu' },
        deuda: { ...deuda, monto: -5, venceEn: 'el martes' },
      },
      { id },
    ).expect(422);
    expect(
      (respuesta.body as { problemas: string[] }).problemas.toSorted(
        alfabetico,
      ),
    ).toEqual([
      'cliente.email: invalid_type',
      'deuda.monto: too_small',
      'deuda.venceEn: invalid_format',
    ]);
    expect(respuesta.text).not.toContain('el martes');
    expect(await enOutbox(deudaId)).toEqual([]);

    // El rechazo no marcó el id como recibido: el mismo mensaje, ya bien
    // formado, se guarda.
    await enviar(TEMAS.deudaCreada, malo, { id }).expect(204);
    expect(await enOutbox(deudaId)).toEqual(['deuda.creada']);
  });

  it('guarda solo los campos del contrato: los que no conoce se descartan', async () => {
    const deudaId = randomUUID();
    await enviar(TEMAS.deudaCreada, {
      ...deudaCreada(deudaId),
      campoNuevo: 'de una versión más reciente del monolito',
    }).expect(204);

    const { rows } = await prueba.pg.query<{ payload: object }>(
      `select payload from notificaciones_outbox.messages where key = $1`,
      [deudaId],
    );
    expect(rows[0].payload).toEqual(deudaCreada(deudaId));
  });

  it('no depende del orden: una deuda pagada antes de que llegue su creación no recibe recordatorio', async () => {
    const deudaId = randomUUID();
    await enviar(TEMAS.deudaPagada, { deudaId }).expect(204);
    await prueba.entregarCorreos();
    expect(await recordatorio(deudaId)).toEqual(['anulado']);

    await enviar(TEMAS.deudaCreada, deudaCreada(deudaId)).expect(204);
    await prueba.entregarCorreos();
    expect(await recordatorio(deudaId)).toEqual(['anulado']);
  });

  describe('destino en el monolito', () => {
    const endpoints = () => prueba.app.get(WebhookEndpoints);
    const alcance = { tenant: DESTINO_NOTIFICACIONES };

    it('al arrancar queda un destino con todos los eventos y el secreto del entorno', async () => {
      const [destino, ...otros] = await endpoints().list(alcance);
      expect(otros).toEqual([]);
      expect(destino).toMatchObject({
        url: process.env.NOTIFICACIONES_URL ?? 'http://127.0.0.1:3001/eventos',
        enabled: true,
      });
      expect([...destino.eventTypes].sort(alfabetico)).toEqual(
        [...TIPOS_DE_EVENTO].sort(alfabetico),
      );
      expect(await endpoints().getSecret(destino.id, alcance)).toBe(SECRETO);
    });

    it('vuelve a dejarlo como dice el entorno si alguien lo cambió', async () => {
      const [destino] = await endpoints().list(alcance);
      await endpoints().update(
        destino.id,
        { url: 'https://otro.ejemplo.co/eventos', enabled: false },
        alcance,
      );
      await endpoints().rotateSecret(destino.id, { ...alcance, overlap: 0 });

      await prueba.app.get(DestinoDeNotificaciones).sincronizar();

      const [arreglado, ...otros] = await endpoints().list(alcance);
      expect(otros).toEqual([]);
      expect(arreglado).toMatchObject({ id: destino.id, enabled: true });
      expect(arreglado.url).toBe(destino.url);
      expect(await endpoints().getSecret(destino.id, alcance)).toBe(SECRETO);
    });
  });
});
