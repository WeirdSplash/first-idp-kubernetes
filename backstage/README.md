# Backstage

| Archivo | Qué es |
|---|---|
| `Dockerfile` | Genera y compila una app de Backstage dentro de Docker (multi-stage) |
| `docker-compose.yml` | Backstage + PostgreSQL en local |
| `app-config.yaml` | Configuración propia del portal (se monta como `app-config.production.yaml`) |
| `templates/nuevo-microservicio/` | El golden path: template del Scaffolder, skeleton de la app y manifiestos GitOps |
| `k8s/` | Backstage en EKS: Deployment, Service y ServiceAccount con IRSA |

## Por qué compilar dentro de Docker

Backstage es un monorepo de Node con dependencias nativas. Compilarlo en local
depende de tu versión de Node (hoy exige Node 24) y de tu arquitectura. En una Mac
con chip ARM puedes chocar con módulos nativos que no compilan. Construir la imagen
en un contenedor Linux evita todo eso y te deja la misma imagen que vas a subir a ECR.

## Local

```bash
cp .env.example .env    # pon tu GITHUB_TOKEN
docker compose up --build
```

Abre http://localhost:7007 y entra como invitado. Verás el catálogo de ejemplo
y el template **Nuevo microservicio FastAPI** en *Create*.

Antes de usar el template, cambia `mi-org`, `awsAccountId` y `awsRegion` en
`templates/nuevo-microservicio/template.yaml`.

## En EKS

1. Construye y sube la imagen a ECR (`docker build` + `docker push`).
2. Reemplaza `<cuenta>` y `<region>` en `k8s/backstage.yaml`.
3. Crea el ConfigMap con la configuración y el Secret con los tokens:

```bash
kubectl create namespace backstage
kubectl -n backstage create configmap backstage-config --from-file=app-config.yaml
kubectl -n backstage create secret generic backstage-secrets \
  --from-literal=github-token=... \
  --from-literal=postgres-user=... \
  --from-literal=postgres-password=...
```

4. Deja que Argo CD sincronice `backstage/k8s` con `argocd/backstage-app.yaml`.

En producción, la base de datos debería ser Amazon RDS for PostgreSQL y los
secretos deberían venir de AWS Secrets Manager (por ejemplo con External Secrets
Operator), no de un `kubectl create secret`.
