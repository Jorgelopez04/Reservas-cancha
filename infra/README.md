# Infraestructura en AWS (Terraform)

La API corre en AWS Lambda y la app web en S3 + CloudFront. La base de datos, la autenticación y el almacenamiento de fotos siguen en Supabase. Todo va en `us-east-1`, la región de la base en Supabase, para que la API quede al lado de la base.

```
Navegador ──► CloudFront ──► S3 (app web, privado)
    │
    └──────► URL de la función ──► Lambda reservas-http ──► Supabase (PostgreSQL)
                                          ▲                        ▲
EventBridge Scheduler (8 horarios) ──► Lambda reservas-tareas      │
                                          │                        │
                         eventos firmados ▼                        │
                  URL ──► Lambda reservas-notificaciones-http ─────┤
                                                                   │
EventBridge Scheduler (2 horarios) ──► Lambda reservas-notificaciones-tareas ──► Resend

SSM Parameter Store: secretos de cada proceso en su ruta, al arrancar en frío
```

El monolito (`reservas-*`) y el servicio de notificaciones (`reservas-notificaciones-*`) usan el mismo paquete. Cada uno tiene su rol y su ruta de secretos: `/reservas/prod` y `/reservas/notificaciones`.

| Archivo | Qué crea |
|---|---|
| `arranque/` | El bucket donde Terraform guarda su estado y los roles con que GitHub Actions entra a AWS (OIDC). Se aplica una sola vez, a mano. |
| `api.tf` | Las funciones `reservas-http` y `reservas-tareas` (mismo paquete), la URL pública de la primera, su rol con permisos mínimos y sus logs (14 días). |
| `tareas.tf` | Un horario de EventBridge Scheduler por tarea programada, en hora de Colombia. La lista sale de la API (`api/src/lambda/programacion.json`). |
| `notificaciones.tf` | El servicio de notificaciones: las funciones `reservas-notificaciones-http` (con URL pública, que exige la firma de la API en cada evento) y `reservas-notificaciones-tareas`, su rol, sus logs y sus horarios (`api/src/servicio-notificaciones/programacion.json`). La API recibe su dirección en `NOTIFICACIONES_URL`. |
| `secretos.tf` | Solo `API_URL_PUBLICA` en SSM. Los demás secretos los subes tú (ver abajo): Terraform nunca conoce sus valores. |
| `web.tf` | El bucket privado de la app web y su distribución de CloudFront, que es lo único que puede leerlo. |
| `presupuesto.tf` | Alerta por correo al 80 % de USD 1 al mes, y cuando AWS pronostica que el mes lo va a superar. |

## Costo

Pensado para costar USD 0 con el tráfico de un portafolio:

- **Lambda**: dentro de lo que AWS da gratis cada mes (un millón de invocaciones). Las tareas de los dos procesos suman unas 260 000 al mes.
- **URL de la función** en vez de API Gateway: no cuesta nada aparte de Lambda. API Gateway cobraría al terminar el periodo gratuito.
- **CloudFront, EventBridge Scheduler, SSM Parameter Store** (parámetros estándar, llave `aws/ssm`) y **los dos primeros presupuestos**: gratis en estos volúmenes.
- **S3** (el estado y la app web, unos pocos MB) y **CloudWatch Logs** (14 días): centavos o nada.

Las cuentas nuevas de AWS empiezan en el plan gratuito, con créditos, y se cierran solas a los 6 meses si no se pasan al plan pagado. En el plan pagado, lo de arriba sigue sin costo, y la alerta de presupuesto avisa si algo cambia.

## Requisitos

- Una cuenta de AWS en el plan gratuito. **No actives AWS Organizations ni IAM Identity Center**: usar Organizations pasa la cuenta al plan pagado automáticamente.
- MFA en el usuario raíz, que no se usa para desplegar.
- Un usuario IAM para el día a día, con acceso a la consola, MFA y el permiso `AdministratorAccess`. Sin llaves de acceso: la CLI inicia sesión con la consola (`aws login`) y recibe credenciales temporales.
- Terraform 1.10 o más nuevo y la CLI de AWS 2.32 o más nueva (trae `aws login`).

