output "github_ecr_push_role_arn" {
  description = "Valor para la variable AWS_ECR_PUSH_ROLE_ARN en GitHub"
  value       = aws_iam_role.github_ecr_push.arn
}
