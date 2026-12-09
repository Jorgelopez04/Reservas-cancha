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

### Pruebas de concurrencia

```bash
$ npm run test:concurrencia
```

Corren contra el proyecto `reservas-test` de Supabase, con la conexión de `api/.env.test` (copia `.env.example`). Cubren reservas, pagos y cancelaciones simultáneas: doble clic con la misma clave, el mismo pago aprobado varias veces a la vez, un pago tardío que compite con una reserva nueva del mismo turno, cancelar varias veces a la vez, cancelar mientras llega el pago y varias pasadas de la tarea de reembolsos al mismo tiempo. Cada corrida crea sus propios usuarios y canchas, y los borra al terminar. Antes de la primera corrida, aplica las migraciones a ese proyecto desde la raíz del repositorio:

```bash
npx supabase db push --remote=<ref-de-reservas-test>
```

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
| `GET /disponibilidad?fecha=2027-03-12&tipo=futbol_5` | Todos | Canchas del deporte y el estado de cada turno ese día (de hoy a 30 días) |
| `POST /cotizaciones` | Todos | Precio de una reserva con su desglose, sin reservar |
| `POST /reservas` | Cliente | Aparta un turno en `pendiente_pago` (409 si ya lo tomó alguien; 422 si incumple una regla) |
| `GET /reservas/mias` | Cliente | Mis reservas |
| `GET /reservas/:id` | La dueña, o el admin | Una reserva |
| `POST /reservas/:id/cancelar` | La dueña, o el admin | Cancela la reserva y deja en cola el reembolso que corresponda. El admin debe enviar `motivo` |
| `POST /pagos` | Cliente | Prepara el cobro de su reserva y devuelve la URL del checkout. Exige la cabecera `Idempotency-Key` |
| `POST /pagos/:id/verificar` | Cliente | Consulta el pago en la pasarela (respaldo del webhook) |
| `POST /pagos/:id/simular` | Cliente | Solo con la pasarela simulada: aprueba o rechaza el pago |
| `POST /pagos/webhook` | Wompi | Eventos firmados de Wompi: pagos y reembolsos (401 si la firma no coincide) |
| `GET /pagos/reembolsos?estado=rechazado` | Admin | Reembolsos con su motivo, intentos y último error |
| `POST /pagos/reembolsos/:id/reintentar` | Admin | Vuelve a poner en cola un reembolso rechazado |
| `GET /festivos?anio=2027` | Todos | Festivos del año |
| `POST /festivos` | Admin | Agrega un festivo local |
| `DELETE /festivos/:fecha` | Admin | Borra un festivo local (los oficiales no se borran) |
| `POST /festivos/sincronizar` | Admin | Vuelve a descargar los festivos oficiales de un año |

## Festivos (Nager.Date)

