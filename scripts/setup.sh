#!/usr/bin/env bash
#
# setup.sh
#
# Orquestador principal del setup del entorno AI Assisted Dev Environments.
#
# Responsabilidades:
# - aceptar como entrada una composition o un resolved-environment
# - validar el repositorio antes de ejecutar setup
# - resolver la composition cuando sea necesario
# - cargar configuración operativa desde read_environment.py
# - delegar instalación y configuración en scripts especializados
#
# Uso:
#   ./scripts/setup.sh
#   ./scripts/setup.sh compositions/examples/document-intelligence-local.yaml
#   ./scripts/setup.sh .generated/resolved-environment.yaml
#
# Flujo:
#   input -> validate.py -> resolve (si aplica) -> read_environment.py
#         -> install scripts -> doctor.sh
#
# Notas:
# - Este script no implementa lógica de composición.
# - La resolución se delega en resolve_composition.py.
# - La configuración operativa se toma del resolved-environment.yaml.
#

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
INSTALL_DIR="${SCRIPT_DIR}/install"

DEFAULT_INPUT="${REPO_ROOT}/compositions/examples/document-intelligence-local.yaml"
INPUT_FILE="${1:-${DEFAULT_INPUT}}"
RESOLVED_ENV_FILE="${REPO_ROOT}/.generated/resolved-environment.yaml"

banner() {
  echo ""
  echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
  echo -e "${CYAN}║     AI Assisted Dev Environments — Setup                 ║${NC}"
  echo -e "${CYAN}║     validate → resolve → setup                           ║${NC}"
  echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}"
  echo ""
}

check_wsl() {
  if grep -qi microsoft /proc/version 2>/dev/null || [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
    print_ok "Running inside WSL"
  else
    print_err "This setup is intended to run inside WSL"
    exit 1
  fi
}

check_python() {
  if command -v python3 >/dev/null 2>&1; then
    print_ok "python3 available"
  else
    print_err "python3 is required"
    exit 1
  fi
}

ensure_input_exists() {
  if [[ ! -f "${INPUT_FILE}" ]]; then
    print_err "Input file not found: ${INPUT_FILE}"
    exit 1
  fi
}

run_validation() {
  print_info "Validating repository..."
  python3 "${SCRIPT_DIR}/validate.py" --repo-root "${REPO_ROOT}"
  print_ok "Validation completed"
  echo ""
}

is_resolved_input() {
  local input_basename
  input_basename="$(basename "${INPUT_FILE}")"

  if [[ "${input_basename}" == "resolved-environment.yaml" ]]; then
    return 0
  fi

  if grep -q "^_composition:" "${INPUT_FILE}" 2>/dev/null; then
    return 0
  fi

  return 1
}

resolve_if_needed() {
  mkdir -p "${REPO_ROOT}/.generated"

  if is_resolved_input; then
    ENV_FILE="${INPUT_FILE}"
    print_ok "Using existing resolved environment: ${ENV_FILE}"
  else
    print_info "Resolving composition..."
    python3 "${SCRIPT_DIR}/resolve_composition.py" \
      --repo-root "${REPO_ROOT}" \
      --composition "${INPUT_FILE}" \
      --output "${RESOLVED_ENV_FILE}" >/dev/null

    ENV_FILE="${RESOLVED_ENV_FILE}"
    print_ok "Resolved environment written to ${ENV_FILE}"
  fi

  echo ""
}

load_environment_exports() {
  if [[ ! -f "${ENV_FILE}" ]]; then
    print_err "Resolved environment not found: ${ENV_FILE}"
    exit 1
  fi

  # shellcheck disable=SC2046
  eval "$(
    python3 "${SCRIPT_DIR}/read_environment.py" \
      --file "${ENV_FILE}" \
      --export
  )"

  print_ok "Environment loaded: ${ENV_ID:-unknown}"
  [[ -n "${ENV_DISPLAY_NAME:-}" ]] && print_info "Name: ${ENV_DISPLAY_NAME}"
  [[ -n "${PYTHON_VERSION:-}" ]] && print_info "Python target: ${PYTHON_VERSION}"
  [[ -n "${OLLAMA_MODEL:-}" ]] && print_info "Local AI model: ${OLLAMA_MODEL}"
  [[ -n "${OLLAMA_ENDPOINT:-}" ]] && print_info "Local AI endpoint: ${OLLAMA_ENDPOINT}"
  [[ -n "${WORKSPACE_LOCATION:-}" ]] && print_info "Workspace location: ${WORKSPACE_LOCATION}"
  echo ""
}

