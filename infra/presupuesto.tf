# Alerta por correo antes de que llegue un cobro: al 80 % del presupuesto
# gastado y cuando AWS pronostica que el mes lo va a superar. Los dos primeros
# presupuestos de una cuenta son gratis.

resource "aws_budgets_budget" "mensual" {
  name         = "reservas-mensual"
  budget_type  = "COST"
  limit_amount = format("%.2f", var.presupuesto_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.correo_alertas]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.correo_alertas]
  }
}
