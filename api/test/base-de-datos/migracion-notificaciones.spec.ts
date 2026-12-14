import type { PGlite } from '@electric-sql/pglite';
import {
  aplicarMigracion,
  crearBaseDePrueba,
  migraciones,
} from '../soporte/base-de-prueba.js';

const MIGRACION = '20261215120000_notificaciones_propias.sql';

/**
 * Paso 22: los recordatorios pasan de marcas en `reservas` y `deudas` a la
 * tabla de notificaciones. La migración copia los que ya estaban por
 * salir, con las mismas condiciones que usaba la tarea, y quita las marcas.
 */
describe('Migración: notificaciones con datos propios', () => {
  let db: PGlite;
  const ids: Record<string, string> = {};

  beforeAll(async () => {
    expect(migraciones()).toContain(MIGRACION);
    db = await crearBaseDePrueba({ antesDe: MIGRACION });

    const {
      rows: [ana],
    } = await db.query<{ id: string }>(
      `insert into auth.users (email, raw_user_meta_data)
       values ('ana@prueba.co', '{"nombre": "Ana"}') returning id`,
    );
    const {
      rows: [cancha],
    } = await db.query<{ id: string }>(
      `insert into recursos (sede_id, tipo_recurso_id, nombre)
       select s.id, t.id, 'Cancha Migración'
       from sedes s, tipos_recurso t
       where s.nombre = 'Sede Principal' and t.codigo = 'futbol_5'
       returning id`,
    );
    const reserva = async (
      nombre: string,
      datos: {
        estado: string;
        inicioEnHoras: number;
        creadaHaceHoras: number;
        pagoVenceEnMinutos?: number;
        yaRecordada?: boolean;
      },
    ) => {
      const { rows } = await db.query<{ id: string }>(
        `insert into reservas
           (cliente_id, recurso_id, inicio, fin, estado, precio_recurso,
            precio_alquileres, pago_vence_en, creado_en, recordatorio_pago_en,
            asistencia_marcada_en)
         values ($1, $2,
                 now() + make_interval(hours => $3),
                 now() + make_interval(hours => $3 + 1),
                 $4::text, 100000, 15000,
                 now() + make_interval(mins => $5),
                 now() - make_interval(hours => $6),
                 case when $7 then now() end,
                 case when $4::text = 'asistio' then now() end)
         returning id`,
        [
          ana.id,
          cancha.id,
          datos.inicioEnHoras,
          datos.estado,
          datos.pagoVenceEnMinutos ?? null,
          datos.creadaHaceHoras,
          datos.yaRecordada ?? false,
        ],
      );
      ids[nombre] = rows[0].id;
      return rows[0].id;
    };

    await reserva('porPagar', {
      estado: 'pendiente_pago',
      inicioEnHoras: 48,
      creadaHaceHoras: 1,
      pagoVenceEnMinutos: 10,
    });
    await reserva('yaRecordada', {
      estado: 'pendiente_pago',
      inicioEnHoras: 50,
      creadaHaceHoras: 1,
      pagoVenceEnMinutos: 10,
      yaRecordada: true,
    });
    await reserva('porJugar', {
      estado: 'confirmada',
      inicioEnHoras: 24,
      creadaHaceHoras: 1,
    });
    // Hecha una hora antes del turno: no hubo tiempo de avisar.
    await reserva('sinTiempo', {
      estado: 'confirmada',
      inicioEnHoras: 1,
      creadaHaceHoras: 0,
    });
    const jugada = await reserva('jugada', {
      estado: 'asistio',
      inicioEnHoras: -5,
      creadaHaceHoras: 30,
    });
    const deuda = async (nombre: string, pagada: boolean) => {
      const { rows } = await db.query<{ id: string }>(
        `with r as (
           insert into reportes_dano (reserva_id, reportado_por, descripcion, estado, valor)
           values ($1, $2, 'Red rota', 'valorado', 50000) returning id
         )
         insert into deudas (cliente_id, reporte_dano_id, monto, vence_en, pagada_en)
         select $2, id, 50000, now() + interval '72 hours',
                case when $3 then now() end
         from r returning id`,
        [jugada, ana.id, pagada],
      );
      ids[nombre] = rows[0].id;
    };
    await deuda('deudaPorPagar', false);
    await deuda('deudaPagada', true);

    await aplicarMigracion(db, MIGRACION);
  });

  afterAll(async () => {
    await db.close();
  });

  it('copia solo los recordatorios que estaban por salir', async () => {
    const { rows } = await db.query<{ tipo: string; referencia_id: string }>(
      `select tipo, referencia_id from notificaciones_recordatorios
       order by tipo`,
    );
    expect(rows).toEqual([
      { tipo: 'deuda', referencia_id: ids.deudaPorPagar },
      { tipo: 'pago', referencia_id: ids.porPagar },
      { tipo: 'turno', referencia_id: ids.porJugar },
    ]);
  });

  it('cada recordatorio lleva el cliente, los datos y su ventana', async () => {
    const { rows } = await db.query<{
      tipo: string;
      estado: string;
      cliente_nombre: string;
      cliente_email: string;
      datos: Record<string, unknown>;
      minutos_de_ventana: number;
    }>(
      `select tipo, estado, cliente_nombre, cliente_email, datos,
              extract(epoch from vigente_hasta - enviar_desde) / 60 as minutos_de_ventana
       from notificaciones_recordatorios order by tipo`,
    );
    for (const fila of rows) {
      expect(fila).toMatchObject({
        estado: 'pendiente',
        cliente_nombre: 'Ana',
        cliente_email: 'ana@prueba.co',
      });
    }
    const [deuda, pago, turno] = rows;
    expect(Number(deuda.minutos_de_ventana)).toBe(24 * 60);
    expect(Number(pago.minutos_de_ventana)).toBe(15);
    expect(Number(turno.minutos_de_ventana)).toBe(120);
    expect(deuda.datos).toMatchObject({
      descripcion: 'Red rota',
      cancha: 'Cancha Migración',
      monto: 50000,
      multa: 0,
      zona: 'America/Bogota',
    });
    expect(pago.datos).toMatchObject({
      cancha: 'Cancha Migración',
      deporte: expect.any(String),
      total: 115000,
      zona: 'America/Bogota',
    });
    // Las fechas del JSON se leen con `new Date()`, como las del evento.
    expect(new Date(turno.datos.inicio as string).getTime()).not.toBeNaN();
  });

  it('quita las marcas viejas de reservas y deudas', async () => {
    const { rows } = await db.query(
      `select 1 from information_schema.columns
       where table_schema = 'public' and column_name like 'recordatorio%'`,
    );
    expect(rows).toEqual([]);
  });
});
