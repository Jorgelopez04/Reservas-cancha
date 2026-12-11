-- =============================================================
-- Paso 11: perfil editable desde la app
--
-- El cliente completa y edita su nombre, su celular y su fecha
-- de nacimiento (PATCH /api/yo). La API valida el formato del
-- celular y la edad; la base solo descarta valores imposibles.
-- =============================================================

alter table public.perfiles
  add column fecha_nacimiento date;

alter table public.perfiles
  add constraint perfiles_fecha_nacimiento_valida
    check (fecha_nacimiento is null or fecha_nacimiento > date '1900-01-01'),
  add constraint perfiles_telefono_valido
    check (telefono is null or telefono ~ '^[0-9]{7,15}$');
