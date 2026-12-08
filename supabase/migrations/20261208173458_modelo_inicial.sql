-- =============================================================
-- Reservas · Modelo inicial
--
-- Núcleo genérico (sedes, tipos de recurso, recursos, tarifas,
-- festivos, reservas) más los módulos de soporte (perfiles,
-- alquileres, daños, deudas, pagos).
--
-- Decisiones:
--   - La base solo verifica reglas universales (el fin va después
--     del inicio, no hay dos reservas solapadas en un recurso).
--     Las reglas propias de las canchas (bloques de 1 h, horario,
--     máximo 3 h, cancelación con 5 h) viven en la Strategy de la
--     API, para que el núcleo sirva a otros negocios.
--   - Dinero en pesos colombianos enteros (integer).
--   - Fechas en timestamptz (UTC); la zona horaria del negocio
--     está en la sede.
--   - RLS activado en todas las tablas y sin políticas: los roles
--     `anon` y `authenticated` de Supabase no pueden leer ni escribir
--     nada. Solo la API, que se conecta con el rol dueño, entra.
-- =============================================================

-- -------------------------------------------------------------
-- 0. Extensiones y utilidades
--
-- btree_gist permite combinar `=` (sobre el id del recurso) y `&&`
-- (sobre el rango de tiempo) en la misma restricción EXCLUDE.
-- -------------------------------------------------------------
create extension if not exists btree_gist with schema extensions;

-- Mantiene al día la columna `actualizado_en`.
create function public.marcar_actualizado_en()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.actualizado_en := now();
  return new;
end;
$$;

-- -------------------------------------------------------------
-- 1. Perfiles
--
-- Una fila por cuenta de Supabase Auth. El trigger la crea al
-- registrarse, siempre con rol 'cliente': el rol nunca se toma de
-- los metadatos del registro, porque esos los escribe el usuario.
-- Coordinadores y administradores se asignan a mano.
-- -------------------------------------------------------------
create table public.perfiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  nombre     text not null default '',
  telefono   text,
  rol        text not null default 'cliente',
  creado_en  timestamptz not null default now(),

  constraint perfiles_rol_valido
    check (rol in ('cliente', 'coordinador', 'admin'))
);

create function public.crear_perfil_de_usuario()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.perfiles (id, nombre)
  values (
    new.id,
    coalesce(
      new.raw_user_meta_data ->> 'nombre',
      new.raw_user_meta_data ->> 'full_name',
      ''
    )
  );
  return new;
end;
$$;

create trigger al_crear_usuario
  after insert on auth.users
  for each row execute function public.crear_perfil_de_usuario();

-- -------------------------------------------------------------
-- 2. Núcleo: sedes, tipos de recurso y recursos
-- -------------------------------------------------------------
create table public.sedes (
  id             uuid primary key default gen_random_uuid(),
  nombre         text not null unique,
  direccion      text not null default '',
  zona_horaria   text not null default 'America/Bogota',
  hora_apertura  time not null default '06:00',
  hora_cierre    time not null default '23:00',
  activa         boolean not null default true,
  creado_en      timestamptz not null default now(),

  constraint sedes_horario_valido check (hora_cierre > hora_apertura)
);

-- En este negocio, cada tipo de recurso es un deporte. `negocio`
-- dice qué Strategy de reglas aplica en la API.
create table public.tipos_recurso (
  id         uuid primary key default gen_random_uuid(),
  codigo     text not null unique,
  nombre     text not null,
  negocio    text not null default 'canchas',
  activo     boolean not null default true,

  constraint tipos_recurso_codigo_valido check (codigo ~ '^[a-z0-9_]+$')
);

-- Cada cancha. No se borra: se desactiva, para conservar el
-- historial de reservas.
create table public.recursos (
  id               uuid primary key default gen_random_uuid(),
  sede_id          uuid not null references public.sedes (id),
  tipo_recurso_id  uuid not null references public.tipos_recurso (id),
  nombre           text not null,
  ubicacion        text not null default '',
  activo           boolean not null default true,
  creado_en        timestamptz not null default now(),

  constraint recursos_nombre_unico_por_sede unique (sede_id, nombre)
);

create index recursos_tipo_idx on public.recursos (tipo_recurso_id);

