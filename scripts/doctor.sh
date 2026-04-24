#!/usr/bin/env bash
#
# doctor.sh
#
# Verifica el estado operativo del entorno AI Assisted Dev Environments.
#
# Responsabilidades:
# - comprobar requisitos base del entorno
# - comprobar herramientas declaradas por el environment/resolved
# - validar opcionalmente runtime local de IA
# - validar opcionalmente entorno local de proyecto (.venv)
#
# Uso:
#   ./scripts/doctor.sh
#   ./scripts/doctor.sh .generated/resolved-environment.yaml
#
# Notas:
# - Si se pasa un resolved-environment.yaml, se usa como fuente de verdad.
# - Si no se pasa nada, se ejecutan comprobaciones con defaults razonables.
#

set -euo pipefail

EXIT_CODE=0

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
INPUT_FILE="${1:-}"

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

load_environment_if_provided() {
  if [[ -z "${INPUT_FILE}" ]]; then
    return
  fi

  if [[ ! -f "${INPUT_FILE}" ]]; then
    fail "Environment input file not found: ${INPUT_FILE}"
    return
  fi

  # shellcheck disable=SC2046
  eval "$(
    python3 "${SCRIPT_DIR}/read_environment.py" \
      --file "${INPUT_FILE}" \
      --export
  )"

  pass "Loaded environment from ${INPUT_FILE}"
}

check_wsl() {
  if [[ "${POLICY_ENFORCE_WSL:-true}" != "true" ]]; then
    warn "WSL enforcement disabled by environment policy"
    return
  fi

  if grep -qi microsoft /proc/version 2>/dev/null || [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
    pass "Running inside WSL"
  else
    fail "Not running inside WSL"
  fi
}

check_linux_workspace() {
  local cwd
  cwd="$(pwd)"

  if [[ "${POLICY_PREFER_LINUX_FILESYSTEM_WORKSPACE:-true}" != "true" ]]; then
    warn "Linux filesystem workspace preference disabled by policy"
    return
  fi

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
  if [[ "${DOCKER_REQUIRED:-true}" != "true" ]]; then
    warn "Docker not marked as required by environment"
    return
  fi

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
  if [[ "${OLLAMA_PROVIDER:-}" != "ollama" ]]; then
    warn "Local AI provider is not Ollama; skipping Ollama container check"
    return
  fi

  if [[ "${OLLAMA_EXECUTION:-docker}" != "docker" ]]; then
    warn "Ollama execution is not docker; skipping Ollama container check"
    return
  fi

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
  if [[ "${OLLAMA_PROVIDER:-}" != "ollama" ]]; then
    warn "Local AI provider is not Ollama; skipping Ollama endpoint check"
    return
  fi

  local endpoint="${OLLAMA_ENDPOINT:-${OLLAMA_BASE_URL:-http://localhost:11434}}"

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
  if [[ "${OLLAMA_PROVIDER:-}" != "ollama" ]]; then
    warn "Local AI provider is not Ollama; skipping Ollama model check"
    return
  fi

  local endpoint="${OLLAMA_ENDPOINT:-${OLLAMA_BASE_URL:-http://localhost:11434}}"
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
  if [[ -n "${VSCODE_IPC_HOOK_CLI:-}" || ( -n "${TERM_PROGRAM:-}" && "${TERM_PROGRAM:-}" == "vscode" ) ]]; then
    pass "Session appears to be opened from VS Code / Remote"
  else
    warn "Session does not appear to be launched from VS Code Remote-WSL"
  fi
}

check_declared_cli_tools() {
  local cli_tools="${CLI_TOOLS_REQUIRED:-}"

  if [[ -z "${cli_tools}" ]]; then
    warn "No required CLI tools declared by environment"
    return
  fi

  for tool in ${cli_tools}; do
    case "${tool}" in
      claude)
        check_cmd claude "Claude CLI available"
        ;;
      codex)
        check_cmd codex "Codex CLI available"
        ;;
      *)
        warn "No doctor check mapped for CLI tool: ${tool}"
        ;;
    esac
  done
}

check_project_env() {
  if [[ "${STACK_CREATE_PROJECT_ENV:-false}" != "true" ]]; then
    warn "Project-local environment is not required by stack"
    return
  fi

  local env_dir="${VENV_DIR:-.venv}"

  if [[ -d "${env_dir}" ]]; then
    pass "Project-local environment directory found (${env_dir})"
  else
    warn "No project-local environment directory found (${env_dir})"
  fi
}

main() {
  echo "== AI Assisted Dev Environment Doctor =="
  echo

  load_environment_if_provided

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

  check_declared_cli_tools
  echo

  check_project_env

  echo
  if [[ "$EXIT_CODE" -eq 0 ]]; then
    pass "Environment checks completed successfully"
  else
    fail "Environment checks completed with errors"
  fi

  exit "$EXIT_CODE"
}

main "$@"