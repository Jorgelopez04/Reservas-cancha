# Los secretos de la API (DATABASE_URL, SUPABASE_SECRET_KEY, RESEND_API_KEY,
# las llaves de Wompi y de Anthropic…) son parámetros SecureString bajo
# var.ruta_secretos, uno por variable de entorno. Terraform no los crea ni
# conoce sus valores, así que nunca llegan a su estado: se suben con
# infra/subir-secretos.ps1 desde un archivo local. La API los lee al arrancar.
#
# Lo único que Terraform escribe ahí es la dirección pública de la API: la
# URL de la función no existe hasta crearla, y como variable de entorno de la
# misma función sería una dependencia circular.

resource "aws_ssm_parameter" "api_url_publica" {
  name        = "${var.ruta_secretos}/API_URL_PUBLICA"
  description = "Dirección pública de la API (la anuncia el servidor MCP)"
  type        = "String"
  value       = trimsuffix(aws_lambda_function_url.http.function_url, "/")
}
