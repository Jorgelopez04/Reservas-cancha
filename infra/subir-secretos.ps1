<#
.SYNOPSIS
  Sube los secretos de la API a SSM Parameter Store como SecureString.

.DESCRIPTION
  Lee infra/secretos.env (una línea NOMBRE=valor por variable, como un .env;
  el archivo no se sube al repositorio) y crea o actualiza cada parámetro en
  <Ruta>/<NOMBRE>. Un valor que empieza con @ es la ruta a un archivo cuyo
  contenido se sube (por ejemplo DATABASE_CA_CERT=@certs/supabase-ca.crt).

  Los valores nunca se imprimen ni van en la línea de comandos: cada uno pasa
  a la CLI de AWS en un archivo temporal que se borra enseguida.

.EXAMPLE
  ./infra/subir-secretos.ps1
#>
param(
  [string]$Archivo = (Join-Path $PSScriptRoot 'secretos.env'),
  [string]$Ruta = '/reservas/prod'
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
  throw 'No encuentro la CLI de AWS (aws). Instálala con: winget install Amazon.AWSCLI'
}
if (-not (Test-Path $Archivo)) {
  throw "No existe $Archivo. Cópialo de secretos.env.example y llena los valores."
}

$sinBom = New-Object System.Text.UTF8Encoding $false
$temporal = [System.IO.Path]::GetTempFileName()
$subidos = 0

try {
  foreach ($linea in Get-Content -LiteralPath $Archivo -Encoding UTF8) {
    $linea = $linea.Trim()
    if ($linea -eq '' -or $linea.StartsWith('#')) { continue }

    $igual = $linea.IndexOf('=')
    if ($igual -lt 1) { throw "Línea sin NOMBRE=valor: $($linea.Split('=')[0])" }
    $nombre = $linea.Substring(0, $igual).Trim()
    $valor = $linea.Substring($igual + 1).Trim()

    if ($nombre -cnotmatch '^[A-Z][A-Z0-9_]*$') { throw "Nombre inválido: $nombre" }
    if ($valor -eq '') { continue }
    if ($valor.Length -ge 2 -and $valor[0] -eq $valor[-1] -and '"', "'" -contains $valor[0]) {
      $valor = $valor.Substring(1, $valor.Length - 2)
    }
    if ($valor.StartsWith('@')) {
      $rutaArchivo = Join-Path (Split-Path $Archivo) $valor.Substring(1)
      $valor = [System.IO.File]::ReadAllText((Resolve-Path $rutaArchivo))
    }

    $entrada = @{
      Name      = "$Ruta/$nombre"
      Value     = $valor
      Type      = 'SecureString'
      Overwrite = $true
    } | ConvertTo-Json -Compress
    [System.IO.File]::WriteAllText($temporal, $entrada, $sinBom)

    aws ssm put-parameter --cli-input-json "file://$temporal" --output text --query Version | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "La CLI de AWS no pudo guardar $nombre." }
    Write-Host "Guardado $Ruta/$nombre"
    $subidos++
  }
}
finally {
  Remove-Item -LiteralPath $temporal -Force -ErrorAction SilentlyContinue
}

Write-Host "$subidos secretos en $Ruta. La API los toma en su siguiente arranque en frío."
