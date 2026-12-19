# Troubleshooting

## Backstage no compila en local (Mac con chip ARM)

Síntomas: errores de dependencias nativas durante `yarn install`, o
incompatibilidades entre la versión de Node y paquetes del monorepo.

Qué revisar:

- Backstage exige Node 24 o superior desde la versión 1.58. Con Node 18, 20 o 22
  `@backstage/create-app` se niega a continuar.
- Aunque tengas la versión correcta, los módulos nativos pueden fallar según tu
  arquitectura y herramientas de compilación.

Solución recomendada: no compiles en tu máquina. `backstage/Dockerfile` genera y
compila la app dentro de un contenedor Linux:

```bash
cd backstage
docker compose up --build
```

## El campo "Equipo dueño" del template aparece vacío

El `OwnerPicker` lista entidades `Group` del catálogo. Verifica que
`catalog/org.yaml` esté registrado (lo incluye `catalog/all-components.yaml`).

## El workflow generado falla con un error de plantilla

En un skeleton de Backstage, `${{ }}` lo interpreta el Scaffolder antes que
GitHub Actions. Todo lo que sea de GitHub Actions tiene que ir dentro de
`{% raw %}` ... `{% endraw %}`, incluidos los comentarios.

## El job `update-manifests` no puede hacer push al repo GitOps

El `GITHUB_TOKEN` de un workflow solo tiene permisos sobre su propio repo.
Crea una GitHub App con permiso de escritura en `gitops-manifests`, instálala
en la organización y define `GITOPS_APP_ID` (variable) y
`GITOPS_APP_PRIVATE_KEY` (secret).

## El pod queda en ImagePullBackOff justo después de crear el servicio

El manifiesto inicial apunta al tag `initial`, que todavía no existe. Haz merge
del PR de GitOps y luego un push a `main` en el repo del servicio (o vuelve a
correr el workflow).

## `pytest` no encuentra el módulo `main`

El skeleton trae `pytest.ini` con `pythonpath = .`. Si lo borraste, vuelve a
agregarlo.
