output "api_url" {
  description = "Dirección pública de la API (la de su servidor MCP es <esta>/api/mcp)."
  value       = aws_ssm_parameter.api_url_publica.value
}

output "app_api_url" {
  description = "Valor de API_URL al compilar la app Flutter."
  value       = "${aws_ssm_parameter.api_url_publica.value}/api"
}

output "web_url" {
  description = "Dirección de la app web."
  value       = "https://${aws_cloudfront_distribution.web.domain_name}"
}

output "web_bucket" {
  description = "Bucket donde el pipeline sube la compilación web de la app."
  value       = aws_s3_bucket.web.bucket
}

output "web_distribucion" {
  description = "Id de la distribución de CloudFront, para invalidar la caché al publicar."
  value       = aws_cloudfront_distribution.web.id
}

output "ruta_secretos" {
  description = "Ruta de SSM donde van los secretos de la API."
  value       = var.ruta_secretos
}

output "notificaciones_url" {
  description = "Dirección del servicio de notificaciones (sus sondeos: <esta>/ready)."
  value       = trimsuffix(aws_lambda_function_url.notificaciones.function_url, "/")
}

output "ruta_secretos_notificaciones" {
  description = "Ruta de SSM donde van los secretos del servicio de notificaciones."
  value       = var.ruta_secretos_notificaciones
}
