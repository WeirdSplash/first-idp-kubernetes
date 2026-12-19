# Repo GitOps de ejemplo

Así se ve el repo `gitops-manifests` de tu organización después de crear
`mi-servicio` en staging desde Backstage. En la vida real es un repo aparte;
aquí está como carpeta para que veas el resultado completo.

```
gitops-manifests/
├── argocd/root.yaml                    # app-of-apps, se aplica una vez
├── argocd-apps/
│   └── mi-servicio-staging.yaml        # llega por PR desde Backstage
└── apps/mi-servicio/
    ├── base/                           # Deployment + Service
    └── staging/                        # namespace, ServiceAccount (IRSA) y tag de la imagen
```

Quién escribe qué:

- **Backstage** abre un PR con `apps/<servicio>/` y `argocd-apps/<servicio>-<ambiente>.yaml`.
- **GitHub Actions** (el CI del servicio) actualiza `newTag` en
  `apps/<servicio>/<ambiente>/kustomization.yaml` con cada push a `main`.
- **Argo CD** sincroniza: en staging de forma automática, en production con
  aprobación manual del sync.

Para probar el render:

```bash
kustomize build apps/mi-servicio/staging
```

La primera vez, `newTag: initial` no existe en ECR: el pod queda en
`ImagePullBackOff` hasta el primer push a `main`. Es esperado.