-- -------------------------------------------------------------
-- 3. Núcleo: tarifas y festivos
-- -------------------------------------------------------------
create table public.tarifas (
  id               uuid primary key default gen_random_uuid(),
  tipo_recurso_id  uuid not null references public.tipos_recurso (id),
  tipo_dia         text not null,
  precio_hora      integer not null,
  actualizado_en   timestamptz not null default now(),

  constraint tarifas_tipo_dia_valido
    check (tipo_dia in ('entre_semana', 'fin_de_semana_festivo')),
  constraint tarifas_precio_no_negativo check (precio_hora >= 0),
  constraint tarifas_una_por_tipo_y_dia unique (tipo_recurso_id, tipo_dia)
);

create trigger tarifas_actualizado_en
  before update on public.tarifas
  for each row execute function public.marcar_actualizado_en();

create table public.festivos (
  fecha   date primary key,
  nombre  text not null,
  fuente  text not null default 'manual',

  constraint festivos_fuente_valida check (fuente in ('nager', 'manual'))
);

-- -------------------------------------------------------------
-- 4. Núcleo: reservas
--
-- Estados:
--   pendiente_pago → confirmada → asistio | no_asistio
--   pendiente_pago | confirmada → cancelada
--   pendiente_pago → expirada (no se pagó a tiempo)
--
-- Ocupan el recurso todos menos `cancelada` y `expirada`. Una
-- reserva marcada como `no_asistio` sigue ocupando su horario: la
-- cancha no se vuelve a vender.
--
-- `reservas_sin_solape` es la garantía de concurrencia: si dos
-- transacciones intentan reservar horarios que se cruzan en el
-- mismo recurso, PostgreSQL deja pasar una y rechaza la otra con
-- el error 23P01 (exclusion_violation), aunque lleguen a la vez.
-- El rango es semiabierto '[)': una reserva de 7 a 8 y otra de
-- 8 a 9 no se cruzan.
-- -------------------------------------------------------------
create table public.reservas (
  id                     uuid primary key default gen_random_uuid(),
  cliente_id             uuid not null references public.perfiles (id),
  recurso_id             uuid not null references public.recursos (id),
  inicio                 timestamptz not null,
  fin                    timestamptz not null,
  estado                 text not null default 'pendiente_pago',

  -- Precios fijados al crear la reserva: un cambio de tarifa
  -- posterior no los altera.
  precio_recurso         integer not null,
  precio_alquileres      integer not null default 0,
  precio_total           integer generated always as (precio_recurso + precio_alquileres) stored,

  -- Hasta cuándo se puede pagar una reserva pendiente.
  pago_vence_en          timestamptz,

  cancelada_en           timestamptz,
  asistencia_marcada_por uuid references public.perfiles (id),
  asistencia_marcada_en  timestamptz,
  creado_en              timestamptz not null default now(),
  actualizado_en         timestamptz not null default now(),

  constraint reservas_estado_valido check (
    estado in ('pendiente_pago', 'confirmada', 'cancelada', 'expirada', 'asistio', 'no_asistio')
  ),
  constraint reservas_rango_valido check (fin > inicio),
  constraint reservas_precios_no_negativos check (precio_recurso >= 0 and precio_alquileres >= 0),
  constraint reservas_pendiente_con_vencimiento check (
    estado <> 'pendiente_pago' or pago_vence_en is not null
  ),
  constraint reservas_sin_solape exclude using gist (
    recurso_id with =,
    tstzrange(inicio, fin, '[)') with &&
  ) where (estado in ('pendiente_pago', 'confirmada', 'asistio', 'no_asistio'))
);

create index reservas_cliente_idx on public.reservas (cliente_id, inicio desc);
create index reservas_pendientes_por_vencer_idx
  on public.reservas (pago_vence_en)
  where estado = 'pendiente_pago';

create trigger reservas_actualizado_en
  before update on public.reservas
  for each row execute function public.marcar_actualizado_en();

-- -------------------------------------------------------------
-- 5. Alquileres (balones, petos)
--
-- Se cobran por reserva, no por hora. El precio unitario queda
-- fijado en `reserva_alquileres`.
-- -------------------------------------------------------------
create table public.catalogo_alquiler (
  id      uuid primary key default gen_random_uuid(),
  codigo  text not null unique,
  nombre  text not null,
  precio  integer not null,
  activo  boolean not null default true,

  constraint catalogo_alquiler_precio_no_negativo check (precio >= 0)
);

