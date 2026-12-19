# Un bloque por servicio. Agregar un servicio nuevo es un PR de cinco líneas.

provider "aws" {
  region = "us-east-1"
}

variable "eks_oidc_provider_arn" {
  type = string
}

module "mi_servicio" {
  source = "../modules/service"

  name                  = "mi-servicio"
  environments          = ["staging", "production"]
  eks_oidc_provider_arn = var.eks_oidc_provider_arn
}

output "mi_servicio" {
  value = module.mi_servicio
}
