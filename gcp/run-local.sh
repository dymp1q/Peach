#!/usr/bin/env bash
# Lab 9 without a Google Cloud account: run the image exactly as Cloud Run
# would (PORT=8080, the runtime target, no Compose, no bind mounts) next to a
# local PostgreSQL, and serve the static frontend built against it.
#
#   gcp/run-local.sh          # start
#   gcp/run-local.sh down     # stop and remove everything it started
set -euo pipefail

cd "$(dirname "$0")/.."

NET=spry-gcp-local
DB=spry-gcp-db
API=spry-gcp-api
WEB=spry-gcp-web

if [[ "${1:-}" == "down" ]]; then
  docker rm -f "$WEB" "$API" "$DB" >/dev/null 2>&1 || true
  docker network rm "$NET" >/dev/null 2>&1 || true
  echo "stopped"
  exit 0
fi

docker network inspect "$NET" >/dev/null 2>&1 || docker network create "$NET" >/dev/null

# Stands in for Cloud SQL for PostgreSQL 17.
docker rm -f "$DB" >/dev/null 2>&1 || true
docker run -d --name "$DB" --network "$NET" \
  -e POSTGRES_USER=peach -e POSTGRES_PASSWORD=peach -e POSTGRES_DB=peach \
  postgres:17-alpine >/dev/null
until docker exec "$DB" pg_isready -U peach -d peach >/dev/null 2>&1; do sleep 1; done
echo "db ready"

# The image Cloud Run would pull from Artifact Registry.
docker build -q --target runtime -t spry-backend:cloudrun backend >/dev/null
docker rm -f "$API" >/dev/null 2>&1 || true
docker run -d --name "$API" --network "$NET" \
  -e PORT=8080 -p 8080:8080 \
  -e APP_ENV=production \
  -e DATABASE_URL="postgresql+asyncpg://peach:peach@$DB:5432/peach" \
  -e CORS_ORIGINS="http://localhost:5174" \
  spry-backend:cloudrun >/dev/null
until curl -fsS http://localhost:8080/health >/dev/null 2>&1; do sleep 1; done
echo "api ready on :8080"

# Stands in for Firebase Hosting: the static bundle, API base baked in at build time.
docker build -q --target runtime --build-arg VITE_API_URL=http://localhost:8080 \
  -t spry-frontend:hosting frontend >/dev/null
docker rm -f "$WEB" >/dev/null 2>&1 || true
docker run -d --name "$WEB" -p 5174:5173 spry-frontend:hosting >/dev/null
until curl -fsS http://localhost:5174 >/dev/null 2>&1; do sleep 1; done
echo "frontend ready on :5174 (:5173 is left to docker compose)"
