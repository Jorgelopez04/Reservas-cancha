# Reservas

[![CI](https://github.com/Jorgelopez04/Reservas-cancha/actions/workflows/ci.yml/badge.svg)](https://github.com/Jorgelopez04/Reservas-cancha/actions/workflows/ci.yml)

Plataforma de reservas de escenarios deportivos con asistente de IA. Proyecto de portafolio que trabaja IA aplicada, concurrencia, arquitectura y nube.

> Las cuatro fases están programadas. Falta solo desplegar en AWS (fase 3), que espera a tener la cuenta.

**[Probar la demo](https://jorgelopez04.github.io/Reservas-cancha/)**: la app web completa con datos de muestra, sin cuenta. La barra de arriba cambia entre los tres roles (cliente, coordinador y admin). No tiene backend: la API, la IA y los correos reales se ven en el código, las pruebas y el CI.

## Estructura del repositorio

| Carpeta | Contenido |
|---|---|
| `api/` | Backend en NestJS 12 (TypeScript) |
| `supabase/` | Configuración de Supabase y migraciones SQL |
| `app/` | App multiplataforma en Flutter. Cómo correrla: [`app/README.md`](app/README.md) |
| `infra/` | Terraform para AWS (fase 3) |
| `docs/` | Diagramas y capturas. Modelo de datos: [`docs/modelo-de-datos.md`](docs/modelo-de-datos.md). Módulos de la API: [`docs/arquitectura-modulos.md`](docs/arquitectura-modulos.md) |

## Puesta en marcha

1. Crear dos proyectos en Supabase: `reservas-dev` y `reservas-test`.
2. Copiar `api/.env.example` como `api/.env` (proyecto dev) y como `api/.env.test` (proyecto test), y llenar los valores.
3. Instalar dependencias:

   ```bash
   npm install
   cd api && npm install
   ```

4. Vincular la CLI con el proyecto y aplicar las migraciones:

   ```bash
   npx supabase login
   npx supabase link --project-ref <ref-del-proyecto>
   npx supabase db push --remote
   ```

5. Crear la primera cuenta (registro en la app o en Supabase Auth) y darle el rol de administrador con `supabase/scripts/asignar-admin.sql` en el SQL Editor de Supabase. Las cuentas nuevas siempre nacen como cliente; después el administrador asigna los demás roles con `PATCH /api/usuarios/:id/rol`.

6. Arrancar la API:

   ```bash
   cd api && npm run start:dev
   ```

   Documentación de la API en `http://localhost:3000/docs`.

7. Arrancar la app (ver [`app/README.md`](app/README.md)):

   ```bash
   cd app && flutter run -d chrome --web-port 5000 --dart-define-from-file=config/dev.json
   ```

## Fases

1. Reservas con concurrencia resuelta (sin reservas solapadas) y pruebas. **Terminada:** API, app para los tres roles y CI.
2. Asistente de IA (API de Claude con tool use y servidor MCP) y sus evaluaciones. **Terminada:** el asistente está en la API y en la app del cliente, sus herramientas también se ofrecen por MCP y tiene una evaluación con 22 casos (`npm run eval` en `api/`).
3. Despliegue en AWS con pipeline, Terraform y seguridad. **En curso:** la API corre en AWS Lambda, con su URL pública y las tareas programadas en EventBridge, y la app web en S3 + CloudFront, todo con Terraform en [`infra/`](infra/README.md), con los secretos en SSM Parameter Store y pensado para costar USD 0. El pipeline valida y escanea la infraestructura en cada PR y despliega por OIDC (apagado hasta tener cuenta de AWS). La API tiene límite de peticiones, encabezados de seguridad y la documentación apagada en producción. Falta solo desplegar.
4. Monolito modular y microservicios. **Terminada:** los 14 módulos de la API exponen una API pública (`index.ts`), sin ciclos entre ellos, y una prueba lo verifica en el CI. Las notificaciones corren como un servicio aparte, con su propio proceso, sus funciones de Lambda y sus secretos: reciben los eventos de la API como webhooks firmados, validados con un contrato versionado. El diagrama, el análisis y el balance de qué se separó y qué no están en [`docs/arquitectura-modulos.md`](docs/arquitectura-modulos.md).

## Integración continua

Cada PR hacia `main` corre en GitHub Actions (`.github/workflows/ci.yml`): formato, lint, compilación, pruebas unitarias y e2e y paquete de Lambda de la API; formato, análisis, pruebas y compilación web de la app; y `terraform fmt`, `terraform validate` y el escaneo de seguridad de Checkov de la infraestructura. No usa secretos: las e2e levantan PostgreSQL en memoria (PGlite) con las migraciones. Las pruebas de concurrencia necesitan Supabase y se corren a mano con `npm run test:concurrencia`.

El despliegue (`.github/workflows/despliegue.yml`) entra a AWS por OIDC, sin llaves guardadas: `terraform plan` en cada PR y `terraform apply` más la publicación de la app web en cada push a `main`. Está listo pero apagado hasta que el repositorio tenga las variables de AWS; ver [`infra/README.md`](infra/README.md#pipeline).

La demo (`.github/workflows/demo.yml`) compila el modo demo de la app y lo publica en GitHub Pages en cada push a `main` que toque `app/`. No usa secretos ni cuesta nada.

## Decisiones

### Negocio

| Tema | Decisión |
|---|---|
| Horario | 6:00 a 23:00, hora de Colombia (`America/Bogota`) |
| Turnos | Bloques de 1 hora que empiezan en hora en punto. Mínimo 1 hora, máximo 3 seguidas |
| Deportes | Fútbol 5, 7 y 11, baloncesto, voleibol y tenis |
| Canchas | El administrador define cuántas hay de cada deporte. Cada cancha es independiente; no hay canchas compartidas |
| Sede | Una sola sede por ahora; el admin edita nombre, dirección y horario. El modelo ya admite varias |
| Quitar una cancha | Nunca se borra: se desactiva. Si tiene reservas vigentes a futuro, no se deja y el admin decide qué hacer con ellas |
| Cambios de horario | Un horario nuevo no puede dejar por fuera reservas ya hechas |
| Antelación | Se puede reservar hasta 30 días antes y como tarde antes de que empiece el turno |
| Dinero | Pesos colombianos, en enteros |

**Tarifas por hora (COP).** Editables por el administrador. El precio queda fijo en la reserva al crearla.

| Deporte | Entre semana | Fin de semana / festivo |
|---|---|---|
| Fútbol 5 | 100.000 | 130.000 |
| Fútbol 7 | 150.000 | 190.000 |
| Fútbol 11 | 300.000 | 380.000 |
| Baloncesto | 60.000 | 75.000 |
| Voleibol | 50.000 | 65.000 |
| Tenis | 45.000 | 60.000 |

**Alquileres.** Se agregan al reservar y se pagan con la reserva: balón 10.000 y petos 5.000 por turno.

**Pago.** Completo para confirmar la reserva (pago simulado con Wompi en modo pruebas). Una reserva sin pagar se libera 2 horas antes del inicio; si se reserva con menos de 2 horas de anticipación, hay que pagar en el momento.

**Cancelación.** Con 5 horas o más de anticipación se devuelve todo. Con menos, no hay devolución.

**Asistencia.** El coordinador marca durante el turno: "llegó" desde el inicio, y "no llegó" solo después de los 15 minutos de tolerancia. Puede corregir hasta que termina el turno. Si no llegó, pierde lo pagado y no queda debiendo. Si el coordinador no informa nada, al terminar el turno se asume que asistió.

**Correos.** El cliente recibe un correo cuando se confirma o se cancela su reserva, cuando termina su reembolso y cuando nace o se multa una deuda. También recibe recordatorios: 15 minutos antes de que venza el plazo de pago, 2 horas antes de su turno y 24 horas antes de que venza una deuda.

**Daños y deudas.** El coordinador reporta el daño cuando termina el turno (hasta 24 horas después), con hasta 5 fotos de evidencia, y el administrador le pone el valor. Eso genera una deuda con plazo de 72 horas; si vence, se suma una multa del 20 %. Con una deuda vencida, el cliente no puede reservar hasta pagar.

### Roles

| Rol | Puede |
|---|---|
| Cliente | Consultar disponibilidad, reservar, cancelar y pagar |
| Coordinador | Ver quién tiene la reserva de cada cancha, marcar asistencia y reportar daños con fotos |
| Administrador | Gestionar la plataforma: canchas, tarifas, festivos y valor de los daños |

Los tres roles usan la misma app y cada uno ve solo sus pantallas. Toda cuenta nueva es cliente; el primer administrador se asigna en la tabla `perfiles` de Supabase (columna `rol`) y desde ahí los demás roles se cambian en la app, en Sede → Usuarios y roles.

### Técnicas

| Tema | Decisión | Motivo |
|---|---|---|
| Backend | NestJS 12 (ESM, Vitest) | Módulos, inyección de dependencias y paquetes oficiales para casi todo |
| Base de datos | PostgreSQL en Supabase, en la nube | Sin Docker en el equipo de desarrollo |
| Esquema | Migraciones SQL con la CLI de Supabase | Control total sobre restricciones, RLS y funciones |
| Consultas | Drizzle ORM | Consultas tipadas y transacciones explícitas |
| Pruebas | PGlite (PostgreSQL dentro del proceso) para esquema y restricciones; proyecto de Supabase separado para concurrencia | Pruebas rápidas sin Docker; la concurrencia necesita conexiones simultáneas reales |
| Solapes | Restricción `EXCLUDE` de PostgreSQL sobre (cancha, rango de tiempo) | La garantía queda en la base, aunque lleguen peticiones simultáneas |
| Alquileres | Se cobran por reserva, no por hora | Precio bajo, como se decidió |
| Arquitectura | Monolito modular; hexagonal solo en el núcleo; un solo servicio aparte (notificaciones) | Fronteras claras sin complicar los módulos simples. Se separa un módulo solo cuando ya es autosuficiente y gana algo con su propio proceso |
| Otros negocios | Núcleo genérico (recurso, reserva, disponibilidad, tarifa) y reglas por negocio con el patrón Strategy | Admitir después restaurantes, locales o parqueaderos |
| Disponibilidad | Por día y deporte: todas las canchas con el estado de cada turno (libre, ocupado o pasado), para cualquier día de hoy a 30 días. No muestra quién reservó | La app la pinta como una grilla; los datos de los clientes no se exponen |
| Cotización | Endpoint aparte que calcula el precio con su desglose sin reservar nada | El cliente ve el precio antes de confirmar; la reserva usa el mismo cálculo |
| Reglas incumplidas | Responden 422 con el código de la regla (`duracion`, `fuera_de_horario`, `ya_empezo`…) | La app puede mostrar un mensaje claro para cada caso |
| Crear reserva | Queda en `pendiente_pago` con el precio de ese momento. Máximo 2 sin pagar por cliente; una deuda vencida impide reservar | Evita que alguien acapare canchas sin pagar |
| Concurrencia | Restricción `EXCLUDE` en PostgreSQL más un bloqueo por cancha dentro de la transacción, y un reintento si hay interbloqueo | La prueba de concurrencia mostró que, solo con `EXCLUDE`, muchas inserciones simultáneas se interbloquean y PostgreSQL aborta algunas (500). Con el bloqueo, las reservas de una misma cancha esperan su turno y responden 409 |
| Pruebas de concurrencia | Contra el proyecto `reservas-test` de Supabase: 20 clientes por el mismo turno (solo 1 gana), turnos que se cruzan, un cliente que pide 5 a la vez, desactivar mientras llegan reservas, doble clic al pagar, el mismo pago aprobado 10 veces a la vez, un pago tardío contra una reserva nueva, cancelar 5 veces a la vez, cancelar mientras llega el pago, tres pasadas simultáneas de la tarea de reembolsos, dos admins que valoran el mismo daño, 8 fotos pedidas a la vez, un pago en efectivo mientras se aprueba el cobro en línea y tres pasadas simultáneas de los recordatorios | Necesitan conexiones simultáneas reales, que PGlite no ofrece |
| Pagos | Web Checkout de Wompi: la API firma la referencia, el monto y el vencimiento con el secreto de integridad, y la app abre la página de Wompi | Los datos de tarjeta nunca pasan por la API (fuera del alcance de PCI) |
| Confirmación del pago | Webhook firmado (checksum con el secreto de eventos) y, como respaldo, la API consulta la transacción al volver del checkout | Nadie puede falsificar un "pago aprobado"; si el webhook no llega, la reserva se confirma igual |
| Pago tardío | Si Wompi aprueba después del plazo, la reserva se confirma si el turno sigue libre; si otro lo tomó, el pago queda por reembolsar | El cliente no pierde un turno libre, y `EXCLUDE` sigue impidiendo solapes |
| Pasarela en desarrollo | Puerto `PasarelaDePagos` con dos adaptadores: uno simulado (por defecto) y Wompi, que se activa con sus llaves. La configuración prohíbe la simulada en producción y las llaves de producción fuera de ella | Wompi pide activar el comercio con documentos y cuenta bancaria para dar las llaves; así el proyecto avanza sin ellas |
| Idempotencia | `@nestjs/idempotency` con las claves en PostgreSQL; `POST /pagos` exige `Idempotency-Key`. Una reserva tiene un solo cobro pendiente | Un doble clic o un reintento de red no crea dos cobros |
| Cancelación | La dueña cancela hasta antes del inicio; con 5 horas o más recibe todo, con menos no hay devolución pero el turno se libera. El admin cancela cualquier reserva con motivo y siempre devuelve todo | Otro cliente puede usar la cancha; la culpa de una cancelación del negocio no es del cliente |
| Reembolsos | Cola en la base de datos (outbox transaccional): el reembolso se guarda en la misma transacción que la cancelación, y una tarea lo envía a la pasarela con reintentos y espera creciente. Tras 8 fallos queda para revisión del admin | Si Wompi falla, la cancelación funciona igual y el dinero no se pierde ni se devuelve dos veces |
| Reservas vencidas | Se ignoran al vuelo, y una tarea cada 5 minutos las guarda como `expirada` (con `skip locked`, para no esperar ni interbloquearse) | Estado correcto en la base para reportes y correos |
| Login | Supabase Auth (correo, recuperación, Google); la API verifica el JWT localmente con las claves públicas del proyecto (JWKS) | Mismo flujo que el proyecto TRAZA, sin llamar a Supabase en cada petición |
| Rol | Se lee de la tabla `perfiles` en cada petición, no del token | Un cambio de rol o un bloqueo aplica de inmediato |
| Permisos | RBAC: cada rol tiene una lista de permisos y cada ruta pide un permiso; una ruta sin permiso declarado se niega | Agregar un rol no obliga a cambiar las rutas, y olvidar proteger una ruta no la deja abierta |
| Acceso a datos | RLS activado sin políticas públicas | Nadie entra a la base de datos sin pasar por la API |
| Fotos | Supabase Storage privado con URLs firmadas (máx. 5 fotos de 5 MB). La app sube directo a Storage y después pide confirmar: la API comprueba tamaño y tipo real del archivo. Se usa `@nestjs/storage` con un disco propio para la API REST de Supabase | Las fotos no pasan por la API, y un archivo que no es la imagen declarada no entra |
| Asistencia | Se marca durante el turno; "no llegó" solo pasada la tolerancia de 15 minutos. Al terminar, una tarea deja `asistio` lo no marcado | Ventana corta y clara para el coordinador, y estado escrito en la base |
| Daños | Se reportan al terminar el turno y hasta 24 horas después, solo si el cliente llegó | No se confunden los daños de un cliente con los del siguiente |
| Deudas | Se pagan con el mismo checkout o en efectivo ante el admin. La multa la aplica una tarea en una sola sentencia idempotente. Un cobro que llega tarde o de una deuda ya pagada se reembolsa por la cola | Nadie paga dos veces, y quien empezó a pagar a tiempo no recibe multa |
| Correos | Los envía el servicio de notificaciones, un proceso aparte, con `@nestjs/mail` y Resend. La API guarda cada evento en la misma transacción que el hecho y se lo envía como webhook firmado (`@nestjs/webhooks`, Standard Webhooks) con reintentos; el servicio lo guarda en su propio outbox y lo procesa. El evento lleva los datos del correo, y notificaciones lleva sus recordatorios en su propia tabla | Si Resend o el servicio fallan, la reserva o la cancelación funcionan igual y el correo sale después; si la transacción se revierte, no sale un correo falso; el servicio no lee tablas ajenas ni conoce las llaves de pagos |
| Remitente | `onboarding@resend.dev` mientras no haya dominio propio; en desarrollo los correos se redirigen a la cuenta de Resend | Resend solo entrega a la cuenta sin dominio verificado. Con dominio, solo cambia `CORREO_REMITENTE` |
| Servidor MCP | Dentro de la API (`@nestjs/mcp`), en `/api/mcp`, con las mismas herramientas y el mismo ejecutor que el asistente de la app. Se entra con el token de Supabase y solo el cliente tiene acceso | Claude Code u otro cliente MCP consulta la sede con IA sin otro servicio que desplegar, y las herramientas se mantienen en un solo lugar |
| APIs externas | Nager.Date (festivos), Resend (correo), Wompi en modo pruebas (pagos) | |
| Festivos | Se descargan de Nager.Date y se guardan en la base: al arrancar (año actual y siguiente, si faltan) y cada 1 de diciembre. Si Nager falla, 3 reintentos; si un año sigue faltando, la reserva responde 503 | Nunca se cobra un festivo como día entre semana. El admin puede agregar festivos locales, y la sincronización no los toca |
| App | Flutter (web, Android e iOS) con Riverpod, go_router, dio y modelos con freezed | Una sola base de código; el estado y la navegación quedan probables sin la interfaz |
| Sesión en la app | `supabase_flutter` con la llave publicable; la app manda el token de acceso a la API en cada petición. La llave secreta nunca va en la app | La llave publicable solo permite lo que el RLS deja (nada, sin la API) |
| CORS | En desarrollo, localhost en cualquier puerto; en producción, solo los orígenes de `CORS_ORIGENES` | La app web llama a la API desde otro origen sin abrirla a cualquier sitio |
| Diseño de la app | Cada deporte con el color real de su cancha (grama, polvo de ladrillo, parqué, arena) y el verde lima como marca; tema claro y oscuro que sigue al sistema; líneas de cal que se trazan y un balón con física en tres momentos clave. Curvas propias, presión a 0,97, mantener presionado para reservar, pagar y cancelar, y respeto por "reducir movimiento" | Que se sienta propia y no una plantilla; las acciones que comprometen no se disparan por un toque accidental |
| Selección de turnos | Un toque elige un turno y otro en la misma cancha extiende la selección (máximo 3 horas seguidas); mantener y arrastrar elige varias de una vez | Rápido en el teléfono sin pelear con el desplazamiento de la grilla |
| Pago en la app | Con la pasarela simulada, un checkout de prueba dentro de la app; con Wompi, se abre su página y al volver `/pago/resultado` consulta el pago guardado | El mismo flujo sirve en desarrollo y con Wompi |
