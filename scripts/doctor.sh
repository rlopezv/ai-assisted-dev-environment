#!/usr/bin/env bash
set -euo pipefail

EXIT_CODE=0

pass() {
  echo "✅ $1"
}

warn() {
  echo "⚠️  $1"
}

fail() {
  echo "❌ $1"
  EXIT_CODE=1
}

check_cmd() {
  local cmd="$1"
  local label="$2"
  if command -v "$cmd" >/dev/null 2>&1; then
    pass "$label"
  else
    fail "$label"
  fi
}

check_wsl() {
  if grep -qi microsoft /proc/version 2>/dev/null || [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
    pass "Running inside WSL"
  else
    fail "Not running inside WSL"
  fi
}

check_linux_workspace() {
  local cwd
  cwd="$(pwd)"
  if [[ "$cwd" == /mnt/* ]]; then
    warn "Workspace is under $cwd; prefer Linux filesystem (e.g. ~/workspace)"
  else
    pass "Workspace is on Linux filesystem"
  fi
}

check_python() {
  if command -v python3 >/dev/null 2>&1; then
    local version
    version="$(python3 --version 2>&1 || true)"
    pass "Python available (${version})"
  else
    fail "Python 3 not available"
  fi
}

check_docker() {
  if ! command -v docker >/dev/null 2>&1; then
    fail "Docker CLI not available"
    return
  fi

  pass "Docker CLI available"

  if docker info >/dev/null 2>&1; then
    pass "Docker daemon reachable"
  else
    fail "Docker daemon not reachable"
  fi
}

check_ollama_container() {
  if ! command -v docker >/dev/null 2>&1; then
    fail "Cannot check Ollama container without Docker"
    return
  fi

  local container_id
  container_id="$(docker ps --filter 'ancestor=ollama/ollama:latest' --format '{{.ID}}' | head -n 1 || true)"

  if [[ -n "$container_id" ]]; then
    pass "Ollama container is running (${container_id})"
  else
    warn "No running container found for image ollama/ollama:latest"
  fi
}

check_ollama_endpoint() {
  local endpoint="${OLLAMA_BASE_URL:-http://localhost:11434}"

  if command -v curl >/dev/null 2>&1; then
    if curl -fsS "${endpoint}/api/tags" >/dev/null 2>&1; then
      pass "Ollama endpoint reachable at ${endpoint}"
    else
      fail "Ollama endpoint not reachable at ${endpoint}"
    fi
  else
    fail "curl not available; cannot validate Ollama endpoint"
  fi
}

check_ollama_model() {
  local endpoint="${OLLAMA_BASE_URL:-http://localhost:11434}"
  local model="${OLLAMA_MODEL:-qwen2.5:7b}"

  if ! command -v curl >/dev/null 2>&1; then
    fail "curl not available; cannot validate Ollama model"
    return
  fi

  if curl -fsS "${endpoint}/api/tags" | grep -q "\"name\":\"${model}\""; then
    pass "Required Ollama model available (${model})"
  else
    warn "Required Ollama model not found (${model})"
  fi
}

check_vscode_remote_hint() {
  if [[ -n "${VSCODE_IPC_HOOK_CLI:-}" || -n "${TERM_PROGRAM:-}" && "${TERM_PROGRAM:-}" == "vscode" ]]; then
    pass "Session appears to be opened from VS Code / Remote"
  else
    warn "Session does not appear to be launched from VS Code Remote-WSL"
  fi
}

main() {
  echo "== AI Assisted Dev Environment Doctor =="
  echo

  check_wsl
  check_linux_workspace
  check_vscode_remote_hint
  echo

  check_python
  check_cmd git "Git available"
  check_cmd curl "curl available"
  check_cmd unzip "unzip available"
  check_cmd 7z "7z available"
  check_cmd unrar "unrar available"
  check_cmd tesseract "Tesseract available"
  echo

  check_docker
  check_ollama_container
  check_ollama_endpoint
  check_ollama_model
  echo

  check_cmd claude "Claude CLI available"
  check_cmd codex "Codex CLI available"
  echo

  if [[ -d ".venv" ]]; then
    pass "Python virtual environment directory found (.venv)"
  else
    warn "No .venv directory found in current workspace"
  fi

  echo
  if [[ "$EXIT_CODE" -eq 0 ]]; then
    pass "Environment checks completed successfully"
  else
    fail "Environment checks completed with errors"
  fi

  exit "$EXIT_CODE"
}

main "$@"