# Arquitectura: monolito modular

La API es un monolito de NestJS dividido en módulos con fronteras explícitas, y notificaciones corre en su propio proceso. Este documento cuenta cómo se llegó ahí en la fase 4 (pasos 21 a 25): primero las fronteras dentro del monolito, después un módulo autosuficiente, después el servicio aparte y su contrato. El balance está al final.

## Las piezas

| Pieza | Carpetas | Qué es |
|---|---|---|
| Núcleo compartido | `comun`, `config`, `database`, `nucleo/dominio` | Lo que usan todos: utilidades, configuración, el esquema de la base y el dominio puro (reglas de negocio sin Nest ni base de datos). Se importa archivo por archivo |
| Núcleo de reservas | `nucleo/*` | Disponibilidad, reservas, recursos, tarifas y asistencia. Disponibilidad y reservas siguen la arquitectura hexagonal: puertos y adaptadores |
| Negocios | `negocios/*` | Las reglas propias de cada tipo de negocio. Hoy, canchas |
| Módulos de soporte | `modulos/*` | Autenticación, permisos, usuarios, pagos, deudas, festivos, notificaciones y el asistente de IA |
| Aplicación | `app.module.ts`, `main.ts`, `lambda/`, `servicio-notificaciones/` | Arma cada app con sus módulos: el monolito y el servicio de notificaciones. Nadie depende de ella |

Cada módulo tiene un `index.ts` con su API pública: lo único que otro módulo puede importar.

## Las reglas

1. Un módulo solo entra a otro por su `index.ts`.
2. El núcleo compartido no depende de ningún módulo, y el dominio no depende de nada fuera de sí mismo.
3. Nadie depende de la aplicación.
4. No hay ciclos entre módulos.
5. Desde los puntos de entrada del servicio de notificaciones solo se alcanza notificaciones y el núcleo compartido, import tras import: ningún módulo del monolito entra en su proceso.

`api/test/arquitectura.spec.ts` las verifica en cada `npm test`, también en el CI. Si un import rompe una regla, la prueba dice cuál archivo y por qué. Las pruebas (`*.spec.ts`) pueden mirar por dentro de los módulos.

## Dependencias entre módulos

Sin el núcleo compartido, que lo usan todos. `npm run modulos` (en `api/`) regenera el diagrama, y la prueba falla si quedó desactualizado.

<!-- diagrama: npm run modulos -->
```mermaid
flowchart LR
  subgraph modulos["Módulos de soporte"]
    modulos_asistente["asistente"]
    modulos_auth["auth"]
    modulos_deudas["deudas"]
    modulos_festivos["festivos"]
    modulos_pagos["pagos"]
    modulos_permisos["permisos"]
    modulos_usuarios["usuarios"]
  end
  subgraph nucleo["Núcleo de reservas"]
    nucleo_asistencia["asistencia"]
    nucleo_disponibilidad["disponibilidad"]
    nucleo_recursos["recursos"]
    nucleo_reservas["reservas"]
    nucleo_tarifas["tarifas"]
  end
  subgraph negocios["Negocios"]
    negocios_canchas["canchas"]
  end
  health["health"]
  health --> modulos_auth
  modulos_asistente --> modulos_auth
  modulos_asistente --> modulos_festivos
  modulos_asistente --> modulos_permisos
  modulos_asistente --> nucleo_disponibilidad
  modulos_asistente --> nucleo_recursos
  modulos_asistente --> nucleo_reservas
  modulos_asistente --> nucleo_tarifas
  modulos_deudas --> modulos_auth
  modulos_deudas --> modulos_permisos
  modulos_festivos --> modulos_permisos
  modulos_pagos --> modulos_auth
  modulos_pagos --> modulos_deudas
  modulos_pagos --> modulos_permisos
  modulos_permisos --> modulos_auth
  modulos_usuarios --> modulos_auth
  modulos_usuarios --> modulos_permisos
  nucleo_asistencia --> modulos_auth
  nucleo_asistencia --> modulos_permisos
  nucleo_asistencia --> nucleo_disponibilidad
  nucleo_disponibilidad --> modulos_festivos
  nucleo_disponibilidad --> modulos_permisos
  nucleo_disponibilidad --> negocios_canchas
  nucleo_recursos --> modulos_auth
  nucleo_recursos --> modulos_permisos
  nucleo_reservas --> modulos_auth
  nucleo_reservas --> modulos_permisos
  nucleo_reservas --> nucleo_disponibilidad
  nucleo_tarifas --> modulos_auth
  nucleo_tarifas --> modulos_permisos
```
<!-- fin del diagrama -->

