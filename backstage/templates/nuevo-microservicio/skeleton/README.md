# ${{ values.name }}

${{ values.description }}

Creado desde el golden path `fastapi-service` de Backstage. La documentación
completa está en [docs/index.md](docs/index.md) y en el portal (TechDocs).

## Configuración que el pipeline espera

| Tipo | Nombre | Para qué |
|---|---|---|
| Variable | `AWS_ECR_PUSH_ROLE_ARN` | Rol de IAM que GitHub Actions asume por OIDC para subir a ECR |
| Variable | `GITOPS_APP_ID` | ID de la GitHub App que puede escribir en `gitops-manifests` |
| Secret | `GITOPS_APP_PRIVATE_KEY` | Llave privada de esa GitHub App |

Lo ideal es definirlas a nivel de organización para que cada repo nuevo las herede.
