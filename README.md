# De Kubernetes a Platform Engineering: tu primer Internal Developer Portal en AWS

Material de referencia de la charla preparada para **AWS Community Day Perú 2026**
y del post en dev.to *(enlace cuando se publique)*.

**Autora:** [Joice Chávez](https://www.linkedin.com/in/jkcv/) · DevOps Engineer · AWS Community Builder

> **Estado:** demo de referencia. Todo lo que dice `mi-org`, `123456789012` o
> `us-east-1` es un valor de ejemplo que tienes que cambiar por los tuyos.

---

## Qué es esto

Un **Internal Developer Portal (IDP)** con [Backstage](https://backstage.io) sobre AWS,
con un golden path completo: el desarrollador llena un formulario de tres campos y
obtiene un repo con código, pipeline, documentación y su primer deploy en EKS,
sin abrir un ticket.

> En este repo, IDP significa **Internal Developer Portal**: la interfaz desde la que
> los desarrolladores consumen la plataforma. La plataforma es el aeropuerto entero;
> el portal es la terminal de pasajeros.

## Stack

| Herramienta | Rol |
|---|---|
| **Backstage** | Portal del desarrollador: catálogo, templates (Scaffolder) y TechDocs |
| **Amazon EKS** | Donde corren Backstage y los servicios |
| **GitHub Actions** | CI: tests, build y push a ECR por OIDC, actualización del tag en GitOps |
| **Amazon ECR** | Registro de imágenes |
| **Argo CD** | CD con GitOps (app-of-apps) |
| **Terraform** | ECR, Secrets Manager y roles IRSA con permisos mínimos |
| **AWS Secrets Manager + IRSA** | Cada pod lee solo sus propios secretos, sin access keys |

## El flujo

```
 Desarrollador
      │  elige el template y llena 3 campos (nombre, equipo, ambiente)
      ▼
 ┌────────────┐  1. crea el repo de la app           ┌───────────────────┐
 │ Backstage  │ ───────────────────────────────────▶ │ GitHub: repo app  │
 │ Scaffolder │  2. abre PR con manifiestos + App    ├───────────────────┤
 │            │ ───────────────────────────────────▶ │ GitHub: gitops-   │
 │            │  3. registra en el catálogo          │ manifests         │
 └────────────┘                                      └─────────┬─────────┘
                                                               │
 push a main en el repo de la app                              │
      ▼                                                        │
 ┌──────────────────┐  actualiza newTag (kustomize)            │
 │  GitHub Actions  │ ─────────────────────────────────────────┤
 │ test, build, ECR │                                          │
 └──────────────────┘                                          ▼
                                    ┌─────────────┐  sync  ┌──────────┐
                                    │ Amazon EKS  │ ◀───── │ Argo CD  │
                                    └─────────────┘        └──────────┘
```

## Estructura

```
first-idp-kubernetes/
├── backstage/
│   ├── Dockerfile                  # genera y compila Backstage dentro de Docker
│   ├── docker-compose.yml          # Backstage + PostgreSQL en local
│   ├── app-config.yaml             # configuración del portal
│   ├── k8s/backstage.yaml          # Backstage en EKS (ServiceAccount con IRSA)
│   └── templates/nuevo-microservicio/
│       ├── template.yaml           # el golden path
│       ├── skeleton/               # repo de la app: FastAPI, Dockerfile, CI, tests, docs
│       └── gitops/                 # lo que llega por PR al repo GitOps
├── catalog/                        # equipos, sistema y servicios de ejemplo
├── gitops-manifests/               # cómo queda el repo GitOps después de crear un servicio
├── argocd/backstage-app.yaml       # Argo CD despliega el propio Backstage
├── terraform/                      # bootstrap OIDC + módulo por servicio
├── kind/                           # cluster local opcional
└── docs/troubleshooting.md
```

## Quickstart local

Requisitos: Docker y un token de GitHub (fine-grained, con permisos de
Administration, Contents y Pull requests sobre tu organización).

```bash
git clone https://github.com/WeirdSplash/first-idp-kubernetes
cd first-idp-kubernetes/backstage
cp .env.example .env            # pon tu GITHUB_TOKEN
docker compose up --build       # el primer build tarda 10-15 minutos
```

Abre http://localhost:7007 y entra como invitado. Verás el catálogo de ejemplo y,
en **Create**, el template *Nuevo microservicio FastAPI*.

Para que el template cree repos de verdad, cambia `mi-org`, `awsAccountId` y
`awsRegion` en `backstage/templates/nuevo-microservicio/template.yaml`.

## Para el flujo completo en AWS

1. `terraform/bootstrap`: proveedor OIDC de GitHub y rol para subir a ECR.
2. `terraform/services`: ECR, secreto y rol IRSA de cada servicio.
3. Un repo `gitops-manifests` en tu organización con `argocd/root.yaml` aplicado una vez.
4. Una GitHub App con escritura en `gitops-manifests`.
5. En tu organización de GitHub: variables `AWS_ECR_PUSH_ROLE_ARN` y `GITOPS_APP_ID`,
   y el secret `GITOPS_APP_PRIVATE_KEY`.

Detalle en [terraform/README.md](terraform/README.md),
[gitops-manifests/README.md](gitops-manifests/README.md) y
[backstage/README.md](backstage/README.md).

## Decisiones que vale la pena mirar

- **`{% raw %}` en el workflow del skeleton.** Backstage y GitHub Actions usan la misma
  sintaxis `${{ }}`. Sin el bloque raw, el Scaffolder rompe el workflow.
- **PR al repo GitOps, no push directo.** Backstage no escribe en la rama que Argo CD vigila.
- **GitHub App en vez de `GITHUB_TOKEN`.** El token por defecto no puede escribir en otro repo.
- **Staging se sincroniza solo, production no.** En production, Argo CD muestra el cambio
  y alguien aprueba el sync.
- **Un rol IRSA por servicio y ambiente**, que solo puede leer su propio secreto.

## DORA metrics: cómo saber si funciona

| Métrica | Sin IDP | Con IDP |
|---|---|---|
| Deployment frequency | Una vez por semana | Varias veces al día |
| Lead time for changes | Días | Horas |
| Change failure rate | Alto | Más bajo: las guardrails viven en el golden path |
| Time to restore | Horas | Minutos: un rollback es un commit |

Son el objetivo, no una medición de este repo.

## Recursos

- [Documentación de Backstage](https://backstage.io/docs)
- [Software Templates de Backstage](https://backstage.io/docs/features/software-templates/)
- [AWS Containers Blog](https://aws.amazon.com/blogs/containers/)
- [Argo CD: patrón app-of-apps](https://argo-cd.readthedocs.io/en/stable/operator-manual/cluster-bootstrapping/)
- [DORA metrics](https://dora.dev/guides/dora-metrics-four-keys/)
- [Humanitec: whitepapers y benchmarks](https://humanitec.com/whitepapers)

## Autora

**Joice Chávez** · AWS Community Builder

[![LinkedIn](https://img.shields.io/badge/LinkedIn-jkcv-blue)](https://www.linkedin.com/in/jkcv/)
[![GitHub](https://img.shields.io/badge/GitHub-WeirdSplash-black)](https://github.com/WeirdSplash)

Si este repo te sirvió, dale una ⭐ y compártelo con tu equipo.
