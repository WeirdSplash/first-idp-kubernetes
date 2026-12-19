# Argo CD

- `backstage-app.yaml`: despliega el propio Backstage desde `backstage/k8s`.

Los microservicios no se despliegan desde aquí: viven en el repo GitOps
(ver `gitops-manifests/`), donde una Application raíz (patrón *app-of-apps*)
recoge cada Application que el template de Backstage agrega por PR.

Instalación de Argo CD: https://argo-cd.readthedocs.io/en/stable/getting_started/
