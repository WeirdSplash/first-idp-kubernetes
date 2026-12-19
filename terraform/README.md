# Terraform

| Carpeta | Qué hace | Cuándo se aplica |
|---|---|---|
| `bootstrap/` | Proveedor OIDC de GitHub y rol `github-actions-ecr-push` | Una vez por cuenta |
| `modules/service/` | ECR + Secrets Manager + rol IRSA por ambiente, con permisos mínimos | Lo usa `services/` |
| `services/` | Un bloque `module` por servicio | Cada vez que se crea un servicio |

```bash
cd terraform/bootstrap
terraform init
terraform apply -var github_org=mi-org
# Guarda el output como variable AWS_ECR_PUSH_ROLE_ARN en tu organización de GitHub

cd ../services
terraform init
terraform apply -var eks_oidc_provider_arn=arn:aws:iam::<cuenta>:oidc-provider/oidc.eks.<region>.amazonaws.com/id/<id>
```

El nombre del rol (`<servicio>-<ambiente>-secrets-read`) y el namespace
(`<servicio>-<ambiente>`) coinciden con lo que genera el template de Backstage.

**Siguiente paso natural:** que el template de Backstage abra también el PR en
`services/`, para que el desarrollador no tenga que tocar HCL. Este repo no lo
hace todavía, a propósito, para mantener el ejemplo corto.

Falta un backend remoto para el estado (S3); agrégalo antes de usar esto en serio.
