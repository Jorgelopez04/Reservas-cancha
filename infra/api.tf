# La API en AWS Lambda: dos funciones con el mismo paquete (api/.lambda, que
# arma `npm run empaquetar:lambda`).
#
# - http: atiende la API por la URL de la función (Function URL). Es gratis,
#   a diferencia de API Gateway, y entrega los mismos eventos (formato 2.0).
# - tareas: corre las tareas programadas que dispara EventBridge (tareas.tf).

locals {
  paquete = "${path.module}/../api/.lambda"

  # Configuración que no es secreta. Los secretos (base de datos, llaves) los
  # lee la API de SSM al arrancar; ver secretos.tf.
  entorno = {
    NODE_ENV                         = "production"
    SSM_RUTA_SECRETOS                = var.ruta_secretos
    TAREAS_PROGRAMADAS               = "off"
    OUTBOX_RELAY                     = "off"
    FESTIVOS_SINCRONIZAR_AL_ARRANCAR = "false"
    DATABASE_POOL_MAX                = "2"
    CORS_ORIGENES                    = join(",", concat(["https://${aws_cloudfront_distribution.web.domain_name}"], var.origenes_extra))
    # A dónde envía el monolito sus eventos firmados (notificaciones.tf).
    NOTIFICACIONES_URL = "${aws_lambda_function_url.notificaciones.function_url}eventos"
  }
}

data "archive_file" "api" {
  type        = "zip"
  source_dir  = local.paquete
  output_path = "${path.module}/.build/api.zip"
}

resource "aws_iam_role" "api" {
  name = "reservas-api"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# Permisos mínimos: escribir sus logs y leer los parámetros de su ruta. Los
# SecureString usan la llave aws/ssm, que ya permite descifrar a quien puede
# leer el parámetro.
resource "aws_iam_role_policy" "api" {
  name = "logs-y-secretos"
  role = aws_iam_role.api.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "Logs"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = [for grupo in aws_cloudwatch_log_group.api : "${grupo.arn}:*"]
      },
      {
        Sid    = "Secretos"
        Effect = "Allow"
        Action = ["ssm:GetParametersByPath"]
        Resource = [
          "arn:aws:ssm:${local.region}:${local.cuenta}:parameter${var.ruta_secretos}",
          "arn:aws:ssm:${local.region}:${local.cuenta}:parameter${var.ruta_secretos}/*",
        ]
      },
    ]
  })
}

# Los grupos se crean antes que las funciones para fijar cuánto se guardan
# los logs (CloudWatch los guardaría para siempre).
resource "aws_cloudwatch_log_group" "api" {
  for_each          = toset(["http", "tareas"])
  name              = "/aws/lambda/reservas-${each.key}"
  retention_in_days = var.dias_de_logs
}

resource "aws_lambda_function" "http" {
  function_name    = "reservas-http"
  description      = "API de reservas (NestJS) por la URL de la función"
  role             = aws_iam_role.api.arn
  filename         = data.archive_file.api.output_path
  source_code_hash = data.archive_file.api.output_base64sha256
  handler          = "dist/lambda.http"
  runtime          = "nodejs24.x"
  architectures    = ["arm64"]
  # Más memoria también da más CPU: el arranque en frío de Nest baja.
  memory_size = 1024
  timeout     = 30

  environment {
    variables = local.entorno
  }

  depends_on = [aws_cloudwatch_log_group.api, aws_iam_role_policy.api]
}

resource "aws_lambda_function_url" "http" {
  function_name      = aws_lambda_function.http.function_name
  authorization_type = "NONE"
  # Sin bloque cors: lo responde la API, con la lista de CORS_ORIGENES.
}

# Una URL pública necesita los dos permisos; el segundo solo vale cuando la
# invocación llega por la URL.
resource "aws_lambda_permission" "url_publica" {
  statement_id           = "UrlPublica"
  function_name          = aws_lambda_function.http.function_name
  action                 = "lambda:InvokeFunctionUrl"
  principal              = "*"
  function_url_auth_type = "NONE"
}

resource "aws_lambda_permission" "invocar_por_url" {
  statement_id             = "InvocarPorUrl"
  function_name            = aws_lambda_function.http.function_name
  action                   = "lambda:InvokeFunction"
  principal                = "*"
  invoked_via_function_url = true
}

resource "aws_lambda_function" "tareas" {
  function_name    = "reservas-tareas"
  description      = "Tareas programadas de la API, disparadas por EventBridge Scheduler"
  role             = aws_iam_role.api.arn
  filename         = data.archive_file.api.output_path
  source_code_hash = data.archive_file.api.output_base64sha256
  handler          = "dist/lambda.tareas"
  runtime          = "nodejs24.x"
  architectures    = ["arm64"]
  memory_size      = 512
  timeout          = 120

  environment {
    variables = local.entorno
  }

  depends_on = [aws_cloudwatch_log_group.api, aws_iam_role_policy.api]
}
