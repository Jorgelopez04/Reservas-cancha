import type { PGlite } from '@electric-sql/pglite';
import {
  codigoDeError,
  crearBaseDePrueba,
  ERRORES_PG,
} from '../soporte/base-de-prueba.js';

/**
 * Prueba la migración del modelo inicial sobre un PostgreSQL real (PGlite):
 * datos iniciales, trigger de perfiles y restricciones del núcleo.
 */
describe('Migración: modelo inicial', () => {
  let db: PGlite;

  beforeAll(async () => {
    db = await crearBaseDePrueba();
  });

  afterAll(async () => {
    await db.close();
  });

  // -------------------------------------------------------------
  // Ayudas
  // -------------------------------------------------------------
  async function crearUsuario(metadatos: Record<string, unknown> = {}) {
    const { rows } = await db.query<{ id: string }>(
      `insert into auth.users (email, raw_user_meta_data)
       values ($1, $2) returning id`,
      [`${crypto.randomUUID()}@prueba.co`, JSON.stringify(metadatos)],
    );
    return rows[0].id;
  }

  async function crearRecurso(codigoTipo = 'futbol_5') {
    const { rows } = await db.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select s.id, t.id, $2
       from sedes s, tipos_recurso t
       where s.nombre = 'Sede Principal' and t.codigo = $1
       returning id`,
      [codigoTipo, `Cancha ${crypto.randomUUID()}`],
    );
    return rows[0].id;
  }

  interface DatosReserva {
    clienteId: string;
    recursoId: string;
    inicio: string;
    fin: string;
    estado?: string;
    pagoVenceEn?: string | null;
  }

  function insertarReserva({
    clienteId,
    recursoId,
    inicio,
    fin,
    estado = 'confirmada',
    pagoVenceEn = null,
  }: DatosReserva) {
    return db.query<{ id: string; precio_total: number }>(
      `insert into reservas
         (cliente_id, recurso_id, inicio, fin, estado, precio_recurso, precio_alquileres, pago_vence_en, cancelada_en, asistencia_marcada_en)
       values ($1, $2, $3, $4, $5::text, 100000, 15000, $6,
               case when $5::text = 'cancelada' then now() end,
               case when $5::text in ('asistio', 'no_asistio') then now() end)
       returning id, precio_total`,
      [clienteId, recursoId, inicio, fin, estado, pagoVenceEn],
    );
  }

  // Horas en Bogotá (UTC-5) para que los datos se lean como en el negocio.
  const hora = (h: number) =>
    `2027-01-15T${String(h).padStart(2, '0')}:00:00-05:00`;

  // -------------------------------------------------------------
  // Datos iniciales
  // -------------------------------------------------------------
  describe('datos iniciales', () => {
    it('crea los 6 deportes', async () => {
      const { rows } = await db.query<{ codigo: string }>(
        'select codigo from tipos_recurso order by codigo',
      );

      expect(rows.map((r) => r.codigo)).toEqual([
        'baloncesto',
        'futbol_11',
        'futbol_5',
        'futbol_7',
        'tenis',
        'voleibol',
      ]);
    });

    it('crea las 12 tarifas con los precios decididos', async () => {
      const { rows } = await db.query<{
        codigo: string;
        tipo_dia: string;
        precio_hora: number;
      }>(
        `select t.codigo, f.tipo_dia, f.precio_hora
         from tarifas f join tipos_recurso t on t.id = f.tipo_recurso_id`,
      );

      expect(rows).toHaveLength(12);
      expect(rows).toContainEqual({
        codigo: 'futbol_11',
        tipo_dia: 'fin_de_semana_festivo',
        precio_hora: 380000,
      });
      expect(rows).toContainEqual({
        codigo: 'tenis',
        tipo_dia: 'entre_semana',
        precio_hora: 45000,
      });
    });

    it('crea el catálogo de alquileres: balón 10.000 y petos 5.000', async () => {
      const { rows } = await db.query<{ codigo: string; precio: number }>(
        'select codigo, precio from catalogo_alquiler order by codigo',
      );

      expect(rows).toEqual([
        { codigo: 'balon', precio: 10000 },
        { codigo: 'petos', precio: 5000 },
      ]);
    });

    it('crea una sede con horario de 6:00 a 23:00 en Bogotá', async () => {
      const { rows } = await db.query(
        'select hora_apertura, hora_cierre, zona_horaria from sedes',
      );

      expect(rows).toEqual([
        {
          hora_apertura: '06:00:00',
          hora_cierre: '23:00:00',
          zona_horaria: 'America/Bogota',
        },
      ]);
    });
  });

  // -------------------------------------------------------------
  // Perfiles
  // -------------------------------------------------------------
  describe('perfiles', () => {
    it('crea el perfil como cliente al registrarse un usuario', async () => {
      const id = await crearUsuario({ nombre: 'Ana' });

      const { rows } = await db.query(
        'select nombre, rol from perfiles where id = $1',
        [id],
      );

      expect(rows).toEqual([{ nombre: 'Ana', rol: 'cliente' }]);
    });

    it('ignora un rol enviado en los metadatos del registro', async () => {
      const id = await crearUsuario({ nombre: 'Intruso', rol: 'admin' });

      const { rows } = await db.query<{ rol: string }>(
        'select rol from perfiles where id = $1',
        [id],
      );

      expect(rows[0].rol).toBe('cliente');
    });

    it('rechaza un rol que no existe', async () => {
      const id = await crearUsuario();

      expect(
        await codigoDeError(
          db.query(`update perfiles set rol = 'superadmin' where id = $1`, [
            id,
          ]),
        ),
      ).toBe(ERRORES_PG.check);
    });
  });

  // -------------------------------------------------------------
  // Reservas
  // -------------------------------------------------------------
  describe('reservas sin solape', () => {
    let clienteId: string;

    beforeAll(async () => {
      clienteId = await crearUsuario();
    });

    it('rechaza una reserva que se cruza con otra en el mismo recurso', async () => {
      const recursoId = await crearRecurso();
      await insertarReserva({
        clienteId,
        recursoId,
        inicio: hora(19),
        fin: hora(21),
      });

      expect(
        await codigoDeError(
          insertarReserva({
            clienteId,
            recursoId,
            inicio: hora(20),
            fin: hora(22),
          }),
        ),
      ).toBe(ERRORES_PG.exclusion);
    });

    it('permite reservas contiguas (7-8 y 8-9)', async () => {
      const recursoId = await crearRecurso();
      await insertarReserva({
        clienteId,
        recursoId,
        inicio: hora(7),
        fin: hora(8),
      });

      expect(
        await codigoDeError(
          insertarReserva({
            clienteId,
            recursoId,
            inicio: hora(8),
            fin: hora(9),
          }),
        ),
      ).toBeNull();
    });

    it('permite el mismo horario en otro recurso', async () => {
      const recursoA = await crearRecurso();
      const recursoB = await crearRecurso();
      await insertarReserva({
        clienteId,
        recursoId: recursoA,
        inicio: hora(10),
        fin: hora(11),
      });

      expect(
        await codigoDeError(
          insertarReserva({
            clienteId,
            recursoId: recursoB,
            inicio: hora(10),
            fin: hora(11),
          }),
        ),
      ).toBeNull();
    });

    it.each(['cancelada', 'expirada'])(
      'una reserva %s no ocupa el horario',
      async (estado) => {
        const recursoId = await crearRecurso();
        await insertarReserva({
          clienteId,
          recursoId,
          inicio: hora(15),
          fin: hora(16),
          estado,
        });

        expect(
          await codigoDeError(
            insertarReserva({
              clienteId,
              recursoId,
              inicio: hora(15),
              fin: hora(16),
            }),
          ),
        ).toBeNull();
      },
    );

    it.each(['asistio', 'no_asistio'])(
      'una reserva %s sigue ocupando el horario',
      async (estado) => {
        const recursoId = await crearRecurso();
        await insertarReserva({
          clienteId,
          recursoId,
          inicio: hora(17),
          fin: hora(18),
          estado,
        });

        expect(
          await codigoDeError(
            insertarReserva({
              clienteId,
              recursoId,
              inicio: hora(17),
              fin: hora(18),
            }),
          ),
        ).toBe(ERRORES_PG.exclusion);
      },
    );

    it('una reserva pendiente de pago ocupa el horario', async () => {
      const recursoId = await crearRecurso();
      await insertarReserva({
        clienteId,
        recursoId,
        inicio: hora(12),
        fin: hora(13),
        estado: 'pendiente_pago',
        pagoVenceEn: hora(10),
      });

      expect(
        await codigoDeError(
          insertarReserva({
            clienteId,
            recursoId,
            inicio: hora(12),
            fin: hora(13),
          }),
        ),
      ).toBe(ERRORES_PG.exclusion);
    });

    it('al cancelar una reserva se libera el horario', async () => {
      const recursoId = await crearRecurso();
      const { rows } = await insertarReserva({
        clienteId,
        recursoId,
        inicio: hora(6),
        fin: hora(7),
      });
      await db.query(
        `update reservas set estado = 'cancelada', cancelada_en = now() where id = $1`,
        [rows[0].id],
      );

      expect(
        await codigoDeError(
          insertarReserva({
            clienteId,
            recursoId,
            inicio: hora(6),
            fin: hora(7),
          }),
        ),
      ).toBeNull();
    });

    it('rechaza una reserva cuyo fin no va después del inicio', async () => {
      const recursoId = await crearRecurso();

      expect(
        await codigoDeError(
          insertarReserva({
            clienteId,
            recursoId,
            inicio: hora(9),
            fin: hora(9),
          }),
        ),
      ).toBe(ERRORES_PG.check);
    });

    it('rechaza una reserva pendiente sin fecha límite de pago', async () => {
      const recursoId = await crearRecurso();

      expect(
        await codigoDeError(
          insertarReserva({
            clienteId,
            recursoId,
            inicio: hora(14),
            fin: hora(15),
            estado: 'pendiente_pago',
          }),
        ),
      ).toBe(ERRORES_PG.check);
    });

    it('calcula el precio total como recurso más alquileres', async () => {
      const recursoId = await crearRecurso();
      const { rows } = await insertarReserva({
        clienteId,
        recursoId,
        inicio: hora(20),
        fin: hora(21),
      });

      expect(rows[0].precio_total).toBe(115000);
    });
  });

  // -------------------------------------------------------------
  // Daños, deudas y pagos
  // -------------------------------------------------------------
  describe('daños, deudas y pagos', () => {
    let clienteId: string;
    let coordinadorId: string;
    let reservaId: string;

    beforeAll(async () => {
      clienteId = await crearUsuario();
      coordinadorId = await crearUsuario();
      const recursoId = await crearRecurso();
      const { rows } = await insertarReserva({
        clienteId,
        recursoId,
        inicio: hora(19),
        fin: hora(20),
        estado: 'asistio',
      });
      reservaId = rows[0].id;
    });

    async function crearReporte() {
      const { rows } = await db.query<{ id: string }>(
        `insert into reportes_dano (reserva_id, reportado_por, descripcion)
         values ($1, $2, 'Red del arco rota') returning id`,
        [reservaId, coordinadorId],
      );
      return rows[0].id;
    }

    function insertarEvidencia(reporteId: string, tipoMime = 'image/jpeg') {
      return db.query(
        `insert into evidencias_dano (reporte_id, ruta_storage, tipo_mime, tamano_bytes)
         values ($1, $2, $3, 1000)`,
        [reporteId, `evidencias/${crypto.randomUUID()}.jpg`, tipoMime],
      );
    }

    it('admite hasta 5 fotos por reporte y rechaza la sexta', async () => {
      const reporteId = await crearReporte();
      for (let i = 0; i < 5; i++) {
        await insertarEvidencia(reporteId);
      }

      expect(await codigoDeError(insertarEvidencia(reporteId))).toBe(
        ERRORES_PG.check,
      );
    });

    it('rechaza fotos que no son JPG, PNG o WebP', async () => {
      const reporteId = await crearReporte();

      expect(
        await codigoDeError(insertarEvidencia(reporteId, 'application/pdf')),
      ).toBe(ERRORES_PG.check);
    });

    it('rechaza un reporte valorado sin valor', async () => {
      const reporteId = await crearReporte();

      expect(
        await codigoDeError(
          db.query(
            `update reportes_dano set estado = 'valorado' where id = $1`,
            [reporteId],
          ),
        ),
      ).toBe(ERRORES_PG.check);
    });

    it('permite una sola deuda por reporte', async () => {
      const reporteId = await crearReporte();
      const insertarDeuda = () =>
        db.query(
          `insert into deudas (cliente_id, reporte_dano_id, monto, vence_en)
           values ($1, $2, 50000, now() + interval '72 hours')`,
          [clienteId, reporteId],
        );
      await insertarDeuda();

      expect(await codigoDeError(insertarDeuda())).toBe(ERRORES_PG.unico);
    });

    it('rechaza un pago que no es de una reserva ni de una deuda', async () => {
      expect(
        await codigoDeError(
          db.query(
            `insert into pagos (tipo, monto, referencia)
             values ('cobro', 1000, $1)`,
            [crypto.randomUUID()],
          ),
        ),
      ).toBe(ERRORES_PG.check);
    });

    it('rechaza dos pagos con la misma referencia', async () => {
      const referencia = crypto.randomUUID();
      const insertarPago = () =>
        db.query(
          `insert into pagos (reserva_id, tipo, monto, referencia)
           values ($1, 'cobro', 115000, $2)`,
          [reservaId, referencia],
        );
      await insertarPago();

      expect(await codigoDeError(insertarPago())).toBe(ERRORES_PG.unico);
    });

    it('un cobro admite un solo reembolso, y un reembolso apunta a su cobro', async () => {
      const {
        rows: [cobro],
      } = await db.query<{ id: string }>(
        `insert into pagos (reserva_id, tipo, monto, estado, referencia)
         values ($1, 'cobro', 115000, 'aprobado', $2) returning id`,
        [reservaId, crypto.randomUUID()],
      );
      const reembolsar = (original: string | null) =>
        db.query(
          `insert into pagos (reserva_id, tipo, monto, referencia, pago_original_id)
           values ($1, 'reembolso', 115000, $2, $3)`,
          [reservaId, crypto.randomUUID(), original],
        );

      await reembolsar(cobro.id);
      expect(await codigoDeError(reembolsar(cobro.id))).toBe(ERRORES_PG.unico);
      expect(await codigoDeError(reembolsar(null))).toBe(ERRORES_PG.check);
    });
  });

  it('una reserva cancelada exige la fecha de cancelación, y solo ella la tiene', async () => {
    const recursoId = await crearRecurso();
    const clienteId = await crearUsuario();
    const insertar = (estado: string, canceladaEn: string | null) =>
      db.query(
        `insert into reservas (cliente_id, recurso_id, inicio, fin, estado, precio_recurso, cancelada_en)
         values ($1, $2, $3, $4, $5, 100000, $6)`,
        [clienteId, recursoId, hora(7), hora(8), estado, canceladaEn],
      );

    expect(await codigoDeError(insertar('cancelada', null))).toBe(
      ERRORES_PG.check,
    );
    expect(
      await codigoDeError(insertar('confirmada', new Date().toISOString())),
    ).toBe(ERRORES_PG.check);
  });

  // -------------------------------------------------------------
  // Paso 9: asistencia, fotos y pagos de deudas
  // -------------------------------------------------------------
  describe('asistencia, fotos y pagos de deudas', () => {
    it('una reserva con asistencia marcada exige la fecha de la marca', async () => {
      const recursoId = await crearRecurso();
      const clienteId = await crearUsuario();
      const insertar = (estado: string, marcadaEn: string | null) =>
        db.query(
          `insert into reservas (cliente_id, recurso_id, inicio, fin, estado, precio_recurso, asistencia_marcada_en)
           values ($1, $2, $3, $4, $5, 100000, $6)`,
          [clienteId, recursoId, hora(9), hora(10), estado, marcadaEn],
        );

      expect(await codigoDeError(insertar('no_asistio', null))).toBe(
        ERRORES_PG.check,
      );
      expect(
        await codigoDeError(insertar('confirmada', new Date().toISOString())),
      ).toBe(ERRORES_PG.check);
    });

    it('crea el bucket privado de fotos con su límite de tamaño y tipos', async () => {
      const { rows } = await db.query(
        `select public, file_size_limit, allowed_mime_types
         from storage.buckets where id = 'evidencias-dano'`,
      );
      expect(rows).toEqual([
        {
          public: false,
          file_size_limit: 5242880,
          allowed_mime_types: ['image/jpeg', 'image/png', 'image/webp'],
        },
      ]);
    });

    it('un pago en efectivo exige quién lo registró, y una deuda tiene un solo cobro pendiente', async () => {
      const clienteId = await crearUsuario();
      const adminId = await crearUsuario();
      const recursoId = await crearRecurso();
      const { rows: reserva } = await insertarReserva({
        clienteId,
        recursoId,
        inicio: hora(11),
        fin: hora(12),
        estado: 'asistio',
      });
      const {
        rows: [deuda],
      } = await db.query<{ id: string }>(
        `with r as (
           insert into reportes_dano (reserva_id, reportado_por, descripcion, estado, valor)
           values ($1, $2, 'Daño de prueba', 'valorado', 50000) returning id
         )
         insert into deudas (cliente_id, reporte_dano_id, monto, vence_en)
         select $2, id, 50000, now() + interval '72 hours' from r returning id`,
        [reserva[0].id, clienteId],
      );
      const pagar = (proveedor: string, registradoPor: string | null) =>
        db.query(
          `insert into pagos (deuda_id, tipo, monto, proveedor, referencia, registrado_por)
           values ($1, 'cobro', 50000, $2, $3, $4)`,
          [deuda.id, proveedor, crypto.randomUUID(), registradoPor],
        );

      expect(await codigoDeError(pagar('efectivo', null))).toBe(
        ERRORES_PG.check,
      );
      expect(await codigoDeError(pagar('wompi', adminId))).toBe(
        ERRORES_PG.check,
      );
      await pagar('wompi', null);
      expect(await codigoDeError(pagar('wompi', null))).toBe(ERRORES_PG.unico);
    });
  });

  // -------------------------------------------------------------
  // Paso 10: correos
  // -------------------------------------------------------------
  describe('correos', () => {
    it('crea el esquema del outbox en la versión que pide @nestjs/outbox', async () => {
      const { PostgresOutboxStore } = await import('@nestjs/outbox/postgres');
      const { rows } = await db.query<{ version: number }>(
        'select max(version) as version from nest_outbox.migrations',
      );
      expect(rows[0].version).toBe(PostgresOutboxStore.schemaVersion);
      const { rows: tablas } = await db.query<{ tablename: string }>(
        `select tablename from pg_tables
         where schemaname = 'nest_outbox' and not rowsecurity`,
      );
      expect(tablas).toEqual([]);
    });

    it('los recordatorios viven en la tabla de notificaciones, no en reservas ni deudas', async () => {
      const { rows } = await db.query<{ columna: string }>(
        `select table_name || '.' || column_name as columna
         from information_schema.columns
         where table_schema = 'public' and column_name like 'recordatorio%'`,
      );
      expect(rows).toEqual([]);
    });

    it('un recordatorio por tipo y por reserva o deuda, con su ventana', async () => {
      const recordatorio = (tipo: string, desde: string, hasta: string) =>
        db.query(
          `insert into notificaciones_recordatorios
             (tipo, referencia_id, cliente_nombre, datos, enviar_desde, vigente_hasta)
           values ($1, '00000000-0000-0000-0000-000000000001', 'Ana', '{}', $2, $3)`,
          [tipo, desde, hasta],
        );
      await recordatorio('pago', '2027-01-01T10:00Z', '2027-01-01T10:15Z');
      await expect(
        recordatorio('pago', '2027-01-01T10:00Z', '2027-01-01T10:15Z'),
      ).rejects.toThrow(/uno_por_referencia/);
      await expect(
        recordatorio('turno', '2027-01-01T10:15Z', '2027-01-01T10:00Z'),
      ).rejects.toThrow(/ventana_valida/);
      await expect(
        recordatorio('otro', '2027-01-01T10:00Z', '2027-01-01T10:15Z'),
      ).rejects.toThrow(/tipo_valido/);
    });
  });

  // -------------------------------------------------------------
  // Paso 23: servicio de notificaciones
  // -------------------------------------------------------------
  describe('servicio de notificaciones', () => {
    it('crea los esquemas de webhooks y del outbox del servicio en sus versiones', async () => {
      const { PostgresWebhookStore } =
        await import('@nestjs/webhooks/postgres');
      const { PostgresOutboxStore } = await import('@nestjs/outbox/postgres');
      const version = async (esquema: string) =>
        (
          await db.query<{ version: number }>(
            `select max(version) as version from ${esquema}.migrations`,
          )
        ).rows[0].version;
      expect(await version('nest_webhooks')).toBe(
        PostgresWebhookStore.schemaVersion,
      );
      expect(await version('notificaciones_outbox')).toBe(
        PostgresOutboxStore.schemaVersion,
      );
      const { rows: tablas } = await db.query<{ tablename: string }>(
        `select tablename from pg_tables
         where schemaname in ('nest_webhooks', 'notificaciones_outbox')
           and not rowsecurity`,
      );
      expect(tablas).toEqual([]);
    });

    it('un recordatorio sin datos solo puede estar anulado', async () => {
      const anulado = (estado: string) =>
        db.query(
          `insert into notificaciones_recordatorios (tipo, referencia_id, estado)
           values ('deuda', gen_random_uuid(), $1)`,
          [estado],
        );
      await expect(anulado('anulado')).resolves.toBeDefined();
      await expect(anulado('pendiente')).rejects.toThrow(/datos_completos/);
    });
  });

  // -------------------------------------------------------------
  // Seguridad
  // -------------------------------------------------------------
  it('activa RLS en todas las tablas públicas', async () => {
    const { rows } = await db.query<{ tablename: string }>(
      `select tablename from pg_tables
       where schemaname = 'public' and not rowsecurity`,
    );

    expect(rows).toEqual([]);
  });
});
