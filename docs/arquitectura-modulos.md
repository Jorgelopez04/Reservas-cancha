# Arquitectura: monolito modular

La API es un solo proceso de NestJS dividido en módulos con fronteras explícitas. Es el punto de partida de la fase 4: antes de sacar un módulo como microservicio, cada uno tiene que hablar con los demás solo por una API pública, sin ciclos.

## Las piezas

| Pieza | Carpetas | Qué es |
|---|---|---|
| Núcleo compartido | `comun`, `config`, `database`, `nucleo/dominio` | Lo que usan todos: utilidades, configuración, el esquema de la base y el dominio puro (reglas de negocio sin Nest ni base de datos). Se importa archivo por archivo |
| Núcleo de reservas | `nucleo/*` | Disponibilidad, reservas, recursos, tarifas y asistencia. Disponibilidad y reservas siguen la arquitectura hexagonal: puertos y adaptadores |
| Negocios | `negocios/*` | Las reglas propias de cada tipo de negocio. Hoy, canchas |
| Módulos de soporte | `modulos/*` | Autenticación, permisos, usuarios, pagos, deudas, festivos, notificaciones y el asistente de IA |
| Aplicación | `app.module.ts`, `main.ts`, `lambda/` | Arma la app con los módulos. Nadie depende de ella |

Cada módulo tiene un `index.ts` con su API pública: lo único que otro módulo puede importar.

## Las reglas

1. Un módulo solo entra a otro por su `index.ts`.
2. El núcleo compartido no depende de ningún módulo, y el dominio no depende de nada fuera de sí mismo.
3. Nadie depende de la aplicación.
4. No hay ciclos entre módulos.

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

`reservas` es el centro: cuatro módulos cambian su estado. "Avisos" es el `Notificador` del núcleo compartido (`comun/avisos`): lee esas tablas dentro de la transacción del hecho para armar el evento. Notificaciones ya no lee ni escribe ninguna tabla ajena.

## Candidatos a microservicio

| Módulo | A favor | En contra |
|---|---|---|
| Notificaciones | Autosuficiente desde el paso 22: recibe eventos con datos por el outbox, tiene su propia tabla y nadie depende de él | Lo que se separa es el transporte: el outbox entrega en el mismo proceso, y como servicio los eventos tendrían que viajar por red |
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

**El contrato es público.** Cambiar la forma de un evento obliga a actualizar juntos al que lo publica y al que lo consume. Agregar un campo opcional no rompe a nadie.
