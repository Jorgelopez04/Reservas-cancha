/**
 * Esquema de Drizzle: refleja la migración SQL de `supabase/migrations`.
 *
 * La fuente de verdad es el SQL (restricciones, EXCLUDE, triggers y RLS
 * viven allí). Este archivo solo da tipos a las consultas de la API; las
 * pruebas de `esquema.spec.ts` verifican que coincida con la migración.
 */
import { sql } from 'drizzle-orm';
import type { IdempotencyStoredPayload } from '@nestjs/idempotency';
import {
  type AnyPgColumn,
  bigint,
  boolean,
  date,
  index,
  integer,
  json,
  jsonb,
  pgTable,
  primaryKey,
  text,
  time,
  timestamp,
  uuid,
} from 'drizzle-orm/pg-core';
import {
  ESTADOS_RESERVA,
  type EstadoReserva,
} from '../nucleo/dominio/estados-reserva.js';

const marcaDeTiempo = (nombre: string) =>
  timestamp(nombre, { withTimezone: true, mode: 'date' });

// ---------------------------------------------------------------
// Valores permitidos (iguales a los CHECK de la migración)
// ---------------------------------------------------------------
export const ROLES = ['cliente', 'coordinador', 'admin'] as const;
export type Rol = (typeof ROLES)[number];

export const TIPOS_DIA = ['entre_semana', 'fin_de_semana_festivo'] as const;
export type TipoDia = (typeof TIPOS_DIA)[number];

// Los estados son del dominio; la base los usa para su enum.
export { ESTADOS_RESERVA, type EstadoReserva };

/** Estados que ocupan el recurso (los que cubre la restricción EXCLUDE). */
export const ESTADOS_QUE_OCUPAN: readonly EstadoReserva[] = [
  'pendiente_pago',
  'confirmada',
  'asistio',
  'no_asistio',
];

export const ESTADOS_REPORTE_DANO = [
  'pendiente_valoracion',
  'valorado',
  'descartado',
] as const;
export type EstadoReporteDano = (typeof ESTADOS_REPORTE_DANO)[number];

export const TIPOS_PAGO = ['cobro', 'reembolso'] as const;
export const ESTADOS_PAGO = [
  'pendiente',
  'aprobado',
  'rechazado',
  'anulado',
] as const;
export type EstadoPago = (typeof ESTADOS_PAGO)[number];

export const MOTIVOS_REEMBOLSO = [
  'turno_ocupado',
  'ya_pagada',
  'reserva_no_pagable',
  'cancelada_por_cliente',
  'cancelada_por_admin',
  'deuda_ya_pagada',
  'monto_desactualizado',
] as const;
export type MotivoReembolso = (typeof MOTIVOS_REEMBOLSO)[number];

// ---------------------------------------------------------------
// Tablas
// ---------------------------------------------------------------
export const perfiles = pgTable('perfiles', {
  id: uuid('id').primaryKey(),
  nombre: text('nombre').notNull().default(''),
  telefono: text('telefono'),
  fechaNacimiento: date('fecha_nacimiento', { mode: 'string' }),
  rol: text('rol', { enum: ROLES }).notNull().default('cliente'),
  creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
});

export const sedes = pgTable('sedes', {
  id: uuid('id').primaryKey().defaultRandom(),
  nombre: text('nombre').notNull().unique(),
  direccion: text('direccion').notNull().default(''),
  zonaHoraria: text('zona_horaria').notNull().default('America/Bogota'),
  horaApertura: time('hora_apertura').notNull().default('06:00'),
  horaCierre: time('hora_cierre').notNull().default('23:00'),
  activa: boolean('activa').notNull().default(true),
  creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
});

export const tiposRecurso = pgTable('tipos_recurso', {
  id: uuid('id').primaryKey().defaultRandom(),
  codigo: text('codigo').notNull().unique(),
  nombre: text('nombre').notNull(),
  negocio: text('negocio').notNull().default('canchas'),
  activo: boolean('activo').notNull().default(true),
});

export const recursos = pgTable('recursos', {
  id: uuid('id').primaryKey().defaultRandom(),
  sedeId: uuid('sede_id')
    .notNull()
    .references(() => sedes.id),
  tipoRecursoId: uuid('tipo_recurso_id')
    .notNull()
    .references(() => tiposRecurso.id),
  nombre: text('nombre').notNull(),
  ubicacion: text('ubicacion').notNull().default(''),
  activo: boolean('activo').notNull().default(true),
  creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
});

