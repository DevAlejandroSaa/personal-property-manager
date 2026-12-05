#!/bin/bash

set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"

BASE_COMPOSE="$ROOT/docker/docker-compose.yml"
SERVICE_DIR="$ROOT/docker/services"
VOLUMES="$ROOT/docker/volumes"

# volumes

# app
mkdir -p "$VOLUMES/spring-boot/m2"

# infra
mkdir -p "$VOLUMES/postgres/data"
mkdir -p "$VOLUMES/dragonfly/data"
mkdir -p "$VOLUMES/fakecloud/data"

# monitoreo
mkdir -p "$VOLUMES/loki/data"
mkdir -p "$VOLUMES/grafana/data"
mkdir -p "$VOLUMES/prometheus/data"

# testing
mkdir -p "$VOLUMES/sonarqube/data"
mkdir -p "$VOLUMES/sonarqube/extensions"
mkdir -p "$VOLUMES/sonarqube/logs"

# secret
mkdir -p "$VOLUMES/vault/data"

# Construir lista de archivos -f
COMPOSE_FILES=(-f "$BASE_COMPOSE")

for file in "$SERVICE_DIR"/*.yml; do
  [ -e "$file" ] || continue
  echo "📦 Incluyendo $(basename "$file")"
  COMPOSE_FILES+=(-f "$file")
done

echo "🚀 Levantando sistema completo..."

docker compose --project-directory "$ROOT/docker" "${COMPOSE_FILES[@]}" up -d --build

echo "✅ Sistema levantado"