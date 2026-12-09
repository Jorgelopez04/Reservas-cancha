-- =============================================================
-- Reservas · Pagos e idempotencia (paso 7)
--
-- Decisiones:
--   - Un pago aprobado que no puede confirmar su reserva (llegó tarde
--     y el turno ya es de otro, la reserva ya estaba pagada, etc.)
--     queda marcado para reembolso. El reembolso se ejecuta en el
--     paso 8; aquí solo se deja constancia del motivo.
--   - Una reserva tiene como máximo un cobro pendiente: si el cliente
--     vuelve a abrir el pago, se reutiliza la misma referencia en
--     lugar de crear otra.
--   - Las claves de idempotencia (`@nestjs/idempotency`) se guardan en
--     PostgreSQL para que sobrevivan a reinicios y se compartan entre
--     instancias de la API.
-- =============================================================

-- -------------------------------------------------------------
-- 1. Pagos por reembolsar
-- -------------------------------------------------------------
alter table public.pagos
  add column requiere_reembolso boolean not null default false,
  add column motivo_reembolso   text,
  add constraint pagos_motivo_reembolso_valido check (
    motivo_reembolso is null
    or motivo_reembolso in ('turno_ocupado', 'ya_pagada', 'reserva_no_pagable')
  ),
  add constraint pagos_reembolso_con_motivo check (
    not requiere_reembolso or motivo_reembolso is not null
  );

create index pagos_por_reembolsar_idx
  on public.pagos (creado_en)
  where requiere_reembolso;

-- Un solo cobro pendiente por reserva. Si dos peticiones intentan
-- crearlo a la vez, una recibe 23505 y reutiliza el de la otra.
create unique index pagos_un_cobro_pendiente_por_reserva
  on public.pagos (reserva_id)
  where tipo = 'cobro' and estado = 'pendiente' and reserva_id is not null;

-- -------------------------------------------------------------
-- 2. Claves de idempotencia
--
-- Una fila por clave: un bloqueo mientras la petición corre, o la
-- respuesta guardada para repetirla ante un reintento. `key_hash` es
-- el SHA-256 de la clave (las claves pueden ser más largas de lo que
-- admite un índice). `response` es json y no jsonb, porque jsonb
-- rechaza "\u0000" dentro de un texto. `expires_at` va en milisegundos
-- desde 1970, como lo maneja la librería.
-- -------------------------------------------------------------
create table public.idempotency_keys (
  key_hash     text primary key,
  key          text not null,
  fingerprint  text not null,
  owner        text,
  response     json,
  expires_at   bigint not null
);

create index idempotency_keys_expires_at_idx
  on public.idempotency_keys (expires_at);

alter table public.idempotency_keys enable row level security;
