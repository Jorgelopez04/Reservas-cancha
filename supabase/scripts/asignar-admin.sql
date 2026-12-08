-- =============================================================
-- Asignar el primer administrador
--
-- No es una migración: se ejecuta una sola vez, a mano, en el
-- SQL Editor de Supabase, después de que la persona se registre
-- en la app (el perfil tiene que existir).
--
-- ⚠️ Cambia el correo antes de ejecutarlo.
--
-- Los demás roles (coordinadores, otros administradores) los
-- asigna ese administrador desde la API:
--   PATCH /api/usuarios/{id}/rol   { "rol": "coordinador" }
-- =============================================================

update public.perfiles
set rol = 'admin'
where id = (
  select id from auth.users
  where lower(email) = lower('correo-del-admin@ejemplo.com')
)
returning id, nombre, rol;