## Qué se corrigió para llegar aquí

| Problema | Corrección |
|---|---|
| Autenticación y permisos dependían uno del otro: `GET /yo` estaba en autenticación y usaba los permisos | `/yo` pasó al módulo de usuarios, que ya dependía de los dos |
| Disponibilidad y reservas dependían una de la otra por la consulta de reservas vigentes | La consulta pasó a `database/reservas-vigentes.ts`: es una condición sobre la tabla compartida |
| Notificaciones y reservas dependían una de la otra por el tipo `Devolucion` | El tipo pasó al dominio (`nucleo/dominio/devoluciones.ts`) |
| Casi todos los módulos importaban disponibilidad solo para tener la hora (`RELOJ`) | El reloj pasó al núcleo compartido (`comun/reloj.ts`) como módulo global |
| El dominio dependía del esquema de la base por los estados de una reserva | Los estados pasaron al dominio (`nucleo/dominio/estados-reserva.ts`); el esquema los toma de ahí |
| El límite de peticiones (núcleo compartido) importaba un tipo de autenticación | Declara el tipo mínimo que necesita |

## El acoplamiento que queda: la base de datos

Los módulos ya no se acoplan por código, pero todos usan una sola base. Para sacar un módulo como servicio importa quién escribe en cada tabla: una tabla con un solo escritor puede irse con su módulo; una con varios obliga a cambiar el diseño primero.

| Tabla | La escriben | La leen además |
|---|---|---|
| `reservas` | reservas, pagos, deudas, asistencia | disponibilidad, recursos, avisos |
| `reserva_alquileres` | reservas | ninguno |
| `deudas` | deudas, pagos | reservas, avisos |
| `pagos` | pagos, deudas | avisos |
| `perfiles` | autenticación | asistencia, deudas, reservas, avisos |
| `recursos`, `sedes` | recursos | disponibilidad, reservas, pagos, deudas, asistencia, avisos |
| `tarifas`, `catalogo_alquiler` | tarifas | disponibilidad, reservas |
| `reportes_dano`, `evidencias_dano` | deudas | avisos |
| `festivos` | festivos | ninguno (los demás pasan por su servicio) |
| `asistente_conversaciones`, `asistente_mensajes` | asistente | ninguno |
| `notificaciones_recordatorios` | notificaciones | ninguno |
| esquema `nest_outbox` | el monolito (sus eventos) | ninguno |
| esquema `nest_webhooks` | el monolito (destino, envíos e intentos) | ninguno |
| esquema `notificaciones_outbox` | notificaciones (eventos recibidos, recordatorios y correos) | ninguno |

`reservas` es el centro: cuatro módulos cambian su estado. "Avisos" es el `Notificador` del núcleo compartido (`comun/avisos`): lee esas tablas dentro de la transacción del hecho para armar el evento. Notificaciones ya no lee ni escribe ninguna tabla ajena.

## Candidatos a microservicio

| Módulo | A favor | En contra |
|---|---|---|
| Notificaciones | Autosuficiente desde el paso 22: recibe eventos con datos, tiene su propia tabla y nadie depende de él. **Separado en el paso 23** | Los eventos viajan por red: hacen falta firma, reintentos y tolerar el desorden |
| Asistente de IA | Sus tablas son solo suyas; se escala y se cobra distinto (llama a la API de Claude) | Usa en proceso los servicios de seis módulos: como servicio aparte, cada herramienta sería una llamada por red a la API |
| Festivos | Aislado: sus tablas son suyas y los demás lo usan por su servicio | Es muy pequeño; separarlo enseña poco |

