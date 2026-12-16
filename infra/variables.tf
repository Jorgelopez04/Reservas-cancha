variable "region" {
  description = "Región de AWS. La misma de Supabase, para que la API quede cerca de la base."
  type        = string
  default     = "us-east-1"
}

variable "correo_alertas" {
  description = "Correo que recibe las alertas de presupuesto. Va en terraform.tfvars, fuera del repositorio."
  type        = string
}

variable "presupuesto_usd" {
  description = "Gasto mensual en dólares que dispara las alertas."
  type        = number
  default     = 1
}

variable "ruta_secretos" {
  description = "Ruta de SSM Parameter Store donde viven los secretos de la API (uno por variable de entorno)."
  type        = string
  default     = "/reservas/prod"

  validation {
    condition     = can(regex("^/[a-z0-9/-]+[a-z0-9]$", var.ruta_secretos))
    error_message = "Debe empezar con / y no terminar en /, por ejemplo /reservas/prod."
  }
}

variable "ruta_secretos_notificaciones" {
  description = "Ruta de SSM Parameter Store de los secretos del servicio de notificaciones. Aparte de la de la API: ninguno lee los del otro."
  type        = string
  default     = "/reservas/notificaciones"

  validation {
    condition     = can(regex("^/[a-z0-9/-]+[a-z0-9]$", var.ruta_secretos_notificaciones))
    error_message = "Debe empezar con / y no terminar en /, por ejemplo /reservas/notificaciones."
  }
}

variable "origenes_extra" {
  description = "Orígenes de navegador que pueden llamar a la API además de la app web en CloudFront."
  type        = list(string)
  default     = []
}

variable "dias_de_logs" {
  description = "Días que CloudWatch guarda los logs de las funciones."
  type        = number
  default     = 14
}
