terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.7"
    }
  }

  # El estado vive en el bucket que crea infra/arranque. El nombre del bucket
  # lleva el número de cuenta, así que se pasa al iniciar:
  #   terraform init -backend-config="bucket=reservas-tfstate-<cuenta>"
  backend "s3" {
    key          = "reservas/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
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
data "aws_region" "actual" {}

locals {
  cuenta = data.aws_caller_identity.actual.account_id
  region = data.aws_region.actual.region
}
