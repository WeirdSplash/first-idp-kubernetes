variable "name" {
  description = "Nombre del servicio (el mismo que se usó en el template de Backstage)"
  type        = string
}

variable "environments" {
  description = "Ambientes en los que corre el servicio"
  type        = list(string)
  default     = ["staging"]
}

variable "eks_oidc_provider_arn" {
  description = "ARN del proveedor OIDC del cluster EKS (para IRSA)"
  type        = string
}
