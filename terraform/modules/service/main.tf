# Todo lo que un microservicio necesita en AWS, con permisos mínimos:
# - un repositorio de ECR
# - un secreto en Secrets Manager por ambiente
# - un rol de IAM por ambiente (IRSA) que solo puede leer ese secreto

resource "aws_ecr_repository" "this" {
  name                 = var.name
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_secretsmanager_secret" "this" {
  for_each = toset(var.environments)

  name        = "${var.name}/${each.key}"
  description = "Secretos de ${var.name} en ${each.key}"
}

data "aws_iam_policy_document" "trust" {
  for_each = toset(var.environments)

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.eks_oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_issuer}:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Solo la ServiceAccount del servicio, en el namespace de ese ambiente
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_issuer}:sub"
      values   = ["system:serviceaccount:${var.name}-${each.key}:${var.name}"]
    }
  }
}

resource "aws_iam_role" "secrets_read" {
  for_each = toset(var.environments)

  name               = "${var.name}-${each.key}-secrets-read"
  assume_role_policy = data.aws_iam_policy_document.trust[each.key].json
}

data "aws_iam_policy_document" "secrets_read" {
  for_each = toset(var.environments)

  statement {
    actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
    resources = [aws_secretsmanager_secret.this[each.key].arn]
  }
}

resource "aws_iam_role_policy" "secrets_read" {
  for_each = toset(var.environments)

  name   = "secrets-read"
  role   = aws_iam_role.secrets_read[each.key].id
  policy = data.aws_iam_policy_document.secrets_read[each.key].json
}

locals {
  # arn:aws:iam::123456789012:oidc-provider/oidc.eks.us-east-1.amazonaws.com/id/XXXX
  # -> oidc.eks.us-east-1.amazonaws.com/id/XXXX
  oidc_issuer = element(split("oidc-provider/", var.eks_oidc_provider_arn), 1)
}