Se eligió notificaciones: el paso 22 lo dejó autosuficiente dentro del monolito, y el paso 23 lo saca a su propio proceso.

## Notificaciones autosuficiente (paso 22)

Antes, cada correo volvía a leer la reserva o la deuda justo antes de enviarse, y los recordatorios se marcaban en `reservas` y `deudas`. Para eso notificaciones leía seis tablas ajenas y escribía en dos. Ahora:

- **Los eventos llevan los datos.** `comun/avisos/contrato.ts` es el contrato: cada evento (`reserva.creada`, `reserva.confirmada`, `reserva.cancelada`, `reembolso.terminado`, `deuda.creada`, `deuda.multa`, `deuda.pagada`) trae el nombre y el correo del cliente, la cancha, las horas y los montos del momento en que ocurrió. Las fechas viajan como texto ISO 8601.
- **Publica el que produce el hecho.** El `Notificador` (`comun/avisos/notificador.ts`) es parte del monolito: lee los datos dentro de la transacción del hecho (`database/datos-de-avisos.ts`) y deja el evento en el outbox. Si la transacción se revierte, el evento no existe.
- **Notificaciones tiene su agenda.** `AgendaHandler` programa y anula recordatorios en `notificaciones_recordatorios` según los eventos: una reserva creada programa el aviso de pago, una confirmada lo anula y programa el del turno, una cancelación anula los dos; igual con las deudas. La tarea de cada minuto toma los que tocan y los encola.
- **Nadie depende de notificaciones.** No exporta servicios; los productores solo conocen `comun/avisos`. En el diagrama ya no le llega ninguna flecha.

**Consistencia eventual, aceptada a propósito.** Cada correo cuenta lo que pasó en su momento. Si se paga y el administrador cancela segundos después, al cliente le llegan la confirmación y después la cancelación (los eventos de una misma reserva salen en orden). Un recordatorio de pago ya encolado sale aunque el pago llegue segundos después; uno que todavía no se encolaba se anula. Es el comportamiento normal de un sistema por eventos, y es lo que permite separarlo sin que dependa de que el monolito responda.

**El contrato es público.** Cambiar la forma de un evento obliga a actualizar juntos al que lo publica y al que lo consume. Agregar un campo opcional no rompe a nadie. Desde el paso 24 cada evento tiene un esquema que se valida en la entrada del servicio (ver más abajo).

## Servicio de notificaciones (paso 23)

Notificaciones es ahora un proceso aparte: otra app de Nest (`NotificacionesAppModule`) en el mismo repositorio, con su propio `main`, sus propias funciones de Lambda y su propio outbox. Comparte con el monolito el código del núcleo compartido, las dependencias y el CI, pero no su proceso.

```mermaid
flowchart LR
  subgraph monolito["Monolito"]
    hecho["Transacción del hecho"] --> outbox1[("nest_outbox")]
    outbox1 --> relay1["Relay"] --> envios[("nest_webhooks")]
    envios --> worker["Worker de webhooks"]
  end
  worker -- "POST /eventos firmado (Standard Webhooks)" --> eventos
  subgraph servicio["Servicio de notificaciones"]
    eventos["EventosController"] --> outbox2[("notificaciones_outbox")]
    outbox2 --> relay2["Relay"] --> agenda["Agenda"] & correos["Correos"]
    agenda --> recordatorios[("notificaciones_recordatorios")]
    tarea["Tarea de cada minuto"] --> outbox2
  end
  correos --> resend["Resend"]
```

