# syntax=docker/dockerfile:1
#
# Construye una app de Backstage completa DENTRO de Docker.
# Así evitas los problemas de dependencias nativas y versiones de Node
# que aparecen al compilar en local (por ejemplo, en Macs con chip ARM).
#
#   docker build -t idp-backstage ./backstage
#
# Requiere Node 24 (lo exige Backstage >= 1.58), que ya viene en la imagen base.

ARG NODE_IMAGE=node:24-trixie-slim

# ---------- Etapa 1: generar y compilar la app ----------
FROM ${NODE_IMAGE} AS build

RUN apt-get update && \
    apt-get install -y --no-install-recommends python3 g++ make git ca-certificates libsqlite3-dev && \
    rm -rf /var/lib/apt/lists/*

ARG CREATE_APP_VERSION=0.9.5
ENV BACKSTAGE_APP_NAME=idp-backstage

WORKDIR /build
RUN npx -y @backstage/create-app@${CREATE_APP_VERSION} --skip-install --path app

WORKDIR /build/app
RUN yarn install && \
    yarn tsc && \
    yarn build:backend

# ---------- Etapa 2: imagen de ejecución ----------
FROM ${NODE_IMAGE}

# libsqlite3 para el backend y mkdocs para que TechDocs genere la documentación
RUN apt-get update && \
    apt-get install -y --no-install-recommends libsqlite3-dev python3 python3-venv && \
    python3 -m venv /opt/mkdocs && \
    /opt/mkdocs/bin/pip install --no-cache-dir mkdocs-techdocs-core && \
    rm -rf /var/lib/apt/lists/*
ENV PATH="/opt/mkdocs/bin:${PATH}"

USER node
WORKDIR /app
ENV NODE_ENV=production

COPY --from=build --chown=node:node /build/app/.yarn ./.yarn
COPY --from=build --chown=node:node /build/app/.yarnrc.yml /build/app/backstage.json /build/app/yarn.lock /build/app/package.json ./
COPY --from=build --chown=node:node /build/app/packages/backend/dist/skeleton.tar.gz ./
RUN tar xzf skeleton.tar.gz && rm skeleton.tar.gz

RUN yarn workspaces focus --all --production && rm -rf "$(yarn cache clean)"

COPY --from=build --chown=node:node /build/app/packages/backend/dist/bundle.tar.gz /build/app/app-config.yaml ./
RUN tar xzf bundle.tar.gz && rm bundle.tar.gz

# app-config.production.yaml se monta desde fuera (docker-compose o ConfigMap).
CMD ["node", "packages/backend", "--config", "app-config.yaml", "--config", "app-config.production.yaml"]
