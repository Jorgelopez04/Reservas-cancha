-- =============================================================
-- Paso 9: asistencia, daños con fotos, deudas, multa y pago de deudas
-- =============================================================

-- -------------------------------------------------------------
-- 1. Asistencia
--
-- `asistio` y `no_asistio` siempre tienen la fecha en que se
-- marcaron. `asistencia_marcada_por` queda vacío cuando la marcó la
-- tarea automática (el coordinador no reportó nada en el turno).
-- -------------------------------------------------------------
alter table public.reservas
  add constraint reservas_asistencia_con_fecha check (
    (estado in ('asistio', 'no_asistio')) = (asistencia_marcada_en is not null)
  );

-- La tarea busca las confirmadas cuyo turno ya terminó.
create index reservas_confirmadas_por_fin_idx
  on public.reservas (fin)
  where estado = 'confirmada';

-- La agenda del coordinador: las reservas de un día.
create index reservas_por_inicio_idx on public.reservas (inicio);

-- -------------------------------------------------------------
-- 2. Fotos de los daños
--
-- La API firma una URL de subida y guarda la foto como pendiente.
-- Cuando la app termina de subirla, la API comprueba en Storage que
-- el archivo existe con el tipo y el tamaño declarados, y la marca
-- como confirmada. Las pendientes que nadie confirma se borran.
-- -------------------------------------------------------------
alter table public.evidencias_dano
  add column confirmada_en timestamptz;

create index evidencias_dano_sin_confirmar_idx
  on public.evidencias_dano (creado_en)
  where confirmada_en is null;

-- Bucket privado: sin políticas de RLS en storage.objects, solo la
-- API (con las llaves S3 del servidor) lee y escribe. Storage
-- también rechaza archivos de más de 5 MB o de otro tipo.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'evidencias-dano', 'evidencias-dano', false, 5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do nothing;

-- -------------------------------------------------------------
-- 3. Deudas
-- -------------------------------------------------------------
-- La tarea de multas busca las deudas vencidas sin multa.
create index deudas_por_multar_idx
  on public.deudas (vence_en)
  where pagada_en is null and multa_aplicada_en is null;

create index deudas_reporte_idx on public.deudas (reporte_dano_id);

-- -------------------------------------------------------------
-- 4. Pagos de deudas
-- -------------------------------------------------------------
-- Un solo cobro pendiente por deuda, igual que por reserva.
create unique index pagos_un_cobro_pendiente_por_deuda
  on public.pagos (deuda_id)
  where tipo = 'cobro' and estado = 'pendiente' and deuda_id is not null;

-- Quién registró un pago en efectivo (proveedor 'efectivo').
alter table public.pagos
  add column registrado_por uuid references public.perfiles (id),
  add constraint pagos_efectivo_con_responsable check (
    (proveedor = 'efectivo') = (registrado_por is not null)
  );

alter table public.pagos drop constraint pagos_motivo_reembolso_valido;
alter table public.pagos add constraint pagos_motivo_reembolso_valido check (
  motivo_reembolso is null
  or motivo_reembolso in (
    'turno_ocupado', 'ya_pagada', 'reserva_no_pagable',
    'cancelada_por_cliente', 'cancelada_por_admin',
    'deuda_ya_pagada', 'monto_desactualizado'
  )
);