Iniciar sesión, cada vez que se vaya a desplegar. Abre el navegador; entra con el usuario IAM, no con el raíz:

```powershell
aws login --region us-east-1
```
```powershell
aws sts get-caller-identity
```

Terraform usa las credenciales que la CLI exporta a la terminal (duran lo que dure la sesión de `aws login`):

```powershell
aws configure export-credentials --format powershell | Invoke-Expression
```

## Primer despliegue

1. **Bucket del estado y roles de GitHub** (una sola vez). Anota lo que imprime: el nombre del bucket y los dos roles.

```powershell
terraform -chdir=infra/arranque init
```
```powershell
terraform -chdir=infra/arranque apply
```

2. **Iniciar Terraform** con ese bucket:

```powershell
terraform -chdir=infra init -backend-config="bucket=reservas-tfstate-<cuenta>"
```

3. **Tu correo para las alertas**: copia `infra/terraform.tfvars.example` como `infra/terraform.tfvars` y pon tu correo. Ese archivo no se sube al repositorio. AWS te enviará un correo para confirmar la suscripción a las alertas.

4. **Secretos**: copia `infra/secretos.env.example` como `infra/secretos.env`, llena los valores (los de producción, no los de desarrollo) y súbelos. El archivo no se sube al repositorio, y el script no imprime los valores ni los pasa en la línea de comandos. `-ExecutionPolicy Bypass` permite correr este script sin cambiar la política de Windows:

```powershell
powershell -ExecutionPolicy Bypass -File infra/subir-secretos.ps1
```

   El servicio de notificaciones tiene los suyos en otra ruta: copia `infra/secretos-notificaciones.env.example` como `infra/secretos-notificaciones.env`. `NOTIFICACIONES_SECRETO` va en los dos archivos con el mismo valor, distinto al de desarrollo. Este comando lo genera y lo agrega a los dos sin mostrarlo:

```powershell
$b = New-Object byte[] 32; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); $s = "NOTIFICACIONES_SECRETO=whsec_$([Convert]::ToBase64String($b))"; Add-Content infra/secretos.env $s; Add-Content infra/secretos-notificaciones.env $s; Remove-Variable b, s
```
```powershell
powershell -ExecutionPolicy Bypass -File infra/subir-secretos.ps1 -Archivo infra/secretos-notificaciones.env -Ruta /reservas/notificaciones
```

5. **Empaquetar la API y desplegar**. Terraform muestra el plan y pide confirmación:

```powershell
npm --prefix api run empaquetar:lambda
```
```powershell
terraform -chdir=infra apply
```

6. **Comprobar** que la API arrancó y llega a la base (debe responder `"status":"ok"`):

```powershell
curl.exe "$(terraform -chdir=infra output -raw api_url)/ready"
```

**Cambiar un secreto después**: vuelve a correr el script. Las funciones leen los secretos al arrancar en frío; para que lo tomen ya, cualquier cambio de configuración renueva sus instancias:

```powershell
aws lambda update-function-configuration --function-name reservas-http --description "Secretos actualizados"
```

## Pipeline

`.github/workflows/ci.yml` revisa la infraestructura en cada PR, sin entrar a AWS: `terraform fmt`, `terraform validate` de los dos módulos y el escaneo de seguridad de Checkov. También arma el paquete de Lambda y comprueba que carga.

`.github/workflows/despliegue.yml` entra a AWS por OIDC: GitHub le da a cada ejecución un token firmado y AWS lo cambia por credenciales temporales. No hay llaves de AWS guardadas en GitHub.

