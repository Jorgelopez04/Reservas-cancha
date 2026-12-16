# El servicio de notificaciones (paso 23): un proceso aparte del monolito,
# con el mismo paquete de Lambda (api/.lambda) y otro punto de entrada.
#
# - notificaciones-http: recibe por su URL los eventos que el monolito firma
#   (Standard Webhooks). Es pública como la de la API, pero responde 401 a
#   todo lo que no lleve una firma válida.
# - notificaciones-tareas: los recordatorios y el relay de su outbox, con sus
#   propios horarios.
#
# Tiene su propio rol y su propia ruta de secretos en SSM: no puede leer las
# llaves de pagos ni de Anthropic del monolito, ni el monolito las suyas.

locals {
  entorno_notificaciones = {
    NODE_ENV           = "production"
    SSM_RUTA_SECRETOS  = var.ruta_secretos_notificaciones
    TAREAS_PROGRAMADAS = "off"
    OUTBOX_RELAY       = "off"
    DATABASE_POOL_MAX  = "2"
  }

  programacion_notificaciones = jsondecode(file("${path.module}/../api/src/servicio-notificaciones/programacion.json"))
}

resource "aws_iam_role" "notificaciones" {
  name = "reservas-notificaciones"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "notificaciones" {
  name = "logs-y-secretos"
  role = aws_iam_role.notificaciones.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "Logs"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = [for grupo in aws_cloudwatch_log_group.notificaciones : "${grupo.arn}:*"]
      },
      {
        Sid    = "Secretos"
        Effect = "Allow"
        Action = ["ssm:GetParametersByPath"]
        Resource = [
          "arn:aws:ssm:${local.region}:${local.cuenta}:parameter${var.ruta_secretos_notificaciones}",
          "arn:aws:ssm:${local.region}:${local.cuenta}:parameter${var.ruta_secretos_notificaciones}/*",
        ]
      },
    ]
  })
}

resource "aws_cloudwatch_log_group" "notificaciones" {
  for_each          = toset(["http", "tareas"])
  name              = "/aws/lambda/reservas-notificaciones-${each.key}"
  retention_in_days = var.dias_de_logs
}

resource "aws_lambda_function" "notificaciones_http" {
  function_name    = "reservas-notificaciones-http"
  description      = "Servicio de notificaciones: recibe los eventos firmados del monolito"
  role             = aws_iam_role.notificaciones.arn
  filename         = data.archive_file.api.output_path
  source_code_hash = data.archive_file.api.output_base64sha256
  handler          = "dist/servicio-notificaciones/lambda.http"
  runtime          = "nodejs24.x"
  architectures    = ["arm64"]
  # Arranca menos módulos que la API: con 512 MB le basta.
  memory_size = 512
  timeout     = 30

  environment {
    variables = local.entorno_notificaciones
  }

  depends_on = [aws_cloudwatch_log_group.notificaciones, aws_iam_role_policy.notificaciones]
}

resource "aws_lambda_function_url" "notificaciones" {
  function_name      = aws_lambda_function.notificaciones_http.function_name
  authorization_type = "NONE"
}

resource "aws_lambda_permission" "notificaciones_url_publica" {
  statement_id           = "UrlPublica"
  function_name          = aws_lambda_function.notificaciones_http.function_name
  action                 = "lambda:InvokeFunctionUrl"
  principal              = "*"
  function_url_auth_type = "NONE"
}

resource "aws_lambda_permission" "notificaciones_invocar_por_url" {
  statement_id             = "InvocarPorUrl"
  function_name            = aws_lambda_function.notificaciones_http.function_name
  action                   = "lambda:InvokeFunction"
  principal                = "*"
  invoked_via_function_url = true
}

resource "aws_lambda_function" "notificaciones_tareas" {
  function_name    = "reservas-notificaciones-tareas"
  description      = "Recordatorios y correos del servicio de notificaciones, disparados por EventBridge Scheduler"
  role             = aws_iam_role.notificaciones.arn
  filename         = data.archive_file.api.output_path
  source_code_hash = data.archive_file.api.output_base64sha256
  handler          = "dist/servicio-notificaciones/lambda.tareas"
  runtime          = "nodejs24.x"
  architectures    = ["arm64"]
  memory_size      = 512
  timeout          = 120

  environment {
    variables = local.entorno_notificaciones
  }

  depends_on = [aws_cloudwatch_log_group.notificaciones, aws_iam_role_policy.notificaciones]
}

# Los horarios usan el mismo rol que los del monolito (tareas.tf).
resource "aws_scheduler_schedule" "notificaciones" {
  for_each = local.programacion_notificaciones

  name                         = "reservas-notificaciones-${each.key}"
  schedule_expression          = each.value
  schedule_expression_timezone = "America/Bogota"

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_lambda_function.notificaciones_tareas.arn
    role_arn = aws_iam_role.horarios.arn
    input    = jsonencode({ tarea = each.key })

    retry_policy {
      maximum_retry_attempts       = 0
      maximum_event_age_in_seconds = 60
    }
  }
}
