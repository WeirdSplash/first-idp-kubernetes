output "ecr_repository_url" {
  value = aws_ecr_repository.this.repository_url
}

output "secret_arns" {
  value = { for env, s in aws_secretsmanager_secret.this : env => s.arn }
}

output "role_arns" {
  description = "Roles para la anotación eks.amazonaws.com/role-arn de cada ambiente"
  value       = { for env, r in aws_iam_role.secrets_read : env => r.arn }
}
