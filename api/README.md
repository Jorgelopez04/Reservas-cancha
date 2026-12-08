# API de Reservas

Backend de la plataforma de reservas de escenarios deportivos, hecho con [NestJS](https://nestjs.com) 12 (TypeScript, ESM) y PostgreSQL en Supabase.

## Requisitos

- Node.js 24
- Un archivo `.env` creado a partir de `.env.example`

## Instalación

```bash
$ npm install
```

## Compilar y ejecutar

```bash
# desarrollo
$ npm run start

# modo watch (recarga al guardar)
$ npm run start:dev

# producción
$ npm run start:prod
```

Con la app corriendo:

- `GET /health`: el proceso está vivo (no consulta la base de datos).
- `GET /ready`: la app puede atender peticiones (verifica la conexión a la base de datos).
- `GET /docs`: documentación de la API (Swagger).

## Pruebas

```bash
# pruebas unitarias
$ npm run test

# pruebas e2e
$ npm run test:e2e

# cobertura
$ npm run test:cov
```

Las pruebas de `test/base-de-datos` aplican las migraciones de `supabase/migrations` en un PostgreSQL que corre dentro del proceso ([PGlite](https://pglite.dev)), sin Docker ni conexión a Supabase. Prueban el esquema y sus restricciones. Las pruebas de concurrencia necesitan conexiones simultáneas reales y corren contra el proyecto `reservas-test`.

Las pruebas e2e de `test/auth.e2e-spec.ts` firman sus propios tokens con una clave ES256 generada en la prueba (`test/soporte/tokens-de-prueba.ts`) y reemplazan el verificador de Supabase por uno que confía en esa clave. Así prueban el login y los permisos sin cuentas reales.

## Autenticación y permisos

- Cada petición a `/api/*` debe traer `Authorization: Bearer <token de Supabase>`. La API verifica la firma con las claves públicas del proyecto (`/auth/v1/.well-known/jwks.json`), el emisor y la audiencia `authenticated`.
- El rol se lee de `perfiles` en cada petición. `GET /api/yo` devuelve el usuario con su rol y sus permisos.
- Los permisos de cada rol están en `src/modulos/permisos/permisos.ts`. Una ruta declara lo que pide con `@RequierePermiso(...)`, `@CualquierUsuario()` o `@Public()`; si no declara nada, responde 403.
- Para dar el primer rol de administrador, ejecuta `supabase/scripts/asignar-admin.sql` en el SQL Editor de Supabase.

## Endpoints

Todos van con el prefijo `/api` y piden token, salvo `/health` y `/ready`. La documentación completa está en `/docs` (Swagger).

| Método y ruta | Quién | Qué hace |
|---|---|---|
| `GET /yo` | Cualquier usuario | Perfil, rol y permisos |
| `PATCH /usuarios/:id/rol` | Admin | Asigna un rol |
| `GET /sede` | Todos | Nombre, dirección y horario |
| `PATCH /sede` | Admin | Cambia los datos de la sede (409 si el horario deja reservas por fuera) |
| `GET /recursos` | Todos | Canchas activas (`?tipo=futbol_5`; el admin puede pedir `?incluirInactivos=true`) |
| `GET /recursos/:id` | Todos | Una cancha |
| `POST /recursos` | Admin | Crea una cancha |
| `PATCH /recursos/:id` | Admin | Cambia nombre o ubicación |
| `POST /recursos/:id/desactivar` | Admin | Desactiva (409 si tiene reservas vigentes a futuro) |
| `POST /recursos/:id/activar` | Admin | Vuelve a activar |
| `GET /tarifas` | Todos | Precio por hora de cada deporte |
| `PATCH /tarifas/:codigo` | Admin | Cambia la tarifa entre semana o la de fin de semana y festivo |
| `GET /alquileres` | Todos | Implementos y sus precios |
| `PATCH /alquileres/:codigo` | Admin | Cambia nombre, precio o si está disponible |
| `GET /festivos?anio=2027` | Todos | Festivos del año |
| `POST /festivos` | Admin | Agrega un festivo local |
| `DELETE /festivos/:fecha` | Admin | Borra un festivo local (los oficiales no se borran) |
| `POST /festivos/sincronizar` | Admin | Vuelve a descargar los festivos oficiales de un año |

## Festivos (Nager.Date)

[Nager.Date](https://date.nager.at) es una API pública y gratuita, sin clave, que devuelve los festivos oficiales de un país y un año (`GET /api/v3/PublicHolidays/2027/CO`). Para Colombia ya trae los festivos trasladados al lunes (Ley Emiliani).

La API no la consulta en cada reserva: guarda los festivos en la tabla `festivos`. Los descarga al arrancar (año actual y siguiente, si faltan) y cada 1 de diciembre, con `@nestjs/schedule`. Cada descarga tiene 5 s de límite y hasta 3 intentos, con `@nestjs/resilience`. Un 4xx no se reintenta.

## Estructura

```
src/
├── config/            variables de entorno validadas con Zod
├── database/          conexión a PostgreSQL y esquema de Drizzle
├── health/            /health y /ready
├── nucleo/            núcleo genérico (hexagonal): recursos, reservas, disponibilidad, tarifas
├── negocios/canchas/  reglas propias de las canchas (patrón Strategy)
└── modulos/           auth, permisos, pagos, deudas, notificaciones, festivos
```

Las decisiones del proyecto y el diagrama de arquitectura están en el README de la raíz del repositorio.
