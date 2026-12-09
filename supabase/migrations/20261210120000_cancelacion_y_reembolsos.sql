-- =============================================================
-- Reservas · Cancelación y reembolsos (paso 8)
--
-- Decisiones:
--   - El cliente cancela con 5 horas o más de anticipación y recibe
--     todo; con menos, cancela sin devolución y el turno se libera.
--     El administrador cancela cualquier reserva, siempre con
--     devolución total y con un motivo.
--   - Un reembolso es una fila de `pagos` con tipo 'reembolso' que
--     apunta al cobro que devuelve. Se guarda en la misma transacción
--     que la cancelación (patrón outbox): si la pasarela está caída,
--     la cancelación funciona igual y el reembolso queda en cola.
--   - Una tarea toma los reembolsos pendientes, los envía a la
--     pasarela y reintenta con espera creciente si algo falla.
--   - Un cobro tiene como máximo un reembolso: el índice único lo
--     garantiza aunque dos cancelaciones lleguen a la vez.
-- =============================================================

-- -------------------------------------------------------------
-- 1. Quién canceló y por qué
-- -------------------------------------------------------------
alter table public.reservas
  add column cancelada_por       uuid references public.perfiles (id),
  add column motivo_cancelacion  text,
  add constraint reservas_cancelada_con_fecha check (
    (estado = 'cancelada') = (cancelada_en is not null)
  );

-- -------------------------------------------------------------
-- 2. Reembolsos en la tabla de pagos
-- -------------------------------------------------------------
alter table public.pagos
  -- El cobro que este reembolso devuelve.
  add column pago_original_id    uuid references public.pagos (id),
  -- Fallos al hablar con la pasarela; las consultas de estado no cuentan.
  add column intentos            integer not null default 0,
  -- Cuándo la tarea vuelve a tomar este reembolso (también sirve de
  -- "arriendo": mientras una instancia lo procesa, las demás lo saltan).
  add column proximo_intento_en  timestamptz,
  add column ultimo_error        text,
  add constraint pagos_reembolso_con_original check (
    (tipo = 'reembolso') = (pago_original_id is not null)
  ),
  add constraint pagos_intentos_no_negativos check (intentos >= 0);

alter table public.pagos drop constraint pagos_motivo_reembolso_valido;
alter table public.pagos add constraint pagos_motivo_reembolso_valido check (
  motivo_reembolso is null
  or motivo_reembolso in (
    'turno_ocupado', 'ya_pagada', 'reserva_no_pagable',
    'cancelada_por_cliente', 'cancelada_por_admin'
  )
);

create unique index pagos_un_reembolso_por_cobro
  on public.pagos (pago_original_id)
  where tipo = 'reembolso';

create index pagos_reembolsos_por_ejecutar_idx
  on public.pagos (proximo_intento_en)
  where tipo = 'reembolso' and estado = 'pendiente';