create table public.reserva_alquileres (
  reserva_id       uuid not null references public.reservas (id) on delete cascade,
  articulo_id      uuid not null references public.catalogo_alquiler (id),
  cantidad         integer not null,
  precio_unitario  integer not null,

  primary key (reserva_id, articulo_id),
  constraint reserva_alquileres_cantidad_valida check (cantidad between 1 and 20),
  constraint reserva_alquileres_precio_no_negativo check (precio_unitario >= 0)
);

-- -------------------------------------------------------------
-- 6. Daños y evidencias
--
-- El coordinador reporta; el administrador valora (pone el valor)
-- o descarta. Las fotos viven en Supabase Storage; aquí solo se
-- guarda su ruta.
-- -------------------------------------------------------------
create table public.reportes_dano (
  id             uuid primary key default gen_random_uuid(),
  reserva_id     uuid not null references public.reservas (id),
  reportado_por  uuid not null references public.perfiles (id),
  descripcion    text not null,
  estado         text not null default 'pendiente_valoracion',
  valor          integer,
  valorado_por   uuid references public.perfiles (id),
  valorado_en    timestamptz,
  creado_en      timestamptz not null default now(),

  constraint reportes_dano_estado_valido
    check (estado in ('pendiente_valoracion', 'valorado', 'descartado')),
  constraint reportes_dano_descripcion_valida
    check (char_length(btrim(descripcion)) between 5 and 2000),
  constraint reportes_dano_valor_positivo check (valor is null or valor > 0),
  -- Solo un reporte valorado tiene valor, y todo reporte valorado lo tiene.
  constraint reportes_dano_valor_si_valorado
    check ((estado = 'valorado') = (valor is not null))
);

create index reportes_dano_reserva_idx on public.reportes_dano (reserva_id);

create table public.evidencias_dano (
  id            uuid primary key default gen_random_uuid(),
  reporte_id    uuid not null references public.reportes_dano (id) on delete cascade,
  ruta_storage  text not null unique,
  tipo_mime     text not null,
  tamano_bytes  integer not null,
  creado_en     timestamptz not null default now(),

  constraint evidencias_dano_tipo_valido
    check (tipo_mime in ('image/jpeg', 'image/png', 'image/webp')),
  constraint evidencias_dano_tamano_valido
    check (tamano_bytes between 1 and 5242880) -- máximo 5 MB
);

create index evidencias_dano_reporte_idx on public.evidencias_dano (reporte_id);

-- Máximo 5 fotos por reporte. El `for update` sobre el reporte
-- serializa las inserciones concurrentes del mismo reporte: sin él,
-- dos subidas simultáneas podrían contar 4 y quedar en 6.
create function public.limitar_evidencias_por_reporte()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  perform 1 from public.reportes_dano where id = new.reporte_id for update;

  if (select count(*) from public.evidencias_dano where reporte_id = new.reporte_id) >= 5 then
    raise exception 'Un reporte de daño admite máximo 5 fotos'
      using errcode = 'check_violation';
  end if;

  return new;
end;
$$;

create trigger evidencias_dano_maximo_5
  before insert on public.evidencias_dano
  for each row execute function public.limitar_evidencias_por_reporte();

-- -------------------------------------------------------------
-- 7. Deudas
--
-- Nacen de un daño valorado. Vencen a las 72 h; al vencer se suma
-- una multa del 20 % (lo aplica la API). Un cliente con una deuda
-- vencida y sin pagar no puede reservar.
-- -------------------------------------------------------------
create table public.deudas (
  id                 uuid primary key default gen_random_uuid(),
  cliente_id         uuid not null references public.perfiles (id),
  reporte_dano_id    uuid not null unique references public.reportes_dano (id),
  monto              integer not null,
  multa              integer not null default 0,
  vence_en           timestamptz not null,
  multa_aplicada_en  timestamptz,
  pagada_en          timestamptz,
  creado_en          timestamptz not null default now(),

  constraint deudas_monto_positivo check (monto > 0),
  constraint deudas_multa_no_negativa check (multa >= 0),
  constraint deudas_multa_con_fecha check ((multa > 0) = (multa_aplicada_en is not null))
);

