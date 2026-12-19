# ${{ values.name }}

${{ values.description }}

- **Equipo dueño:** ${{ values.owner }}
- **Ambiente inicial:** ${{ values.environment }}

## Cómo llega a producción

1. Haces push a `main`.
2. GitHub Actions corre los tests, construye la imagen y la sube a Amazon ECR.
3. El pipeline actualiza el tag de la imagen en `${{ values.org }}/gitops-manifests`
   (`apps/${{ values.name }}/${{ values.environment }}`).
4. Argo CD detecta el commit y sincroniza el cluster.

## Desarrollo local

```bash
pip install -r requirements-dev.txt
pytest
uvicorn main:app --reload --port ${{ values.port }}
```
