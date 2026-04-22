#!/usr/bin/env bash
set -euo pipefail

OLLAMA_PORT="${OLLAMA_PORT:-11434}"
OLLAMA_VOLUME="${OLLAMA_VOLUME:-ollama-data}"
OLLAMA_CONTAINER="${OLLAMA_CONTAINER:-ollama}"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker CLI not found"
  exit 1
fi

if docker ps --format '{{.Names}}' | grep -qx "${OLLAMA_CONTAINER}"; then
  echo "Ollama container already running: ${OLLAMA_CONTAINER}"
  exit 0
fi

if docker ps -a --format '{{.Names}}' | grep -qx "${OLLAMA_CONTAINER}"; then
  echo "Starting existing Ollama container: ${OLLAMA_CONTAINER}"
  docker start "${OLLAMA_CONTAINER}"
  exit 0
fi

echo "Creating Ollama container: ${OLLAMA_CONTAINER}"
docker run -d \
  --name "${OLLAMA_CONTAINER}" \
  -p "${OLLAMA_PORT}:11434" \
  -v "${OLLAMA_VOLUME}:/root/.ollama" \
  --restart unless-stopped \
  ollama/ollama:latest