[Nager.Date](https://date.nager.at) es una API pública y gratuita, sin clave, que devuelve los festivos oficiales de un país y un año (`GET /api/v3/PublicHolidays/2027/CO`). Para Colombia ya trae los festivos trasladados al lunes (Ley Emiliani).

La API no la consulta en cada reserva: guarda los festivos en la tabla `festivos`. Los descarga al arrancar (año actual y siguiente, si faltan) y cada 1 de diciembre, con `@nestjs/schedule`. Cada descarga tiene 5 s de límite y hasta 3 intentos, con `@nestjs/resilience`. Un 4xx no se reintenta.

## Pagos (Wompi)

La API nunca recibe datos de tarjeta. El flujo es:

1. La app llama a `POST /pagos` con `{ "reservaId": "..." }` y una cabecera `Idempotency-Key` nueva por intento (un UUID). La API crea el cobro con una referencia única y devuelve `urlCheckout`, que ya trae la firma de integridad y el vencimiento del plazo.
2. La app abre esa URL. El cliente paga en el Web Checkout de Wompi.
3. Wompi avisa a `POST /pagos/webhook`. La API verifica el checksum con el secreto de eventos y confirma la reserva.
4. Al volver del checkout, la app llama a `POST /pagos/:id/verificar`. Si el webhook no llegó, la API consulta la transacción en Wompi con la llave privada.

Reglas:

- Un doble clic con la misma `Idempotency-Key` repite la primera respuesta (`Idempotent-Replayed: true`) sin procesar dos veces. Las claves se guardan 24 h en la tabla `idempotency_keys`, con `@nestjs/idempotency`.
- Una reserva tiene un solo cobro pendiente: abrir el pago otra vez reutiliza la misma referencia.
- El mismo evento dos veces (Wompi reintenta) no cambia nada la segunda vez.
- Un pago con un monto distinto al de la reserva no la confirma.
- Pago tardío: si Wompi lo aprueba después del plazo, la reserva se confirma si nadie tomó el turno. Si otra persona lo tomó, el pago queda con `requiereReembolso` y el motivo `turno_ocupado`. El reembolso se ejecuta en el paso 8.
- Cada 5 minutos, una tarea marca como `expirada` las reservas pendientes cuyo plazo venció.

Pasarelas (`PAGOS_PASARELA`):

- `simulada` (por defecto): no cobra nada. `urlCheckout` es `simulada://checkout/<referencia>`, y el pago se aprueba o rechaza con `POST /pagos/:id/simular`. No acepta webhooks, y la configuración la prohíbe en producción.
- `wompi`: necesita las cuatro llaves de Wompi en `.env` (ver `.env.example`). Fuera de producción solo acepta llaves de sandbox (`pub_test_`, `prv_test_`, `test_events_`, `test_integrity_`). Para recibir el webhook en desarrollo, Wompi necesita una URL pública; sin ella, `verificar` confirma el pago igual.

## Cancelación y reembolsos

- **La dueña** cancela una reserva pendiente o confirmada que aún no empieza. Con 5 horas o más de anticipación se le devuelve todo; con menos, se cancela sin devolución y el turno queda libre para otro cliente.
- **El admin** (`reservas:cancelar_todas`) cancela cualquier reserva, con un `motivo` que la dueña ve, y siempre con devolución total. Sirve, por ejemplo, para liberar una cancha antes de desactivarla.
- La respuesta trae `devolucion`: `total` (con el monto), `ninguna` o `sin_pago`.
- Los cobros pendientes de una reserva cancelada se anulan. Si el cliente termina de pagar después en la pasarela, ese pago se reembolsa.

Los reembolsos usan una cola en la base de datos (patrón *outbox* transaccional):

1. La cancelación guarda el reembolso (una fila de `pagos` con tipo `reembolso`) en la misma transacción. Si la pasarela está caída, la cancelación funciona igual, y un cobro no puede tener dos reembolsos (índice único).
2. Cada minuto, una tarea toma los reembolsos listos con `skip locked` y un arriendo de 2 minutos: con varias instancias, cada reembolso lo procesa una sola.
3. Wompi los procesa de forma asíncrona: el reembolso queda en `PENDING` y se termina con el evento `refund.updated` o consultándolo cada minuto. El evento se enlaza por nuestra referencia, porque Wompi cambia el formato del id del reembolso.
4. Si una llamada falla, se reintenta tras 1, 2, 4… minutos (máximo 1 hora). Tras 8 fallos, o si la pasarela lo rechaza, el reembolso queda `rechazado` para que el admin lo revise y lo reintente.

## Estructura

```
src/
├── config/            variables de entorno validadas con Zod
├── database/          conexión a PostgreSQL, esquema de Drizzle y almacén de claves de idempotencia
├── health/            /health y /ready
├── comun/             utilidades compartidas (fechas, filtro de reglas incumplidas)
├── nucleo/            núcleo genérico
│   ├── dominio/       reglas puras: tiempo local, tipo de día, turnos, precio y el contrato Strategy
│   ├── disponibilidad/ casos de uso, puertos y adaptadores (Drizzle, festivos, reloj)
│   ├── recursos/      sede y canchas
│   ├── reservas/
│   └── tarifas/       tarifas y alquileres
├── negocios/canchas/  reglas de las canchas (implementa el contrato Strategy)
└── modulos/           auth, permisos, usuarios, festivos, pagos, deudas, notificaciones
```

### Arquitectura del núcleo (hexagonal)

- `nucleo/dominio/` es código puro: no importa Nest ni Drizzle, y se prueba con pruebas unitarias.
- Los casos de uso (`DisponibilidadService`) piden lo que necesitan por **puertos** (`puertos.ts`): catálogo, ocupaciones, festivos y reloj. Los **adaptadores** (`adaptadores/`) los implementan con PostgreSQL o con otros módulos. En las pruebas se reemplazan, por ejemplo con un reloj fijo.
- Cada negocio implementa `ReglasDeNegocio`, el patrón Strategy. `RegistroDeNegocios` elige la estrategia según `tipos_recurso.negocio`. Para agregar otro negocio se escribe su estrategia y se registra; el núcleo no cambia.

Las decisiones del proyecto y el diagrama de arquitectura están en el README de la raíz del repositorio.
