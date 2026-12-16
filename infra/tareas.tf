# Un horario de EventBridge Scheduler por tarea programada. La lista y la
# frecuencia de cada una salen de la API (api/src/lambda/programacion.json),
# la misma que usa su función de tareas.

locals {
  programacion = jsondecode(file("${path.module}/../api/src/lambda/programacion.json"))
}

resource "aws_iam_role" "horarios" {
  name = "reservas-horarios"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "scheduler.amazonaws.com" }
      Action    = "sts:AssumeRole"
      # Solo los horarios de esta cuenta pueden usar el rol.
      Condition = { StringEquals = { "aws:SourceAccount" = local.cuenta } }
    }]
  })
}

resource "aws_iam_role_policy" "horarios" {
  name = "invocar-tareas"
  role = aws_iam_role.horarios.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "lambda:InvokeFunction"
      Resource = [
        aws_lambda_function.tareas.arn,
        aws_lambda_function.notificaciones_tareas.arn,
      ]
    }]
  })
}

resource "aws_scheduler_schedule" "tarea" {
  for_each = local.programacion

  name                         = "reservas-${each.key}"
  schedule_expression          = each.value
  schedule_expression_timezone = "America/Bogota"

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_lambda_function.tareas.arn
    role_arn = aws_iam_role.horarios.arn
    input    = jsonencode({ tarea = each.key })

    # Sin reintentos: la siguiente pasada retoma lo pendiente.
    retry_policy {
      maximum_retry_attempts       = 0
      maximum_event_age_in_seconds = 60
    }
  }
}