export const tarifas = pgTable('tarifas', {
  id: uuid('id').primaryKey().defaultRandom(),
  tipoRecursoId: uuid('tipo_recurso_id')
    .notNull()
    .references(() => tiposRecurso.id),
  tipoDia: text('tipo_dia', { enum: TIPOS_DIA }).notNull(),
  precioHora: integer('precio_hora').notNull(),
  actualizadoEn: marcaDeTiempo('actualizado_en').notNull().defaultNow(),
});

export const festivos = pgTable('festivos', {
  fecha: date('fecha', { mode: 'string' }).primaryKey(),
  nombre: text('nombre').notNull(),
  fuente: text('fuente', { enum: ['nager', 'manual'] })
    .notNull()
    .default('manual'),
});

export const reservas = pgTable('reservas', {
  id: uuid('id').primaryKey().defaultRandom(),
  clienteId: uuid('cliente_id')
    .notNull()
    .references(() => perfiles.id),
  recursoId: uuid('recurso_id')
    .notNull()
    .references(() => recursos.id),
  inicio: marcaDeTiempo('inicio').notNull(),
  fin: marcaDeTiempo('fin').notNull(),
  estado: text('estado', { enum: ESTADOS_RESERVA })
    .notNull()
    .default('pendiente_pago'),
  precioRecurso: integer('precio_recurso').notNull(),
  precioAlquileres: integer('precio_alquileres').notNull().default(0),
  precioTotal: integer('precio_total').generatedAlwaysAs(
    sql`precio_recurso + precio_alquileres`,
  ),
  pagoVenceEn: marcaDeTiempo('pago_vence_en'),
  canceladaEn: marcaDeTiempo('cancelada_en'),
  canceladaPor: uuid('cancelada_por').references(() => perfiles.id),
  motivoCancelacion: text('motivo_cancelacion'),
  asistenciaMarcadaPor: uuid('asistencia_marcada_por').references(
    () => perfiles.id,
  ),
  asistenciaMarcadaEn: marcaDeTiempo('asistencia_marcada_en'),
  recordatorioPagoEn: marcaDeTiempo('recordatorio_pago_en'),
  recordatorioTurnoEn: marcaDeTiempo('recordatorio_turno_en'),
  creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
  actualizadoEn: marcaDeTiempo('actualizado_en').notNull().defaultNow(),
});

export const catalogoAlquiler = pgTable('catalogo_alquiler', {
  id: uuid('id').primaryKey().defaultRandom(),
  codigo: text('codigo').notNull().unique(),
  nombre: text('nombre').notNull(),
  precio: integer('precio').notNull(),
  activo: boolean('activo').notNull().default(true),
});

export const reservaAlquileres = pgTable(
  'reserva_alquileres',
  {
    reservaId: uuid('reserva_id')
      .notNull()
      .references(() => reservas.id, { onDelete: 'cascade' }),
    articuloId: uuid('articulo_id')
      .notNull()
      .references(() => catalogoAlquiler.id),
    cantidad: integer('cantidad').notNull(),
    precioUnitario: integer('precio_unitario').notNull(),
  },
  (t) => [primaryKey({ columns: [t.reservaId, t.articuloId] })],
);

export const reportesDano = pgTable('reportes_dano', {
  id: uuid('id').primaryKey().defaultRandom(),
  reservaId: uuid('reserva_id')
    .notNull()
    .references(() => reservas.id),
  reportadoPor: uuid('reportado_por')
    .notNull()
    .references(() => perfiles.id),
  descripcion: text('descripcion').notNull(),
  estado: text('estado', { enum: ESTADOS_REPORTE_DANO })
    .notNull()
    .default('pendiente_valoracion'),
  valor: integer('valor'),
  valoradoPor: uuid('valorado_por').references(() => perfiles.id),
  valoradoEn: marcaDeTiempo('valorado_en'),
  creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
});

export const evidenciasDano = pgTable('evidencias_dano', {
  id: uuid('id').primaryKey().defaultRandom(),
  reporteId: uuid('reporte_id')
    .notNull()
    .references(() => reportesDano.id, { onDelete: 'cascade' }),
  rutaStorage: text('ruta_storage').notNull().unique(),
  tipoMime: text('tipo_mime', {
    enum: ['image/jpeg', 'image/png', 'image/webp'],
  }).notNull(),
  tamanoBytes: integer('tamano_bytes').notNull(),
  confirmadaEn: marcaDeTiempo('confirmada_en'),
  creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
});

