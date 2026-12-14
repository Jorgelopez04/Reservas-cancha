# Se aplica una sola vez, a mano, antes que la infraestructura principal:
# crea el bucket donde Terraform guarda su estado (infra/) y los roles con
# que GitHub Actions entra a AWS (github.tf). Su propio estado es local
# (terraform.tfstate en esta carpeta, fuera del repositorio): el pipeline no
# puede crear los roles con los que él mismo se autentica.

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "region" {
  description = "Región de AWS. La misma de Supabase, para que la API quede cerca de la base."
  type        = string
  default     = "us-east-1"
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Proyecto   = "reservas"
      Gestionado = "terraform"
    }
  }
}

data "aws_caller_identity" "actual" {}

# El número de cuenta hace único el nombre del bucket en todo S3.
resource "aws_s3_bucket" "estado" { # NOSONAR: sin logs de acceso a propósito (ver infra/README.md)
  bucket = "reservas-tfstate-${data.aws_caller_identity.actual.account_id}"

  # Borrarlo dejaría a Terraform sin memoria de lo que creó.
  lifecycle {
    prevent_destroy = true
  }
}

# Cada cambio del estado queda como una versión: se puede volver atrás.
resource "aws_s3_bucket_versioning" "estado" {
  bucket = aws_s3_bucket.estado.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "estado" {
  bucket = aws_s3_bucket.estado.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "estado" {
  bucket                  = aws_s3_bucket.estado.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Las versiones viejas del estado se borran a los 90 días.
resource "aws_s3_bucket_lifecycle_configuration" "estado" {
  bucket = aws_s3_bucket.estado.id

  rule {
    id     = "versiones-viejas"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 90
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }
}

# Solo por HTTPS.
resource "aws_s3_bucket_policy" "estado" {
  bucket = aws_s3_bucket.estado.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "SoloHttps"
      Effect    = "Deny"
      Principal = "*"
      Action    = "s3:*"
      Resource  = [aws_s3_bucket.estado.arn, "${aws_s3_bucket.estado.arn}/*"]
      Condition = { Bool = { "aws:SecureTransport" = "false" } }
    }]
  })
}

output "bucket_estado" {
  description = "Va en terraform init de infra/: -backend-config=\"bucket=<este valor>\"."
  value       = aws_s3_bucket.estado.bucket
}
