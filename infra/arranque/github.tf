# GitHub Actions entra a AWS con OIDC: cada ejecución recibe un token firmado
# por GitHub y lo cambia por credenciales temporales de uno de estos roles.
# No hay llaves de AWS guardadas en GitHub.
#
# Los roles se llaman github-reservas-* y no reservas-*: el de despliegue
# puede administrar los roles reservas-* (los de la API), pero no a sí mismo.

variable "repositorio" {
  description = "Repositorio de GitHub (dueño/nombre) que puede usar los roles."
  type        = string
  default     = "Jorgelopez04/Reservas-cancha"
}

locals {
  emisor_github = "token.actions.githubusercontent.com"
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://${local.emisor_github}"
  client_id_list = ["sts.amazonaws.com"]
}

# Quién puede asumir cada rol, según el "sub" del token de GitHub.
data "aws_iam_policy_document" "confianza" {
  for_each = {
    plan       = "repo:${var.repositorio}:pull_request"
    despliegue = "repo:${var.repositorio}:environment:produccion"
  }

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.emisor_github}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.emisor_github}:sub"
      values   = [each.value]
    }
  }
}

# Plan: para los PR. Solo lectura; el plan corre sin bloquear el estado.
resource "aws_iam_role" "plan" {
  name                 = "github-reservas-plan"
  description          = "terraform plan desde los PR de GitHub Actions"
  assume_role_policy   = data.aws_iam_policy_document.confianza["plan"].json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "plan" {
  role       = aws_iam_role.plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Despliegue: solo desde jobs del entorno "produccion" de GitHub, que solo
# corre en main. Administra los servicios que usa infra/ (PowerUserAccess no
# incluye IAM) y, en IAM, únicamente los roles reservas-*.
resource "aws_iam_role" "despliegue" {
  name                 = "github-reservas-despliegue"
  description          = "terraform apply y publicación de la app desde main"
  assume_role_policy   = data.aws_iam_policy_document.confianza["despliegue"].json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "despliegue" {
  role       = aws_iam_role.despliegue.name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}

data "aws_iam_policy_document" "roles_de_la_api" {
  statement {
    sid = "RolesDeLaApi"
    actions = [
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:GetRole",
      "iam:UpdateRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:ListRoleTags",
      "iam:PutRolePolicy",
      "iam:GetRolePolicy",
      "iam:DeleteRolePolicy",
      "iam:ListRolePolicies",
      "iam:ListAttachedRolePolicies",
      "iam:ListInstanceProfilesForRole",
      "iam:PassRole",
    ]
    resources = ["arn:aws:iam::${data.aws_caller_identity.actual.account_id}:role/reservas-*"]
  }
}

resource "aws_iam_role_policy" "despliegue" {
  name   = "roles-de-la-api"
  role   = aws_iam_role.despliegue.id
  policy = data.aws_iam_policy_document.roles_de_la_api.json
}

output "rol_plan" {
  description = "Variable AWS_ROL_PLAN del repositorio en GitHub."
  value       = aws_iam_role.plan.arn
}

output "rol_despliegue" {
  description = "Variable AWS_ROL_DESPLIEGUE del repositorio en GitHub."
  value       = aws_iam_role.despliegue.arn
}