- **En cada PR:** `terraform plan` con el rol `github-reservas-plan`, que es de solo lectura. El plan queda en el resumen del job.
- **En cada push a `main`:** `terraform apply` con el rol `github-reservas-despliegue`, luego `GET /ready` a la API desplegada, y al final compila la app web y la publica en S3 (con invalidación de CloudFront).

El rol de despliegue solo acepta tokens del entorno `produccion` de GitHub. Puede administrar los servicios de `infra/` (`PowerUserAccess`, que no incluye IAM) y, en IAM, solo los roles `reservas-*` de la API, así que no puede darse más permisos a sí mismo.

Mientras el repositorio no tenga las variables de AWS, los dos jobs se saltan y el workflow queda en verde. Para activarlo, después del primer despliegue, en GitHub → Settings:

1. **Environments → New environment** `produccion`. En **Deployment branches and tags**, permite solo `main`.
2. **Secrets and variables → Actions → Variables**:

| Variable | Valor |
|---|---|
| `AWS_ROL_PLAN` | `terraform -chdir=infra/arranque output -raw rol_plan` |
| `AWS_ROL_DESPLIEGUE` | `terraform -chdir=infra/arranque output -raw rol_despliegue` |
| `TF_BUCKET_ESTADO` | `terraform -chdir=infra/arranque output -raw bucket_estado` |
| `SUPABASE_URL` | La URL del proyecto de Supabase |
| `SUPABASE_PUBLISHABLE_KEY` | La llave publicable (`sb_publishable_…`), la misma de `app/config/dev.json` |

3. **Secrets and variables → Actions → Secrets**: `CORREO_ALERTAS`, el correo de las alertas de presupuesto.

### Hallazgos de seguridad aceptados

Checkov pasa todos sus controles salvo los que `infra/.checkov.yaml` omite, cada uno con su razón. Casi todos cuestan dinero cada mes: WAF (desde USD 5), llaves KMS propias (USD 1 por llave), Lambda dentro de una VPC (necesita un NAT de unos USD 32), réplica entre regiones, logs de acceso y logs por un año. Los demás son decisiones de diseño: la API es pública a propósito (cada ruta exige el token de Supabase) y sin dominio propio no hay certificado propio ni TLS 1.2 mínimo en CloudFront. Si el proyecto creciera, son lo primero que se activaría.

SonarCloud marca lo mismo con los logs de acceso de los dos buckets y de CloudFront. Esas tres líneas llevan un comentario `NOSONAR` que remite a esta sección.

## Publicar la app web a mano

El pipeline lo hace en cada push a `main`. A mano, desde `app/`, con un `config/prod.json` como `config/ejemplo.json` pero con `API_URL` igual a `terraform output -raw app_api_url`:

```powershell
flutter build web --release --dart-define-from-file=config/prod.json
```
```powershell
aws s3 sync build/web "s3://$(terraform -chdir=../infra output -raw web_bucket)" --delete
```
```powershell
aws cloudfront create-invalidation --distribution-id "$(terraform -chdir=../infra output -raw web_distribucion)" --paths "/*"
```

Si la app usa enlaces de Supabase Auth (confirmar correo, recuperar contraseña), agrega la dirección de `web_url` en Supabase, en Authentication > URL Configuration.

## Seguridad

- **Secretos** solo en SSM Parameter Store como `SecureString`, cifrados con la llave `aws/ssm`. No están en el repositorio, ni en el estado de Terraform, ni en la configuración visible de las funciones.
- **Permisos mínimos**: las funciones solo escriben sus logs y leen los parámetros de `/reservas/prod`. Los horarios solo pueden invocar la función de tareas, y su rol solo lo pueden usar los horarios de esta cuenta.
- **Buckets privados**, cifrados y solo por HTTPS. El de la app web solo lo lee CloudFront (Origin Access Control).
- **Estado de Terraform** cifrado, versionado (90 días de historial) y con bloqueo, para que dos despliegues no se pisen.