- **El monolito envía cada evento como un webhook firmado.** El `Notificador` ya no deja el evento en el outbox directamente: lo despacha con `@nestjs/webhooks` dentro de la misma transacción del hecho. Después del commit, el relay lo pasa a `nest_webhooks` y el worker lo envía firmado con HMAC-SHA256 (Standard Webhooks: encabezados `webhook-id`, `webhook-timestamp` y `webhook-signature`). Si el servicio no responde, reintenta con espera creciente durante unos dos días.
- **El destino es fijo y lo dice el entorno.** En `@nestjs/webhooks` los destinos son filas de la base; aquí hay uno solo. Al arrancar, `DestinoDeNotificaciones` lo deja con la URL (`NOTIFICACIONES_URL`), todos los tipos del contrato y el secreto (`NOTIFICACIONES_SECRETO`), y lo reactiva si quedó desactivado.
- **El servicio verifica y guarda, después procesa.** `POST /eventos` revisa la firma sobre el cuerpo original y que no tenga más de 5 minutos; si no, responde 401. Un evento válido se guarda en el outbox del servicio, con su reserva o deuda como clave, en la misma transacción que marca su id como recibido: si el monolito lo reenvía, no se guarda dos veces. Los handlers (agenda y correos) son los mismos del paso 22.
- **El desorden se tolera.** Los webhooks no garantizan el orden: con un reintento, la confirmación de una reserva puede llegar antes que su creación. La agenda ya no depende del orden: anular un recordatorio que aún no existe deja una fila anulada sin datos, y el evento que llega después ya no lo programa. Dentro del servicio, los eventos de una misma reserva se procesan en el orden en que llegaron.
- **Su frontera se verifica.** La regla 5 recorre los imports desde `servicio-notificaciones/main.ts` y `servicio-notificaciones/lambda.ts`, también los `import()` dinámicos: si alguno llevara a un módulo del monolito, `npm test` falla y muestra el camino.

**Lo que comparten todavía: la base.** Los dos procesos usan la misma base de Supabase, cada uno con sus esquemas: el monolito no toca `notificaciones_recordatorios` ni `notificaciones_outbox`, y el servicio no toca las tablas del núcleo. Separar la base (un rol de PostgreSQL por proceso, o otra base) es el siguiente paso posible; hoy el código ya no depende de compartirla.

**En desarrollo** son dos procesos: `npm run start:dev` (la API, que compila todo) y, en otra terminal, `npm run start:notificaciones:dev` (el servicio, en el puerto 3001). Los dos leen `api/.env`. **En AWS** son dos funciones más con el mismo paquete (`infra/notificaciones.tf`), con su propio rol y su propia ruta de secretos en SSM (`/reservas/notificaciones`): el servicio no puede leer las llaves de pagos ni de Anthropic, ni el monolito las suyas.

**En las pruebas** corren las dos apps sobre el mismo PGlite. El transporte de webhooks del monolito no sale a la red: entrega cada webhook al servicio de prueba con su firma, y el servicio responde como en producción. `test/servicio-notificaciones.e2e-spec.ts` prueba la entrada del servicio (firma, repetidos, contrato, desorden) y el registro del destino.

## Contrato de eventos validado (paso 24)

Separar el servicio dejó un hueco: la firma prueba que el evento viene del monolito, pero no que tenga la forma que el servicio espera. Un cambio en uno de los dos lados podía llegar a producción y fallar después, dentro de un handler, con un error difícil de rastrear.

- **Una sola fuente de verdad.** `comun/avisos/contrato.ts` define un esquema de Zod por tipo de evento (`ESQUEMAS_DE_EVENTO`): ids como UUID, fechas como instantes ISO 8601, montos no negativos, la devolución sin pago siempre en 0. Los tipos de TypeScript que usan el `Notificador` y los handlers salen de esos esquemas (`z.infer`), así que el código y la validación no pueden separarse.
- **El servicio valida en la entrada.** Después de verificar la firma, `POST /eventos` lee el evento con `leerEvento`. Si no cumple, o si su tipo no existe, responde 422 con los campos que fallaron (solo las rutas y el motivo, nunca los valores, que pueden ser datos personales) y no marca el id como recibido. Lo que el contrato no conoce se descarta antes de guardar.
- **El 422 es para que el monolito reintente.** `@nestjs/webhooks` reintenta toda respuesta fuera de 2xx. Si el monolito sale con un evento nuevo antes que el servicio, sus entregas esperan y se completan cuando el servicio se actualiza; si el problema no se arregla, la entrega termina como fallida en el monolito, a la vista, en vez de perderse. Antes, un tipo desconocido recibía 204 y desaparecía.
- **Versiones.** Agregar un campo opcional es compatible: un servicio con el esquema anterior lo descarta. Quitar un campo, volverlo obligatorio o cambiar su tipo no lo es: eso es un tipo nuevo con sufijo de versión (`reserva.creada.v2`), y el monolito sigue publicando el anterior hasta que el servicio deje de usarlo.
- **Prueba de contrato del lado del monolito.** En las e2e, el transporte de prueba registra cada entrega y lo que respondió el servicio. Al cerrar, toda suite falla si el servicio rechazó algún evento que el monolito publicó, y `correos.e2e-spec.ts` comprueba además que sus flujos publican los siete tipos del contrato y que el servicio los aceptó todos.

