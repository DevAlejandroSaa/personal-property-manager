#!/bin/bash

set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"

BASE_COMPOSE="$ROOT/docker/docker-compose.yml"
SERVICE_DIR="$ROOT/docker/services"

# volumes

# infra
mkdir -p "$ROOT/docker/services/volumes/postgres/data"
mkdir -p "$ROOT/docker/services/volumes/dragonfly/data"
mkdir -p "$ROOT/docker/services/volumes/fakecloud/data"

# monitoreo
mkdir -p "$ROOT/docker/services/volumes/loki/data"
mkdir -p "$ROOT/docker/services/volumes/grafana/data"
mkdir -p "$ROOT/docker/conf/loki"
mkdir -p "$ROOT/docker/conf/grafana/provisioning/datasources"

# testing
mkdir -p "$ROOT/docker/services/volumes/sonarqube/data"
mkdir -p "$ROOT/docker/services/volumes/sonarqube/extensions"
mkdir -p "$ROOT/docker/services/volumes/sonarqube/logs"

# secret
mkdir -p "$ROOT/docker/services/volumes/vault/data"

# Construir lista de archivos -f
COMPOSE_FILES=(-f "$BASE_COMPOSE")

for file in "$SERVICE_DIR"/*.yml; do
  [ -e "$file" ] || continue
  echo "📦 Incluyendo $(basename "$file")"
  COMPOSE_FILES+=(-f "$file")
done

echo "🚀 Levantando sistema completo..."

docker compose --project-directory "$ROOT/docker" "${COMPOSE_FILES[@]}" up -d

echo "✅ Sistema levantado"