resolve_stack_install_script() {
  STACK_INSTALL_SCRIPT="${STACK_INSTALL_SCRIPT:-}"
  STACK_CREATE_PROJECT_ENV="${STACK_CREATE_PROJECT_ENV:-false}"
  STACK_SETUP_BACKEND="${STACK_SETUP_BACKEND:-}"

  if [[ -z "${STACK_INSTALL_SCRIPT}" ]]; then
    # Fallback conservador mientras termina el dispatcher real por stack.
    STACK_INSTALL_SCRIPT="install-python-base.sh"
    print_warn "STACK_INSTALL_SCRIPT not exported; using fallback: ${STACK_INSTALL_SCRIPT}"
  fi

  if [[ -z "${STACK_SETUP_BACKEND}" ]]; then
    STACK_SETUP_BACKEND="python"
  fi

  export STACK_INSTALL_SCRIPT STACK_CREATE_PROJECT_ENV STACK_SETUP_BACKEND
}

maybe_install_wsl_base() {
  echo -e "${CYAN}Install required WSL base dependencies from resolved environment? (Y/n)${NC}"
  read -r INSTALL_WSL_BASE
  INSTALL_WSL_BASE="${INSTALL_WSL_BASE:-Y}"

  if [[ "${INSTALL_WSL_BASE}" =~ ^[Yy]$ ]]; then
    export APT_PACKAGES
    "${INSTALL_DIR}/install-wsl-base.sh"
    echo ""
  fi
}

maybe_check_docker() {
  if [[ "${DOCKER_REQUIRED:-false}" != "true" ]]; then
    print_info "Docker is not marked as required by the resolved environment"
    echo ""
    return
  fi

  echo -e "${CYAN}Verify Docker availability in WSL? (Y/n)${NC}"
  read -r CHECK_DOCKER
  CHECK_DOCKER="${CHECK_DOCKER:-Y}"

  if [[ "${CHECK_DOCKER}" =~ ^[Yy]$ ]]; then
    if ! "${INSTALL_DIR}/install-docker-checks.sh"; then
      print_warn "Docker is not fully operational yet"
    fi
    echo ""
  fi
}

maybe_install_vscode_extensions() {
  echo -e "${CYAN}Install VS Code extensions from environment/stack metadata? (Y/n)${NC}"
  read -r INSTALL_VSCODE
  INSTALL_VSCODE="${INSTALL_VSCODE:-Y}"

  if [[ "${INSTALL_VSCODE}" =~ ^[Yy]$ ]]; then
    export EDITOR_EXTENSIONS
    "${INSTALL_DIR}/install-vscode-extensions.sh" "${STACK_SETUP_BACKEND}"
    echo ""
  fi
}

maybe_install_cli_tools() {
  local cli_tools="${CLI_TOOLS_REQUIRED:-}"

  if [[ -z "${cli_tools}" ]]; then
    print_info "No required CLI tools declared in the resolved environment"
    echo ""
    return
  fi

  echo -e "${CYAN}Install required CLI tools (${cli_tools})? (Y/n)${NC}"
  read -r INSTALL_CLI
  INSTALL_CLI="${INSTALL_CLI:-Y}"

  if [[ ! "${INSTALL_CLI}" =~ ^[Yy]$ ]]; then
    echo ""
    return
  fi

  for tool in ${cli_tools}; do
    case "${tool}" in
      claude)
        echo -e "${CYAN}Configuring Claude CLI...${NC}"
        "${INSTALL_DIR}/install-claude.sh"
        ;;
      codex)
        echo -e "${CYAN}Configuring Codex CLI...${NC}"
        "${INSTALL_DIR}/install-codex.sh"
        ;;
      *)
        print_warn "No installer mapped for CLI tool: ${tool}"
        ;;
    esac
    echo ""
  done
}

