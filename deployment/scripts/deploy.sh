#!/usr/bin/env bash
set -euo pipefail

# Taste Realm server deployment script
# Usage: bash deployment/scripts/deploy.sh [all|api|web|uni]

TARGET="${1:-all}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPLOY_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${DEPLOY_DIR}/.env"
COMPOSE_FILE="${DEPLOY_DIR}/docker-compose.yml"

case "${TARGET}" in
  all|api|web|uni) ;;
  *)
    echo "[ERROR] Invalid target '${TARGET}'. Expected one of: all, api, web, uni" >&2
    exit 1
    ;;
esac

if ! command -v docker >/dev/null 2>&1; then
  echo "[ERROR] docker is not installed on this server." >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "[ERROR] docker compose v2 plugin is not available." >&2
  exit 1
fi

if [ ! -f "${ENV_FILE}" ]; then
  echo "[ERROR] Missing ${ENV_FILE}. Copy deployment/.env.example to deployment/.env and configure strong passwords first." >&2
  exit 1
fi

if grep -Eq '^(MYSQL_ROOT_PASSWORD|MYSQL_PASSWORD)=change_me_' "${ENV_FILE}"; then
  echo "[ERROR] Placeholder passwords detected in ${ENV_FILE}. Please set real passwords before deploying." >&2
  exit 1
fi

cd "${DEPLOY_DIR}"

echo "[INFO] Validating Docker Compose config..."
docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" config --quiet

if [ "${TARGET}" = "all" ]; then
  echo "[INFO] Building and starting all services..."
  docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" up -d --build --remove-orphans
  CHECK_SERVICES=("mysql" "api" "web" "uni")
else
  echo "[INFO] Building and updating service: ${TARGET}..."
  docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" up -d --build --no-deps "${TARGET}"
  CHECK_SERVICES=("${TARGET}")
fi

echo "[INFO] Waiting for service health checks..."
DEADLINE=$((SECONDS + 150))
for svc in "${CHECK_SERVICES[@]}"; do
  while true; do
    CID="$(docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" ps -q "${svc}")"
    if [ -z "${CID}" ]; then
      echo "[ERROR] Container for service '${svc}' not found." >&2
      exit 1
    fi
    STATUS="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "${CID}")"
    if [ "${STATUS}" = "healthy" ] || [ "${STATUS}" = "running" ]; then
      # If healthcheck is configured, require healthy; running only applies when no healthcheck exists
      HAS_HEALTH="$(docker inspect --format '{{if .State.Health}}yes{{else}}no{{end}}' "${CID}")"
      if [ "${HAS_HEALTH}" = "no" ] || [ "${STATUS}" = "healthy" ]; then
        echo "[OK] Service '${svc}' is ${STATUS}."
        break
      fi
    fi
    if [ "${STATUS}" = "unhealthy" ] || [ "${STATUS}" = "exited" ] || [ "${STATUS}" = "dead" ]; then
      echo "[ERROR] Service '${svc}' failed with status: ${STATUS}" >&2
      docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" logs --tail=60 "${svc}" >&2 || true
      exit 1
    fi
    if [ "${SECONDS}" -ge "${DEADLINE}" ]; then
      echo "[ERROR] Timed out waiting for service '${svc}' (last status: ${STATUS})." >&2
      docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" logs --tail=60 "${svc}" >&2 || true
      exit 1
    fi
    sleep 3
  done
done

echo "[INFO] Pruning dangling images..."
docker image prune -f >/dev/null || true

echo "[INFO] Current stack status:"
docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" ps
echo "[DONE] Deployment (${TARGET}) succeeded."
