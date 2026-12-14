-- =============================================================
-- Paso 22: notificaciones con datos propios
--
-- Hasta ahora notificaciones marcaba en `reservas` y `deudas` qué
-- recordatorios ya había mandado, y leía esas tablas al enviar. Ahora
-- recibe por eventos los datos que necesita (nombre, correo, cancha,
-- horas) y guarda sus recordatorios en una tabla suya: es el primer
-- paso para separarlo como servicio.
-- =============================================================

-- -------------------------------------------------------------
-- 1. Recordatorios de notificaciones
--
-- Un recordatorio por tipo y por reserva o deuda. Los eventos lo
-- programan (reserva creada, reserva confirmada, deuda creada) y lo
-- anulan (pago, cancelación, multa); el outbox entrega en orden los
-- eventos de una misma reserva o deuda. La tarea de cada minuto toma los
-- que tocan y los marca `enviado`, o `anulado` si ya no tienen sentido.
-- -------------------------------------------------------------
create table public.notificaciones_recordatorios (
  id             uuid primary key default gen_random_uuid(),
  tipo           text not null,
  -- La reserva o la deuda. Sin llave foránea: notificaciones no depende
  -- de las tablas del núcleo.
  referencia_id  uuid not null,
  estado         text not null default 'pendiente',
  cliente_nombre text not null,
  -- Sin correo (una cuenta rara de Auth), el recordatorio no sale.
  cliente_email  text,
  -- La reserva o la deuda tal como llegó en el evento.
  datos          jsonb not null,
  -- Desde cuándo se puede enviar y hasta cuándo tiene sentido.
  enviar_desde   timestamptz not null,
  vigente_hasta  timestamptz not null,
  creado_en      timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),

  constraint notificaciones_recordatorios_tipo_valido
    check (tipo in ('pago', 'turno', 'deuda')),
  constraint notificaciones_recordatorios_estado_valido
    check (estado in ('pendiente', 'enviado', 'anulado')),
  constraint notificaciones_recordatorios_ventana_valida
    check (enviar_desde < vigente_hasta),
  constraint notificaciones_recordatorios_uno_por_referencia
    unique (tipo, referencia_id)
);

create index notificaciones_recordatorios_por_enviar_idx
  on public.notificaciones_recordatorios (enviar_desde)
  where estado = 'pendiente';

-- Solo la API escribe: sin políticas, RLS bloquea el acceso desde el
-- cliente de Supabase.
alter table public.notificaciones_recordatorios enable row level security;

-- -------------------------------------------------------------
-- 2. Los recordatorios que ya estaban por salir
--
-- Las reservas y deudas que hoy esperan un recordatorio pasan a la
-- tabla nueva con sus datos, con las mismas condiciones que usaba la
-- tarea: solo si hubo tiempo de avisar.
-- -------------------------------------------------------------
insert into public.notificaciones_recordatorios
  (tipo, referencia_id, cliente_nombre, cliente_email, datos, enviar_desde, vigente_hasta)
select
  r.tipo, r.reserva_id, p.nombre, u.email,
  jsonb_build_object(
    'cancha', rec.nombre, 'deporte', t.nombre,
    'inicio', r.inicio, 'fin', r.fin, 'total', r.precio_total,
    'zona', s.zona_horaria, 'creadaEn', r.creado_en,
    'pagoVenceEn', r.pago_vence_en
  ),
  r.vigente_hasta - r.aviso, r.vigente_hasta
from (
  select 'pago' as tipo, id as reserva_id, cliente_id, recurso_id, inicio, fin,
         precio_total, creado_en, pago_vence_en,
         pago_vence_en as vigente_hasta, interval '15 minutes' as aviso
  from public.reservas
  where estado = 'pendiente_pago' and recordatorio_pago_en is null
    and pago_vence_en > now()
  union all
  select 'turno', id, cliente_id, recurso_id, inicio, fin,
         precio_total, creado_en, pago_vence_en,
         inicio, interval '2 hours'
  from public.reservas
  where estado = 'confirmada' and recordatorio_turno_en is null
    and inicio > now()
) r
join public.recursos rec on rec.id = r.recurso_id
join public.tipos_recurso t on t.id = rec.tipo_recurso_id
join public.sedes s on s.id = rec.sede_id
join public.perfiles p on p.id = r.cliente_id
left join auth.users u on u.id = r.cliente_id
where r.creado_en < r.vigente_hasta - r.aviso;

insert into public.notificaciones_recordatorios
  (tipo, referencia_id, cliente_nombre, cliente_email, datos, enviar_desde, vigente_hasta)
select
  'deuda', d.id, p.nombre, u.email,
  jsonb_build_object(
    'descripcion', rd.descripcion, 'cancha', rec.nombre,
    'monto', d.monto, 'multa', d.multa, 'venceEn', d.vence_en,
    'zona', s.zona_horaria
  ),
  d.vence_en - interval '24 hours', d.vence_en
from public.deudas d
join public.reportes_dano rd on rd.id = d.reporte_dano_id
join public.reservas res on res.id = rd.reserva_id
join public.recursos rec on rec.id = res.recurso_id
join public.sedes s on s.id = rec.sede_id
join public.perfiles p on p.id = d.cliente_id
left join auth.users u on u.id = d.cliente_id
where d.pagada_en is null and d.multa_aplicada_en is null
  and d.recordatorio_en is null and d.vence_en > now();

-- -------------------------------------------------------------
-- 3. Las marcas viejas
-- -------------------------------------------------------------
drop index public.reservas_por_recordar_pago_idx;
drop index public.reservas_por_recordar_turno_idx;
drop index public.deudas_por_recordar_idx;

alter table public.reservas
  drop column recordatorio_pago_en,
  drop column recordatorio_turno_en;

alter table public.deudas
  drop column recordatorio_en;