maybe_setup_local_ai() {
  if [[ -z "${OLLAMA_PROVIDER:-}" ]]; then
    print_info "No local AI runtime declared in resolved environment"
    echo ""
    return
  fi

  if [[ "${OLLAMA_PROVIDER}" != "ollama" ]]; then
    print_warn "Local AI provider '${OLLAMA_PROVIDER}' is declared but not yet automated by setup.sh"
    echo ""
    return
  fi

  if [[ "${OLLAMA_EXECUTION:-}" != "docker" ]]; then
    print_warn "Ollama execution mode '${OLLAMA_EXECUTION:-unknown}' is declared but only docker is automated currently"
    echo ""
    return
  fi

  echo -e "${CYAN}Configure local AI runtime (${OLLAMA_PROVIDER} via ${OLLAMA_EXECUTION})? (y/N)${NC}"
  read -r USE_LOCAL_AI

  if [[ "${USE_LOCAL_AI}" =~ ^[Yy]$ ]]; then
    export OLLAMA_MODEL OLLAMA_PORT OLLAMA_VOLUME OLLAMA_CONTAINER OLLAMA_IMAGE OLLAMA_ENDPOINT
    "${INSTALL_DIR}/install-ollama-docker.sh"
    echo ""
  fi
}

maybe_create_project_env() {
  if [[ "${STACK_CREATE_PROJECT_ENV}" != "true" ]]; then
    print_info "This stack does not require a project-local environment"
    echo ""
    return
  fi

  echo -e "${CYAN}Create project-local environment (${VENV_DIR:-.venv}) using ${STACK_INSTALL_SCRIPT}? (y/N)${NC}"
  read -r CREATE_PROJECT_ENV

  if [[ "${CREATE_PROJECT_ENV}" =~ ^[Yy]$ ]]; then
    export VENV_DIR
    "${INSTALL_DIR}/${STACK_INSTALL_SCRIPT}"
    echo ""
  fi
}

run_doctor() {
  if [[ -f "${SCRIPT_DIR}/doctor.sh" ]]; then
    echo -e "${CYAN}Run doctor.sh now? (Y/n)${NC}"
    read -r RUN_DOCTOR
    RUN_DOCTOR="${RUN_DOCTOR:-Y}"

    if [[ "${RUN_DOCTOR}" =~ ^[Yy]$ ]]; then
      "${SCRIPT_DIR}/doctor.sh" || true
      echo ""
    fi
  fi
}

print_summary() {
  echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
  echo -e "${CYAN}║                      Setup completed                      ║${NC}"
  echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}"
  echo ""
  echo "Next steps:"
  echo "  1. Review ${ENV_FILE}"
  echo "  2. If a project env exists, activate it: source ${VENV_DIR:-.venv}/bin/activate"
  echo "  3. Run Claude and Codex once for login if installed"
  echo "  4. Verify the environment with ./scripts/doctor.sh"
  echo "  5. Continue with stack dispatcher alignment"
  echo ""
}

main() {
  banner
  check_wsl
  check_python
  ensure_input_exists

  run_validation
  resolve_if_needed
  load_environment_exports
  resolve_stack_install_script

  maybe_install_wsl_base
  maybe_check_docker
  maybe_install_vscode_extensions
  maybe_install_cli_tools
  maybe_setup_local_ai
  maybe_create_project_env
  run_doctor

  print_summary
}

main "$@"