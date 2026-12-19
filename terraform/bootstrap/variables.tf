variable "github_org" {
  description = "Organización o usuario de GitHub cuyos repos pueden subir a ECR"
  type        = string
}

variable "aws_region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}