export const deudas = pgTable('deudas', {
  id: uuid('id').primaryKey().defaultRandom(),
  clienteId: uuid('cliente_id')
    .notNull()
    .references(() => perfiles.id),
  reporteDanoId: uuid('reporte_dano_id')
    .notNull()
    .unique()
    .references(() => reportesDano.id),
  monto: integer('monto').notNull(),
  multa: integer('multa').notNull().default(0),
  venceEn: marcaDeTiempo('vence_en').notNull(),
  multaAplicadaEn: marcaDeTiempo('multa_aplicada_en'),
  pagadaEn: marcaDeTiempo('pagada_en'),
  recordatorioEn: marcaDeTiempo('recordatorio_en'),
  creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
});

export const pagos = pgTable('pagos', {
  id: uuid('id').primaryKey().defaultRandom(),
  reservaId: uuid('reserva_id').references(() => reservas.id),
  deudaId: uuid('deuda_id').references(() => deudas.id),
  tipo: text('tipo', { enum: TIPOS_PAGO }).notNull(),
  monto: integer('monto').notNull(),
  estado: text('estado', { enum: ESTADOS_PAGO }).notNull().default('pendiente'),
  proveedor: text('proveedor').notNull().default('wompi'),
  referencia: text('referencia').notNull().unique(),
  idTransaccionProveedor: text('id_transaccion_proveedor').unique(),
  requiereReembolso: boolean('requiere_reembolso').notNull().default(false),
  motivoReembolso: text('motivo_reembolso', { enum: MOTIVOS_REEMBOLSO }),
  pagoOriginalId: uuid('pago_original_id').references(
    (): AnyPgColumn => pagos.id,
  ),
  intentos: integer('intentos').notNull().default(0),
  proximoIntentoEn: marcaDeTiempo('proximo_intento_en'),
  ultimoError: text('ultimo_error'),
  registradoPor: uuid('registrado_por').references(() => perfiles.id),
  creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
  actualizadoEn: marcaDeTiempo('actualizado_en').notNull().defaultNow(),
});

/**
 * Claves de idempotencia de `@nestjs/idempotency`: un bloqueo mientras la
 * petición corre, o la respuesta guardada para repetirla ante un reintento.
 */
export const idempotencyKeys = pgTable(
  'idempotency_keys',
  {
    keyHash: text('key_hash').primaryKey(),
    key: text('key').notNull(),
    fingerprint: text('fingerprint').notNull(),
    // Dueño del bloqueo; null cuando la respuesta ya quedó guardada.
    owner: text('owner'),
    // null mientras la petición corre.
    response: json('response').$type<IdempotencyStoredPayload>(),
    // Milisegundos desde 1970.
    expiresAt: bigint('expires_at', { mode: 'number' }).notNull(),
  },
  (tabla) => [index('idempotency_keys_expires_at_idx').on(tabla.expiresAt)],
);

/**
 * Conversaciones del asistente de IA. Cada mensaje guarda los bloques de
 * contenido tal como los usa la API de Claude, para reenviarlos sin cambios.
 */
export const asistenteConversaciones = pgTable(
  'asistente_conversaciones',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    usuarioId: uuid('usuario_id')
      .notNull()
      .references(() => perfiles.id, { onDelete: 'cascade' }),
    creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
    actualizadoEn: marcaDeTiempo('actualizado_en').notNull().defaultNow(),
  },
  (tabla) => [
    index('asistente_conversaciones_usuario_idx').on(
      tabla.usuarioId,
      tabla.actualizadoEn,
    ),
  ],
);

export const asistenteMensajes = pgTable(
  'asistente_mensajes',
  {
    id: bigint('id', { mode: 'number' })
      .primaryKey()
      .generatedAlwaysAsIdentity(),
    conversacionId: uuid('conversacion_id')
      .notNull()
      .references(() => asistenteConversaciones.id, { onDelete: 'cascade' }),
    rol: text('rol', { enum: ['user', 'assistant'] }).notNull(),
    contenido: jsonb('contenido').$type<unknown[]>().notNull(),
    escritoPorUsuario: boolean('escrito_por_usuario').notNull().default(false),
    tokensEntrada: integer('tokens_entrada'),
    tokensSalida: integer('tokens_salida'),
    creadoEn: marcaDeTiempo('creado_en').notNull().defaultNow(),
  },
  (tabla) => [
    index('asistente_mensajes_conversacion_idx').on(
      tabla.conversacionId,
      tabla.id,
    ),
  ],
);
