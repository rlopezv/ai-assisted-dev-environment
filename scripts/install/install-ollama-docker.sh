#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

OLLAMA_CONTAINER="${OLLAMA_CONTAINER:-ollama}"
OLLAMA_PORT="${OLLAMA_PORT:-11434}"
OLLAMA_VOLUME="${OLLAMA_VOLUME:-ollama-data}"
OLLAMA_MODEL="${OLLAMA_MODEL:-qwen2.5:7b}"
OLLAMA_IMAGE="${OLLAMA_IMAGE:-ollama/ollama:latest}"
OLLAMA_ENDPOINT="${OLLAMA_ENDPOINT:-http://localhost:${OLLAMA_PORT}}"

if ! command -v docker >/dev/null 2>&1; then
  print_err "Docker CLI no disponible"
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  print_err "Docker daemon no accesible"
  exit 1
fi

if docker ps --format '{{.Names}}' | grep -qx "${OLLAMA_CONTAINER}"; then
  print_ok "El contenedor Ollama ya está en ejecución"
else
  if docker ps -a --format '{{.Names}}' | grep -qx "${OLLAMA_CONTAINER}"; then
    print_info "Arrancando contenedor existente: ${OLLAMA_CONTAINER}"
    docker start "${OLLAMA_CONTAINER}" >/dev/null
  else
    print_info "Creando contenedor Ollama..."
    docker run -d \
      --name "${OLLAMA_CONTAINER}" \
      -p "${OLLAMA_PORT}:11434" \
      -v "${OLLAMA_VOLUME}:/root/.ollama" \
      --restart unless-stopped \
      "${OLLAMA_IMAGE}" >/dev/null
  fi
  print_ok "Contenedor Ollama operativo"
fi

print_info "Esperando endpoint de Ollama..."
for _ in $(seq 1 20); do
  if curl -fsS "${OLLAMA_ENDPOINT}/api/tags" >/dev/null 2>&1; then
    print_ok "Endpoint de Ollama accesible"
    break
  fi
  sleep 1
done

if ! curl -fsS "${OLLAMA_ENDPOINT}/api/tags" >/dev/null 2>&1; then
  print_err "No se pudo acceder al endpoint de Ollama en ${OLLAMA_ENDPOINT}"
  exit 1
fi

if curl -fsS "${OLLAMA_ENDPOINT}/api/tags" | grep -q "\"name\":\"${OLLAMA_MODEL}\""; then
  print_ok "Modelo ya disponible: ${OLLAMA_MODEL}"
else
  print_info "Descargando modelo ${OLLAMA_MODEL}..."
  docker exec -it "${OLLAMA_CONTAINER}" ollama pull "${OLLAMA_MODEL}"
  print_ok "Modelo descargado: ${OLLAMA_MODEL}"
fi