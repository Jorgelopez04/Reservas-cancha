# Modelo de datos

Fuente de verdad: [`supabase/migrations`](../supabase/migrations). El esquema de Drizzle ([`api/src/database/esquema.ts`](../api/src/database/esquema.ts)) la refleja, y una prueba falla si se desalinean.

## Diagrama

```mermaid
erDiagram
    perfiles ||--o{ reservas : "hace"
    sedes ||--o{ recursos : "tiene"
    tipos_recurso ||--o{ recursos : "clasifica"
    tipos_recurso ||--o{ tarifas : "tiene precio"
    recursos ||--o{ reservas : "se reserva"
    reservas ||--o{ reserva_alquileres : "incluye"
    catalogo_alquiler ||--o{ reserva_alquileres : "se alquila"
    reservas ||--o{ reportes_dano : "puede tener"
    perfiles ||--o{ reportes_dano : "reporta / valora"
    reportes_dano ||--o{ evidencias_dano : "fotos (máx. 5)"
    reportes_dano ||--o| deudas : "genera"
    perfiles ||--o{ deudas : "debe"
    reservas ||--o{ pagos : "cobro / reembolso"
    deudas ||--o{ pagos : "pago"

    perfiles {
        uuid id PK "= auth.users.id"
        text nombre
        text rol "cliente | coordinador | admin"
    }
    sedes {
        uuid id PK
        text nombre
        time hora_apertura "06:00"
        time hora_cierre "23:00"
        text zona_horaria "America/Bogota"
    }
    tipos_recurso {
        uuid id PK
        text codigo "futbol_5, tenis..."
        text negocio "canchas"
    }
    recursos {
        uuid id PK
        uuid sede_id FK
        uuid tipo_recurso_id FK
        text nombre
        text ubicacion
        boolean activo
    }
    tarifas {
        uuid tipo_recurso_id FK
        text tipo_dia "entre_semana | fin_de_semana_festivo"
        integer precio_hora
    }
    festivos {
        date fecha PK
        text nombre
    }
    reservas {
        uuid id PK
        uuid cliente_id FK
        uuid recurso_id FK
        timestamptz inicio
        timestamptz fin
        text estado
        integer precio_total "recurso + alquileres"
        timestamptz pago_vence_en
    }
    catalogo_alquiler {
        uuid id PK
        text codigo "balon | petos"
        integer precio
    }
    reserva_alquileres {
        uuid reserva_id PK
        uuid articulo_id PK
        integer cantidad
        integer precio_unitario
    }
    reportes_dano {
        uuid id PK
        uuid reserva_id FK
        text estado "pendiente_valoracion | valorado | descartado"
        integer valor
    }
    evidencias_dano {
        uuid id PK
        uuid reporte_id FK
        text ruta_storage
    }
    deudas {
        uuid id PK
        uuid cliente_id FK
        integer monto
        integer multa "20 % al vencer"
        timestamptz vence_en "creación + 72 h"
        timestamptz pagada_en
    }
    pagos {
        uuid id PK
        uuid reserva_id FK "o deuda_id"
        text tipo "cobro | reembolso"
        integer monto
        text referencia "única"
    }
```

## Estados de una reserva

```mermaid
stateDiagram-v2
    [*] --> pendiente_pago
    pendiente_pago --> confirmada: pago aprobado
    pendiente_pago --> expirada: no pagó a tiempo
    pendiente_pago --> cancelada
    confirmada --> cancelada
    confirmada --> asistio: coordinador
    confirmada --> no_asistio: coordinador (desde 15 min tras el inicio)
```

Ocupan la cancha `pendiente_pago`, `confirmada`, `asistio` y `no_asistio`. `cancelada` y `expirada` la liberan.

## Cómo se evitan las reservas solapadas

La tabla `reservas` tiene esta restricción:

```sql
constraint reservas_sin_solape exclude using gist (
  recurso_id with =,
  tstzrange(inicio, fin, '[)') with &&
) where (estado in ('pendiente_pago', 'confirmada', 'asistio', 'no_asistio'))
```

Si dos peticiones intentan reservar horarios que se cruzan en la misma cancha, PostgreSQL acepta una y rechaza la otra con el error `23P01`, aunque lleguen al mismo tiempo. La garantía está en la base de datos, no en el código de la API. El rango es semiabierto (`[)`): una reserva de 7 a 8 y otra de 8 a 9 no se cruzan.

## Reglas que viven en la base y reglas que viven en la API

| En la base (universales) | En la Strategy de canchas (API) |
|---|---|
| El fin va después del inicio | Bloques de 1 h que empiezan en hora en punto, máximo 3 h |
| Sin solapes por recurso | Horario de la sede (6:00 a 23:00) |
| Máximo 5 fotos por reporte | Cancelar con 5 h de anticipación |
| Un pago es de una reserva o de una deuda | Multa del 20 % y plazo de 72 h |
| Precios no negativos, estados válidos | Liberar la reserva sin pagar 2 h antes del inicio |

## Seguridad

RLS está activado en todas las tablas y no hay políticas: los roles `anon` y `authenticated` de Supabase no pueden leer ni escribir nada. Solo la API, que se conecta con el rol dueño de las tablas, entra a la base de datos. El trigger que crea el perfil siempre asigna el rol `cliente`; el rol nunca se toma de los datos que envía quien se registra.
