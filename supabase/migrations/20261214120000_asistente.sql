-- =============================================================
-- Paso 14: asistente de IA para el cliente
--
-- Cada conversación es de un usuario. Los mensajes guardan el
-- contenido tal como lo devuelve o lo recibe la API de Claude
-- (bloques de texto, de herramientas y de razonamiento), para
-- volver a enviarlo sin cambios en el siguiente turno. La API
-- solo agrega mensajes: nunca edita ni borra los anteriores.
-- =============================================================

create table public.asistente_conversaciones (
  id             uuid primary key default gen_random_uuid(),
  usuario_id     uuid not null references public.perfiles (id) on delete cascade,
  creado_en      timestamptz not null default now(),
  actualizado_en timestamptz not null default now()
);

create index asistente_conversaciones_usuario_idx
  on public.asistente_conversaciones (usuario_id, actualizado_en desc);

create table public.asistente_mensajes (
  id              bigint generated always as identity primary key,
  conversacion_id uuid not null
    references public.asistente_conversaciones (id) on delete cascade,
  rol             text not null,
  contenido       jsonb not null,
  -- Lo que la persona escribió (solo en sus mensajes): cuenta para el
  -- límite diario sin tener que leer el JSON.
  escrito_por_usuario boolean not null default false,
  tokens_entrada  integer,
  tokens_salida   integer,
  creado_en       timestamptz not null default now(),

  constraint asistente_mensajes_rol_valido
    check (rol in ('user', 'assistant')),
  constraint asistente_mensajes_contenido_es_lista
    check (jsonb_typeof(contenido) = 'array')
);

create index asistente_mensajes_conversacion_idx
  on public.asistente_mensajes (conversacion_id, id);

-- Solo la API (con su conexión directa) lee y escribe: sin políticas,
-- RLS bloquea el acceso desde el cliente de Supabase.
alter table public.asistente_conversaciones enable row level security;
alter table public.asistente_mensajes       enable row level security;