create index deudas_pendientes_por_cliente_idx
  on public.deudas (cliente_id, vence_en)
  where pagada_en is null;

-- -------------------------------------------------------------
-- 8. Pagos
--
-- Cobros y reembolsos, de una reserva o de una deuda (uno de los
-- dos, nunca ambos). `referencia` es la que se envía a Wompi y es
-- única: evita registrar dos veces el mismo pago.
-- -------------------------------------------------------------
create table public.pagos (
  id                        uuid primary key default gen_random_uuid(),
  reserva_id                uuid references public.reservas (id),
  deuda_id                  uuid references public.deudas (id),
  tipo                      text not null,
  monto                     integer not null,
  estado                    text not null default 'pendiente',
  proveedor                 text not null default 'wompi',
  referencia                text not null unique,
  id_transaccion_proveedor  text unique,
  creado_en                 timestamptz not null default now(),
  actualizado_en            timestamptz not null default now(),

  constraint pagos_de_reserva_o_deuda check (num_nonnulls(reserva_id, deuda_id) = 1),
  constraint pagos_tipo_valido check (tipo in ('cobro', 'reembolso')),
  constraint pagos_estado_valido
    check (estado in ('pendiente', 'aprobado', 'rechazado', 'anulado')),
  constraint pagos_monto_positivo check (monto > 0)
);

create index pagos_reserva_idx on public.pagos (reserva_id) where reserva_id is not null;
create index pagos_deuda_idx on public.pagos (deuda_id) where deuda_id is not null;

create trigger pagos_actualizado_en
  before update on public.pagos
  for each row execute function public.marcar_actualizado_en();

-- -------------------------------------------------------------
-- 9. RLS: nadie entra directo, solo la API
-- -------------------------------------------------------------
alter table public.perfiles            enable row level security;
alter table public.sedes               enable row level security;
alter table public.tipos_recurso       enable row level security;
alter table public.recursos            enable row level security;
alter table public.tarifas             enable row level security;
alter table public.festivos            enable row level security;
alter table public.reservas            enable row level security;
alter table public.catalogo_alquiler   enable row level security;
alter table public.reserva_alquileres  enable row level security;
alter table public.reportes_dano       enable row level security;
alter table public.evidencias_dano     enable row level security;
alter table public.deudas              enable row level security;
alter table public.pagos               enable row level security;

-- -------------------------------------------------------------
-- 10. Datos iniciales
--
-- Deportes, tarifas y alquileres decididos para el proyecto, y una
-- sede. Las canchas no se siembran: las crea el administrador.
-- -------------------------------------------------------------
insert into public.sedes (nombre, direccion)
values ('Sede Principal', 'Por definir');

insert into public.tipos_recurso (codigo, nombre) values
  ('futbol_5',   'Fútbol 5'),
  ('futbol_7',   'Fútbol 7'),
  ('futbol_11',  'Fútbol 11'),
  ('baloncesto', 'Baloncesto'),
  ('voleibol',   'Voleibol'),
  ('tenis',      'Tenis');

insert into public.tarifas (tipo_recurso_id, tipo_dia, precio_hora)
select t.id, p.tipo_dia, p.precio_hora
from (values
  ('futbol_5',   'entre_semana',          100000),
  ('futbol_5',   'fin_de_semana_festivo', 130000),
  ('futbol_7',   'entre_semana',          150000),
  ('futbol_7',   'fin_de_semana_festivo', 190000),
  ('futbol_11',  'entre_semana',          300000),
  ('futbol_11',  'fin_de_semana_festivo', 380000),
  ('baloncesto', 'entre_semana',           60000),
  ('baloncesto', 'fin_de_semana_festivo',  75000),
  ('voleibol',   'entre_semana',           50000),
  ('voleibol',   'fin_de_semana_festivo',  65000),
  ('tenis',      'entre_semana',           45000),
  ('tenis',      'fin_de_semana_festivo',  60000)
) as p (codigo, tipo_dia, precio_hora)
join public.tipos_recurso t on t.codigo = p.codigo;

insert into public.catalogo_alquiler (codigo, nombre, precio) values
  ('balon', 'Balón', 10000),
  ('petos', 'Juego de petos', 5000);
