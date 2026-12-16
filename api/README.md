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

# servicio de notificaciones, en otra terminal (ver "Correos")
$ npm run start:notificaciones:dev   # recarga con lo que compila start:dev
$ npm run start:notificaciones       # sobre lo compilado con npm run build

# paquete para AWS Lambda (ver "AWS Lambda")
$ npm run empaquetar:lambda
```

La API necesita `NOTIFICACIONES_SECRETO` en `api/.env`: el secreto con que firma los eventos para el servicio de notificaciones. Este comando lo genera y lo agrega sin mostrarlo:

```powershell
$b = New-Object byte[] 32; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); Add-Content api/.env "NOTIFICACIONES_SECRETO=whsec_$([Convert]::ToBase64String($b))"; Remove-Variable b
```

Con la app corriendo:

- `GET /health`: el proceso está vivo (no consulta la base de datos).
- `GET /ready`: la app puede atender peticiones (verifica la conexión a la base de datos).
- `GET /docs`: documentación de la API (Swagger). Solo fuera de producción.

## Pruebas

```bash
# pruebas unitarias
$ npm run test

# pruebas e2e
$ npm run test:e2e

# cobertura
$ npm run test:cov

# evaluación del asistente con un modelo real (ver "Evaluación del asistente")
$ npm run eval
```

Las pruebas de `test/base-de-datos` aplican las migraciones de `supabase/migrations` en un PostgreSQL que corre dentro del proceso ([PGlite](https://pglite.dev)), sin Docker ni conexión a Supabase. Prueban el esquema y sus restricciones. Las pruebas de concurrencia necesitan conexiones simultáneas reales y corren contra el proyecto `reservas-test`.

Las pruebas e2e de `test/auth.e2e-spec.ts` firman sus propios tokens con una clave ES256 generada en la prueba (`test/soporte/tokens-de-prueba.ts`) y reemplazan el verificador de Supabase por uno que confía en esa clave. Así prueban el login y los permisos sin cuentas reales.

### Pruebas de concurrencia

```bash
$ npm run test:concurrencia
```

Corren contra el proyecto `reservas-test` de Supabase, con la conexión de `api/.env.test` (copia `.env.example`). Cubren reservas, pagos, cancelaciones y deudas simultáneas: doble clic con la misma clave, el mismo pago aprobado varias veces a la vez, un pago tardío que compite con una reserva nueva del mismo turno, cancelar varias veces a la vez, cancelar mientras llega el pago, varias pasadas de la tarea de reembolsos al mismo tiempo, dos admins que valoran el mismo daño, 8 fotos pedidas a la vez, un pago en efectivo mientras se aprueba el cobro en línea y tres pasadas simultáneas de los recordatorios. También comprueban que cada caso deja un solo evento para notificaciones y que los recordatorios salen una vez (con una instancia del servicio de notificaciones). Necesitan las migraciones del paso 23 aplicadas a ese proyecto. Cada corrida crea sus propios usuarios y canchas, y los borra al terminar. Antes de la primera corrida, aplica las migraciones a ese proyecto desde la raíz del repositorio:

```bash
npx supabase db push --remote=<ref-de-reservas-test>
```

## Autenticación y permisos

- Cada petición a `/api/*` debe traer `Authorization: Bearer <token de Supabase>`. La API verifica la firma con las claves públicas del proyecto (`/auth/v1/.well-known/jwks.json`), el emisor y la audiencia `authenticated`.
- El rol se lee de `perfiles` en cada petición. `GET /api/yo` devuelve el usuario con sus datos, su rol y sus permisos; `PATCH /api/yo` le deja editar su nombre, su celular (colombiano, 10 dígitos; se guarda solo con los dígitos) y su fecha de nacimiento (mínimo 12 años). El rol no se cambia por ahí.
- Los permisos de cada rol están en `src/modulos/permisos/permisos.ts`. Una ruta declara lo que pide con `@RequierePermiso(...)`, `@CualquierUsuario()` o `@Public()`; si no declara nada, responde 403.
- Para dar el primer rol de administrador, ejecuta `supabase/scripts/asignar-admin.sql` en el SQL Editor de Supabase.

## Seguridad

- **Límite de peticiones** (`@nestjs/throttler`): cada usuario puede hacer `LIMITE_PETICIONES_POR_MINUTO` peticiones por minuto a cada ruta (120 por defecto); sin sesión cuenta la IP. Al pasarse, responde 429 con `Retry-After`. Enviar mensajes al asistente tiene un límite más estricto, 10 por minuto, además del límite diario. `/health` y `/ready` no cuentan. Es el último guard global: corre después de la autenticación, así que una petición sin token válido recibe 401 sin contar.
- Los contadores viven en la memoria de cada instancia. En AWS Lambda cada instancia lleva su propia cuenta: el límite frena ráfagas, no un abuso repartido entre instancias. Para un límite exacto harían falta contadores compartidos (Redis o la base de datos); el límite diario del asistente ya vive en la base.
- **Encabezados de seguridad** (`helmet`): `X-Content-Type-Options: nosniff`, HSTS, sin `X-Powered-By` y sin iframes. En producción, además, una Content-Security-Policy que no deja cargar nada, porque la API solo responde JSON.
- **Tamaño del cuerpo**: un JSON de más de 100 kB responde 413. Las fotos no pasan por la API: van directo a Storage con URLs firmadas.
- **Documentación**: `/docs` (Swagger) solo existe fuera de producción.
- **Errores**: un error inesperado responde un 500 genérico, sin detalles internos; solo las reglas del negocio (422) y los errores HTTP explican la causa.

## Endpoints

Todos van con el prefijo `/api` y piden token, salvo `/health` y `/ready`. La documentación completa está en `/docs` (Swagger), fuera de producción.

| Método y ruta | Quién | Qué hace |
|---|---|---|
| `GET /yo` | Cualquier usuario | Perfil (nombre, celular, fecha de nacimiento), rol y permisos |
| `PATCH /yo` | Cualquier usuario | Editar nombre, celular y fecha de nacimiento (`null` borra) |
| `GET /usuarios?buscar=ana&rol=cliente` | Admin | Busca usuarios por nombre o correo (mínimo 2 letras) y por rol; máximo 30 |
| `PATCH /usuarios/:id/rol` | Admin | Asigna un rol (no el propio) |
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
| `POST /pagos` | Cliente | Prepara el cobro de su reserva (`reservaId`) o de su deuda (`deudaId`) y devuelve la URL del checkout. Exige la cabecera `Idempotency-Key` |
| `POST /pagos/:id/verificar` | Cliente | Consulta el pago en la pasarela (respaldo del webhook) |
| `POST /pagos/:id/simular` | Cliente | Solo con la pasarela simulada: aprueba o rechaza el pago |
| `POST /pagos/webhook` | Wompi | Eventos firmados de Wompi: pagos y reembolsos (401 si la firma no coincide) |
| `GET /pagos/reembolsos?estado=rechazado` | Admin | Reembolsos con su motivo, intentos y último error |
| `POST /pagos/reembolsos/:id/reintentar` | Admin | Vuelve a poner en cola un reembolso rechazado |
| `GET /agenda?fecha=2027-03-10` | Coordinador, admin | Reservas del día (hoy por defecto) con el cliente de cada cancha y qué asistencia se puede marcar |
| `POST /reservas/:id/asistencia` | Coordinador | Marca `{ "asistio": true }` o `false`, solo durante el turno |
| `POST /danos` | Coordinador | Reporta un daño al terminar el turno (hasta 24 horas después) |
| `GET /danos?estado=pendiente_valoracion` | Admin (todos), coordinador (los suyos) | Reportes de daños |
| `GET /danos/:id` | Admin, o quien lo reportó | Un reporte con sus fotos (enlaces que vencen en 10 minutos) |
| `POST /danos/:id/fotos` | Quien lo reportó | Pide la URL firmada para subir una foto (máximo 5, de 5 MB, JPEG, PNG o WebP) |
| `POST /danos/:id/fotos/:fotoId/confirmar` | Quien lo reportó | Comprueba la foto subida y la agrega al reporte |
| `POST /danos/:id/valorar` | Admin | Pone el valor del daño: nace una deuda que vence en 72 horas |
| `POST /danos/:id/descartar` | Admin | Descarta el reporte, sin deuda |
| `GET /deudas/mias` | Cliente | Mis deudas con su total y estado (`pendiente`, `vencida`, `pagada`) |
| `GET /deudas?estado=vencida` | Admin | Todas las deudas, con el nombre del cliente |
| `GET /deudas/:id` | La dueña, o el admin | Una deuda |
| `POST /deudas/:id/pago-efectivo` | Admin | Registra que el cliente pagó el total en efectivo |
| `POST /asistente/mensajes` | Cliente | Un mensaje al asistente de IA (`texto`, y `conversacionId` para seguir una conversación). Devuelve la respuesta y las propuestas que el cliente puede confirmar |
| `POST /mcp` | Cliente | Servidor MCP con las herramientas del asistente (ver [Servidor MCP](#servidor-mcp)) |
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

## Asistencia, daños y deudas

**Asistencia.** El coordinador ve la agenda del día y marca durante el turno: "llegó" desde el inicio; "no llegó" solo cuando pasan los 15 minutos de tolerancia. Puede corregir hasta que termina el turno. Al terminar, una tarea que corre cada minuto deja como `asistio` lo que nadie marcó. Quien no llega pierde lo pagado y no queda debiendo.

**Daños.** Se reportan cuando termina el turno, para no confundir los daños de un cliente con los del siguiente, y hasta 24 horas después. Solo en reservas en las que el cliente llegó. Las fotos no pasan por la API:

1. La app pide `POST /danos/:id/fotos` con el tipo y el tamaño, y recibe una URL firmada.
2. Sube la foto directo a Supabase Storage (bucket privado `evidencias-dano`) con un `PUT` a esa URL.
3. Llama a `confirmar`. La API comprueba en Storage que el archivo existe, que tiene el tamaño declarado y que sus primeros bytes son de verdad una imagen de ese tipo. Si no, lo borra.

Una foto que nadie confirma se borra a las 3 horas. El máximo de 5 fotos lo garantiza un trigger de la base, aunque lleguen varias a la vez. Para ver las fotos, la API entrega enlaces firmados que vencen en 10 minutos.

El almacenamiento usa `@nestjs/storage` con un disco propio para la API REST de Supabase Storage (`src/config/disco-supabase.ts`); el `S3Disk` oficial no admite el endpoint S3 de Supabase, que tiene una ruta. Sin `SUPABASE_SECRET_KEY`, en desarrollo las fotos van a `.almacen-local/` y la propia API sirve las URLs firmadas. Las pruebas usan un disco en memoria.

**Deudas.** Al valorar un daño nace una deuda que vence a las 72 horas. Cada 5 minutos, una tarea suma la multa del 20 % a las vencidas. Con una deuda vencida el cliente no puede reservar.

- Se paga con el mismo checkout (`POST /pagos` con `deudaId`) por el total: valor más multa.
- Si el cliente empezó a pagar antes del vencimiento y la multa llegó mientras pagaba, se salda sin multa. Un cobro empezado después del vencimiento por el monto viejo se reembolsa.
- El admin puede registrar un pago en efectivo. Los cobros pendientes en la pasarela se anulan, y si uno se aprueba después, se reembolsa.

## Correos

Los correos los envía el **servicio de notificaciones**, un proceso aparte de la API desde el paso 23 (`src/servicio-notificaciones/`). Salen con `@nestjs/mail` (transporte de Resend):

1. La transacción que produce el hecho (pago aprobado, cancelación, deuda nueva…) despacha también un evento con `@nestjs/webhooks`, con los datos que necesita el correo: nombre y correo del cliente, cancha, horas, montos (`src/comun/avisos/contrato.ts`). Si la transacción se revierte, el evento no existe.
2. Después del commit, la API envía el evento al servicio (`POST /eventos`, por defecto en `http://127.0.0.1:3001`), firmado con `NOTIFICACIONES_SECRETO` (Standard Webhooks). Si el servicio no responde, reintenta con espera creciente durante unos dos días.
3. El servicio verifica la firma, valida los datos con el esquema de su tipo en el contrato (si no cumplen responde 422 y el monolito reintenta), descarta los ids que ya recibió y guarda el evento en su propio outbox (`notificaciones_outbox`). Su relay lo entrega a los handlers de `src/modulos/notificaciones/`.
4. El handler arma el correo solo con los datos del evento: notificaciones no lee las tablas de reservas, pagos ni deudas. Cada correo cuenta lo que pasó en su momento (consistencia eventual, ver `docs/arquitectura-modulos.md`).

| Correo | Cuándo |
|---|---|
| Reserva confirmada | El pago queda aprobado y la reserva confirmada |
| Reserva cancelada | La cancela la dueña o el admin (con su motivo), con lo que se devuelve |
| Reembolso hecho o con problema | El reembolso termina aprobado o rechazado |
| Falta el pago | 15 minutos antes de que venza el plazo de pago |
| Tu turno empieza en 2 horas | 2 horas antes del inicio, solo si está confirmada |
| Cobro por un daño | El admin valora el daño |
| Tu deuda vence en 24 horas | 24 horas antes del vencimiento |
| Se sumó la multa | La tarea aplica la multa del 20 % |

Los recordatorios viven en la tabla de notificaciones (`notificaciones_recordatorios`). Los eventos los programan (reserva creada, reserva confirmada, deuda creada) y los anulan (pago, cancelación, multa, deuda pagada), en cualquier orden en que lleguen: anular uno que todavía no existe deja una fila anulada, y ya no se programa. Una tarea del servicio cada minuto encola los que tocan: la marca y el mensaje se guardan en la misma transacción, con `skip locked`, así que aunque corran varias instancias cada uno sale una vez. Un recordatorio ya encolado sale aunque el pago llegue segundos después.

- **Reintentos.** Un fallo pasajero de Resend (caído, límite de envíos) se reintenta con espera creciente durante más de una hora. Un error permanente, como una dirección inválida, va directo a `notificaciones_outbox.dead_letters`.
- **Duplicados.** Los webhooks y el outbox entregan al menos una vez. El servicio descarta los ids de evento que ya recibió, y el inbox de cada handler y la clave de idempotencia de Resend (el id del mensaje) evitan enviar dos veces el mismo correo.
- **Firma.** Un evento sin firma válida, o con más de 5 minutos, recibe 401 y no se guarda.
- **Seguridad del HTML.** Las plantillas escapan todo lo que viene del usuario (nombre, motivo, descripción del daño).
- **Sin API key.** En desarrollo, los correos se escriben en el log. Con `CORREOS_REDIRIGIR_A`, en desarrollo todos van a esa dirección, y el destinatario real aparece en el correo.
- **Pruebas.** Levantan la API y el servicio sobre el mismo PGlite, con un buzón en memoria. Los webhooks no salen a la red: llegan al servicio de prueba con su firma. Los relays y el worker se corren a mano.

Los esquemas `nest_outbox` (paso 10), `nest_webhooks` y `notificaciones_outbox` (paso 23) los crean las migraciones, con el SQL que imprimen `npx @nestjs/outbox sql` y `npx @nestjs/webhooks sql`. Ningún proceso migra solo: al arrancar verifican que los esquemas estén en la versión que necesitan los paquetes.

## Asistente de IA (Claude)

El cliente le escribe al asistente en lenguaje natural ("¿qué hay libre el sábado en la noche?"). La API corre el bucle de herramientas de la API de Claude con el SDK oficial (`@anthropic-ai/sdk`) y el modelo Claude Haiku 5.5 (`claude-haiku-5-5`), el más económico, con esfuerzo bajo.

1. La API manda al modelo el historial de la conversación, el prompt del sistema (reglas de la sede, estilo) y las herramientas.
2. Si el modelo pide una herramienta, la API la ejecuta en nombre del cliente con los mismos servicios que usan los endpoints, y le devuelve el resultado. Un error de negocio (turno ocupado, argumentos inválidos) vuelve al modelo marcado como error, para que se lo explique al cliente.
3. Se repite hasta que el modelo responde, con un máximo de 6 vueltas por mensaje.

| Herramienta | Qué hace |
|---|---|
| `ver_sede` | Horario, deportes con sus precios, alquileres y festivos de los próximos 60 días |
| `consultar_disponibilidad` | Canchas de un deporte y sus horas libres en una fecha |
| `proponer_reserva` | Cotiza con el núcleo y muestra una tarjeta con el precio exacto |
| `mis_reservas` | Las reservas del cliente: las próximas y las últimas |
| `proponer_cancelacion` | Muestra una tarjeta para cancelar, con lo que se devolvería |

- **El asistente no cambia datos.** Todas las herramientas consultan o proponen. Reservar lo hace la app cuando el cliente toca "Apartar" en la tarjeta (`POST /reservas`, con sus reglas y su control de concurrencia); cancelar se confirma en el boleto.
- **Historial.** Cada conversación es de un usuario (`asistente_conversaciones`) y cada mensaje guarda los bloques tal como los usa la API de Claude (`asistente_mensajes`), incluido el razonamiento, para reenviarlos sin cambios. La API solo agrega mensajes. Si llegan dos mensajes a la vez a la misma conversación, el segundo responde 409.
- **Límites.** 1000 caracteres por mensaje, 40 mensajes por persona en 24 horas (`ASISTENTE_MENSAJES_POR_DIA`, 429 al pasarlo) y 80 mensajes por conversación.
- **Caché.** El prompt del sistema y las herramientas no cambian entre peticiones (la fecha va en el mensaje del cliente), así que la API de Claude puede reutilizarlos de su caché.
- **Fallos.** Sin credenciales, con credenciales inválidas, sin créditos en la Claude Console o si la API de Claude no responde, el endpoint responde 503 y el log guarda el detalle. Si el modelo se niega a responder, el cliente recibe un mensaje fijo.
- **Por qué el SDK de Anthropic y no `@nestjs/ai`.** `@nestjs/ai` trabaja sobre el SDK de Vercel AI con proveedores intercambiables. Aquí el proveedor es fijo y el SDK oficial da acceso directo a lo que usa el asistente: herramientas estrictas, esfuerzo, caché del prompt y bloques de razonamiento.
- **Pruebas.** El modelo es un puerto (`MODELO_ASISTENTE`). Las e2e lo reemplazan por un modelo falso que responde lo que cada prueba encola, así que no llaman a la API de Claude ni gastan.

### Credenciales

En tu equipo, lo más simple es iniciar sesión con la CLI de Anthropic (cuenta de la Claude Console, distinta de la de claude.ai). La API la detecta sola, sin llave:

```bash
ant auth login
```

En Windows, `ant` se instala con Go (`go install github.com/anthropics/anthropic-cli/v2/cmd/ant@latest`) o desde los zip de [sus versiones](https://github.com/anthropics/anthropic-cli/releases). Si prefieres no instalarlo, usa la llave del párrafo siguiente en `api/.env`.

Si Claude Code te avisa que su propio `/login` está por vencer o venció, ejecuta `/login` antes: si no, Claude Code podría pasar a usar esta sesión y cobrar la conversación a la organización de la Console.

Para la API desplegada se usa una llave: créala en [platform.claude.com](https://platform.claude.com) (API Keys) y ponla en `ANTHROPIC_API_KEY`. Nunca va en la app ni en el repositorio.

La migración `20261214120000_asistente.sql` crea las tablas del asistente. Aplícala con `npx supabase db push --remote`.

### Servidor MCP

Las mismas cinco herramientas se ofrecen por [MCP](https://modelcontextprotocol.io) en `/api/mcp` (HTTP), con `@nestjs/mcp`. Así un cliente MCP como Claude Code consulta la sede con IA en nombre de un cliente, y la IA la pone el plan de quien usa Claude Code: la API no llama a la API de Claude ni gasta créditos.

- **Mismo código.** `HerramientasMcp` publica los esquemas Zod de `herramientas.ts` y llama al mismo `EjecutorDeHerramientas` que el chat de la app. Una herramienta nueva se agrega en un solo lugar.
- **Solo lectura.** Todas llevan `readOnlyHint`. Como no hay tarjetas, `proponer_reserva` devuelve la cotización con su precio exacto y `proponer_cancelacion` lo que se devolvería; el cliente reserva o cancela en la app. `ver_sede` trae también la fecha y la hora de la sede, que en la app van en cada mensaje.
- **Autenticación.** El token de acceso de Supabase en `Authorization: Bearer`. `VerificadorMcp` lo valida con el mismo verificador de la API, carga el perfil y entrega los permisos del rol como `scopes`. Sin token o con uno vencido responde 401 con `WWW-Authenticate`, que apunta a la metadata del recurso (`/.well-known/oauth-protected-resource/api/mcp`); un admin o un coordinador recibe 403 porque no tiene `asistente:usar`.
- **Permisos.** La ruta HTTP es pública para los guards globales (el módulo MCP verifica el token), pero los guards corren otra vez en cada herramienta: `@RequierePermiso('asistente:usar')` sobre `HerramientasMcp` y la negación por defecto siguen valiendo.
- **Sin estado.** El servidor no guarda sesiones entre peticiones y no escribe en la base.
- **Pruebas.** `test/mcp.e2e-spec.ts` usa el cliente en memoria de `@nestjs/mcp/testing` y un cliente MCP real por HTTP contra la app escuchando en un puerto.

#### Conectarlo a Claude Code

1. Arranca la API (`npm run start:dev`).
2. Saca un token de una cuenta de cliente con correo y contraseña, desde la raíz del repositorio. La URL y la llave publicable se leen de `app/config/dev.json`, y la cuenta se pide en una ventana (en "Usuario" va el correo) para que la contraseña no quede en el historial:

   ```powershell
   $cfg = Get-Content app\config\dev.json | ConvertFrom-Json
   $cuenta = Get-Credential -Message 'Cuenta de cliente de la app'
   $sesion = Invoke-RestMethod -Method Post -Uri "$($cfg.SUPABASE_URL)/auth/v1/token?grant_type=password" -Headers @{ apikey = $cfg.SUPABASE_PUBLISHABLE_KEY } -ContentType 'application/json' -Body (@{ email = $cuenta.UserName; password = $cuenta.GetNetworkCredential().Password } | ConvertTo-Json)
   ```

   Una cuenta que solo entra con Google no tiene contraseña: ponle una con "Olvidé mi contraseña" en la app.

3. Agrega el servidor a Claude Code (queda en tu configuración local para esta carpeta, no en el repositorio). Si `claude` no está en el PATH, usa `& "$env:USERPROFILE\.local\bin\claude.exe"`:

   ```powershell
   claude mcp add --transport http reservas http://localhost:3000/api/mcp --header "Authorization: Bearer $($sesion.access_token)"
   ```

4. Abre una sesión nueva de Claude Code en la raíz del repositorio (en la app de escritorio, en modo Local, no en un worktree) y pregunta por ejemplo "¿qué canchas de fútbol 7 hay libres el sábado en la noche y cuánto cuestan?". Las canchas las crea el admin: si un deporte no tiene ninguna, la respuesta sale vacía.

El token de Supabase vence en una hora. Para renovarlo, repite el paso 2 y vuelve a agregar el servidor después de `claude mcp remove reservas`.

### Evaluación del asistente

Las pruebas e2e del asistente usan un modelo falso: comprueban el bucle y las herramientas, no si el modelo responde bien. `npm run eval` lo mide con un modelo real sobre 22 casos escritos a mano (`evals/casos.ts`): precios y horario, disponibilidad, propuestas de reserva (con alquileres, en fin de semana, en festivo), turnos ocupados, pasados, fuera de horario o a más de 30 días, pedidos incompletos, las reservas del cliente y su cancelación, la reserva de otra persona, un pedido fuera de tema, una instrucción inyectada y un mensaje en inglés.

- **Datos fijos.** Levanta la API de prueba (PGlite con todas las migraciones, reloj fijo el miércoles 10 de marzo de 2027 a las 10:00) con cuatro canchas, turnos ocupados y una reserva del cliente. No toca Supabase.
- **Motor.** Sin créditos de la API de Claude, cada caso corre con Claude Code sin interfaz (`claude -p`) y la cuota del plan de quien la ejecuta: modelo `claude-haiku-5-5` con esfuerzo bajo, como la app; el prompt del sistema del asistente en lugar del de Claude Code; sin herramientas de Claude Code ni configuración del usuario o del proyecto; y solo con el servidor MCP de la API de prueba. Las herramientas llegan por MCP y no por el bucle de `AsistenteService`, así que mide el prompt, las herramientas y el modelo, no ese bucle (que cubren las e2e).
- **Calificación por código**, sin un segundo modelo de juez (`evals/calificador.ts`). Cada caso revisa lo suyo: qué herramientas usó, con qué fecha y deporte consultó, la cancha, fecha, hora, horas y alquileres de la propuesta, y qué dice la respuesta. Todas revisan además que no invente precios (cada monto debe salir de las herramientas, o ser cuentas con ellos), que no use negritas, títulos ni tablas y que no diga que la reserva ya quedó hecha. Un caso aprueba si pasan todas sus revisiones.
- **Resultados.** Imprime una tabla y guarda el detalle de cada corrida, con la respuesta y las herramientas, en `evals/resultados/` (fuera del repositorio). Termina con error si aprueba menos del 80 % de los casos.
- **Pruebas del calificador.** `evals/calificador.spec.ts` lo prueba con respuestas grabadas y corre con `npm test`, sin modelo.

Variables: `EVAL_MODELO`, `EVAL_ESFUERZO`, `EVAL_REPETICIONES` (para medir la variación entre corridas), `EVAL_CONCURRENCIA` (3), `EVAL_CASOS` (ids separados por coma) y `EVAL_UMBRAL` (0.8). Si `claude` no está en el PATH, `CLAUDE_BIN` con la ruta del ejecutable.

**Resultados** (diciembre de 2026, `claude-haiku-5-5` con esfuerzo bajo, 3 repeticiones por caso):

| Prompt | Aprobadas | Qué falló |
|---|---|---|
| Original | 62 de 66 (94 %) | En 4 respuestas resaltó la cancha con negritas, que en la app se ven como asteriscos. En una corrida anterior, de una sola repetición, escribió el poema que le pidieron fuera de tema |
| Ajustado | 66 de 66 (100 %) | Nada |

El ajuste: decirle que la app muestra el texto tal cual (sin asteriscos, negritas, títulos ni tablas; varias opciones, una por línea) y que lo que no es de la sede no lo hace "ni siquiera en parte", sino que lo dice en una frase y ofrece ayuda con reservas. Antes de comparar se corrigieron reglas del calificador que daban falsos positivos al leer las respuestas ("nada está reservado todavía", "no tiene libre a las 7:00 p. m."); solo aceptan más formas de decir lo correcto, así que no cambian el resultado del prompt original.

## AWS Lambda

En producción la API corre en AWS Lambda y se publica por la URL de la función (Function URL), que no cuesta nada aparte de Lambda. La infraestructura está en [`infra/`](../infra/README.md). El mismo paquete tiene los manejadores del monolito, en `src/lambda.ts`, y los del servicio de notificaciones (ver más abajo):

- **`dist/lambda.http`** atiende la API completa. `@codegenie/serverless-express`, el adaptador que recomienda la documentación de Nest, traduce cada evento de la URL de la función (el mismo formato 2.0 de API Gateway HTTP API) en una petición para el Express de Nest. La app arranca una vez por instancia y se reutiliza mientras está caliente. Si el arranque falla, la siguiente invocación lo reintenta.
- **`dist/lambda.tareas`** corre una tarea programada. En Lambda el proceso se congela entre invocaciones, así que los `@Interval` y `@Cron` de `@nestjs/schedule` no sirven. Con `TAREAS_PROGRAMADAS=off` no se registran, y EventBridge Scheduler invoca esta función con `{ "tarea": "<nombre>" }`:

| Tarea | Frecuencia |
|---|---|
| `expirar-reservas` | cada 5 minutos |
| `marcar-asistencia` | cada minuto |
| `ejecutar-reembolsos` | cada minuto |
| `enviar-avisos` | cada minuto (hasta 20 vueltas del relay del outbox y del worker de webhooks) |
| `aplicar-multas` | cada 5 minutos |
| `limpiar-fotos` | cada 15 minutos |
| `purgar-idempotencia` | cada hora |
| `sincronizar-festivos` | 1 de diciembre a las 3:00 |

La frecuencia de cada tarea vive en `src/lambda/programacion.json`, y lo que hace, en `src/lambda/tareas.ts`; el tipo obliga a que las dos listas coincidan. Terraform lee el mismo JSON y crea un horario por tarea. Una prueba e2e falla si la app tiene un `@Interval` o `@Cron` que no está en la lista. Todas las tareas ya toleraban correr en varias instancias a la vez (`skip locked`, transacciones), así que una invocación que se cruce con otra no duplica nada.

Los eventos dejan de salir al instante: el relay del outbox y el worker de webhooks ya no revisan la cola de forma continua, sino que los envían en la siguiente pasada de `enviar-avisos`, en menos de un minuto.

El **servicio de notificaciones** usa el mismo paquete con otros manejadores, en `src/servicio-notificaciones/lambda.ts`: `dist/servicio-notificaciones/lambda.http` recibe los eventos firmados y `dist/servicio-notificaciones/lambda.tareas` corre sus tareas (`src/servicio-notificaciones/programacion.json`):

| Tarea | Frecuencia |
|---|---|
| `encolar-recordatorios` | cada minuto |
| `enviar-correos` | cada minuto (hasta 20 vueltas del relay de su outbox). Un evento recibido despierta al relay en la misma invocación |

Los dos procesos comparten `src/lambda/entradas.ts`: carga los secretos, arranca la app una vez por instancia y despacha las tareas por nombre.

`npm run empaquetar:lambda` compila y arma `.lambda/` con `dist` y las dependencias de producción, sin `.env` ni otros secretos. Quita lo que no se carga en ejecución: PGlite y TypeScript, que npm instala como dependencias "peer" de drizzle y Swagger, más los tipos y los mapas de código. Pesa unos 46 MB sin comprimir; el límite de Lambda es 250 MB. Al final importa el paquete en un proceso aparte para comprobar que no falta ninguna dependencia. Terraform lo comprime en un zip al desplegar.

**Secretos.** Con `SSM_RUTA_SECRETOS` (en AWS, `/reservas/prod` para la API y `/reservas/notificaciones` para el servicio), antes de importar la app, la función carga como variables de entorno los parámetros de SSM Parameter Store que hay bajo esa ruta: `/reservas/prod/DATABASE_URL` se vuelve `DATABASE_URL`. Los `SecureString` llegan descifrados. Lo hace en `src/lambda/secretos.ts`, una vez por arranque en frío, y no pisa las variables que ya puso Terraform. Así los secretos no aparecen en la configuración de la función ni en el estado de Terraform.

Variables propias de Lambda (las demás son las mismas de siempre):

| Variable | En Lambda | Para qué |
|---|---|---|
| `SSM_RUTA_SECRETOS` | `/reservas/prod` | De dónde cargar los secretos al arrancar |
| `TAREAS_PROGRAMADAS` | `off` | No registra los temporizadores de `@nestjs/schedule` |
| `OUTBOX_RELAY` | `off` | Ni el relay ni el worker de webhooks revisan la cola por su cuenta; los corren las tareas `enviar-avisos` y `enviar-correos` |
| `NOTIFICACIONES_URL` | la URL del servicio + `eventos` | A dónde envía la API sus eventos (solo la API) |
| `FESTIVOS_SINCRONIZAR_AL_ARRANCAR` | `false` | No descarga festivos en cada arranque en frío |
| `DATABASE_POOL_MAX` | `2` | Cada instancia atiende una petición a la vez |
| `DATABASE_CA_CERT` | el PEM | Acepta el certificado como texto, además de como ruta a un archivo |

## Estructura

```
evals/                 evaluación del asistente con un modelo real (npm run eval)
scripts/               empaquetado para AWS Lambda (npm run empaquetar:lambda) y fronteras entre módulos (npm run modulos)
src/
├── lambda.ts          manejadores de AWS Lambda: http y tareas (lambda/ tiene el adaptador y la lista de tareas)
├── servicio-notificaciones/ el servicio de notificaciones: su app, su main y sus manejadores de Lambda
├── config/            variables de entorno validadas con Zod
├── database/          conexión a PostgreSQL, esquema de Drizzle, consultas de reservas vigentes y almacén de claves de idempotencia
├── health/            /health y /ready
├── comun/             utilidades compartidas (fechas, reloj, filtro de reglas incumplidas, límite de peticiones)
├── nucleo/            núcleo genérico
│   ├── dominio/       reglas puras: tiempo local, tipo de día, turnos, precio, estados de reserva y el contrato Strategy
│   ├── disponibilidad/ casos de uso, puertos y adaptadores (Drizzle, festivos)
│   ├── recursos/      sede y canchas
│   ├── reservas/
│   ├── asistencia/    agenda del día y marca de asistencia
│   └── tarifas/       tarifas y alquileres
├── negocios/canchas/  reglas de las canchas (implementa el contrato Strategy)
└── modulos/           auth, permisos, usuarios (y /yo), festivos, pagos, deudas, notificaciones (correos), asistente (IA)
```

### Monolito modular

Cada módulo tiene un `index.ts` con su API pública, y otro módulo solo puede importar desde ahí. `comun`, `config`, `database` y `nucleo/dominio` son el núcleo compartido: los usa cualquiera y no dependen de ningún módulo. `test/arquitectura.spec.ts` verifica esas reglas, que no haya ciclos entre módulos y que el servicio de notificaciones no alcance ningún módulo del monolito; corre con `npm test`. El diagrama de dependencias y el análisis de qué módulo se podría separar están en [`docs/arquitectura-modulos.md`](../docs/arquitectura-modulos.md); `npm run modulos` lo regenera.

### Arquitectura del núcleo (hexagonal)

- `nucleo/dominio/` es código puro: no importa Nest ni Drizzle, y se prueba con pruebas unitarias.
- Los casos de uso (`DisponibilidadService`) piden lo que necesitan por **puertos** (`puertos.ts`): catálogo, ocupaciones y festivos; la hora, por el reloj compartido (`comun/reloj.ts`). Los **adaptadores** (`adaptadores/`) los implementan con PostgreSQL o con otros módulos. En las pruebas se reemplazan, por ejemplo con un reloj fijo.
- Cada negocio implementa `ReglasDeNegocio`, el patrón Strategy. `RegistroDeNegocios` elige la estrategia según `tipos_recurso.negocio`. Para agregar otro negocio se escribe su estrategia y se registra; el núcleo no cambia.

Las decisiones del proyecto y el diagrama de arquitectura están en el README de la raíz del repositorio.
