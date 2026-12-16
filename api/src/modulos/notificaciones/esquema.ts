import {
  jsonb,
  pgTable,
  text,
  timestamp,
  unique,
  uuid,
} from 'drizzle-orm/pg-core';

/**
 * Las tablas de notificaciones. Son suyas: ningún otro módulo las lee ni
 * las escribe, y notificaciones no lee las de los demás. Cuando se separe
 * como servicio, se lleva estas tablas.
 */

const marcaDeTiempo = (nombre: string) =>
  timestamp(nombre, { withTimezone: true, mode: 'date' });

export const TIPOS_RECORDATORIO = ['pago', 'turno', 'deuda'] as const;
export type TipoRecordatorio = (typeof TIPOS_RECORDATORIO)[number];

export const ESTADOS_RECORDATORIO = [
  'pendiente',
  'enviado',
  'anulado',
] as const;

export const notificacionesRecordatorios = pgTable(
  'notificaciones_recordatorios',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    tipo: text('tipo', { enum: TIPOS_RECORDATORIO }).notNull(),
    /** La reserva o la deuda, sin llave foránea. */
    referenciaId: uuid('referencia_id').notNull(),
    estado: text('estado', { enum: ESTADOS_RECORDATORIO })
      .notNull()
      .default('pendiente'),
    clienteNombre: text('cliente_nombre'),
    clienteEmail: text('cliente_email'),
    /**
     * La reserva o la deuda tal como llegó en el evento. Vacío solo en un
     * recordatorio anulado antes de programarse.
     */
    datos: jsonb('datos'),
    enviarDesde: marcaDeTiempo('enviar_desde'),
    vigenteHasta: marcaDeTiempo('vigente_hasta'),
    creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
    actualizadoEn: marcaDeTiempo('actualizado_en').notNull().defaultNow(),
  },
  (t) => [unique().on(t.tipo, t.referenciaId)],
);