## Balance de la fase 4

La fase 4 se planteó como "monolito modular y microservicios". Terminó con un monolito modular verificado y un microservicio real, sacado de él sin reescribirlo.

| Paso | Qué dejó |
|---|---|
| 21. Monolito modular | 14 módulos con API pública (`index.ts`), sin ciclos, con reglas que verifica una prueba en el CI y un diagrama que se regenera solo |
| 22. Notificaciones autosuficiente | Eventos que llevan sus datos, recordatorios en su propia tabla y ninguna lectura de tablas ajenas, todavía dentro del monolito |
| 23. Servicio de notificaciones | Un proceso aparte que recibe los eventos como webhooks firmados, con su outbox, sus funciones de Lambda, su rol y sus secretos |
| 24. Contrato validado | Un esquema por evento, validación en la entrada del servicio, política de versiones y una prueba de contrato del lado del monolito |

### Lo que se separó y lo que no

- **Separado:** el proceso, el despliegue (dos funciones de Lambda más), los secretos (el servicio no puede leer las llaves de pagos ni de Anthropic) y los datos de notificaciones (sus esquemas y tablas). Una caída del servicio no afecta a la API: los eventos esperan en el monolito y se entregan después.
- **Compartido a propósito:**
  - **La base de Supabase.** Cada proceso escribe solo en lo suyo, pero los dos usan el mismo usuario de PostgreSQL. Separarla es el siguiente paso natural: un rol por proceso con permisos solo sobre sus esquemas, sin cambiar código.
  - **El repositorio, las dependencias y el paquete.** Un solo `package.json` y un solo CI. Para un equipo de una persona es lo más barato; con equipos distintos, cada servicio tendría su propio paquete y su propio ritmo de despliegue.
- **Acoplado todavía dentro del monolito:** `reservas` tiene cuatro módulos que la escriben (reservas, pagos, deudas y asistencia), y el `Notificador` lee tablas del núcleo para armar cada evento. Mientras eso sea así, ningún otro módulo del núcleo se puede sacar sin rediseñar antes quién es dueño de cada cambio de estado.

### Qué se separaría después, y cuándo

Separar tiene un costo que aquí se pagó completo: red, firma, reintentos, orden, contrato y dos despliegues. Solo vale la pena cuando un módulo necesita algo que el monolito no le puede dar:

- **El asistente de IA,** si su consumo o su costo crecen distinto al resto. Antes habría que convertir sus herramientas en llamadas a la API pública, porque hoy usa en proceso los servicios de seis módulos.
- **Pagos,** si una pasarela exige aislar las llaves o el cumplimiento normativo lo pide. Antes habría que darle un solo dueño a los cambios de estado de `reservas`.
- **Ninguno más por ahora.** Con un solo equipo y este volumen, el monolito modular da casi todo lo que daría un microservicio (fronteras claras, pruebas por módulo, despliegue simple) sin los costos de la red.

### Lo que enseña

- Las fronteras se verifican, no se prometen: sin la prueba de arquitectura, los ciclos que se corrigieron en el paso 21 habrían vuelto.
- Sacar un servicio fue fácil porque antes se hizo autosuficiente dentro del monolito (paso 22). Lo difícil no fue el proceso nuevo, sino que el módulo dejara de leer datos ajenos.
- Pasar a la red cambia las garantías: el orden, los duplicados y la forma de los datos dejan de estar garantizados y hay que manejarlos a propósito (pasos 23 y 24).
