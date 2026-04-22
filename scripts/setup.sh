#!/usr/bin/env bash
# setup.sh — Bootstrap del entorno AI Assisted en WSL usando environment.yaml o composition.yaml
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
INSTALL_DIR="${SCRIPT_DIR}/install"

DEFAULT_INPUT="${REPO_ROOT}/environments/local-dev-wsl-ollama-docker/environment.yaml"
INPUT_FILE="${1:-${DEFAULT_INPUT}}"
RESOLVED_ENV_FILE="${REPO_ROOT}/.generated/resolved-environment.yaml"

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║     AI Assisted Dev Environments — Setup            ║${NC}"
echo -e "${CYAN}║     WSL · Docker · Ollama · Claude · Codex          ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""

if ! command -v python3 >/dev/null 2>&1; then
  print_err "python3 es necesario para leer YAML"
  exit 1
fi

if ! grep -qi microsoft /proc/version 2>/dev/null && [[ -z "${WSL_DISTRO_NAME:-}" ]]; then
  print_err "Este setup está pensado para ejecutarse dentro de WSL"
  exit 1
fi

if [ ! -f "${INPUT_FILE}" ]; then
  print_err "No se encontró el fichero de entrada: ${INPUT_FILE}"
  exit 1
fi

case "${INPUT_FILE}" in
  *.yaml|*.yml) ;;
  *)
    print_err "El fichero de entrada debe ser YAML"
    exit 1
    ;;
esac

if [[ "${INPUT_FILE}" == *"/compositions/"* ]] || [[ "$(basename "${INPUT_FILE}")" == *composition*.yaml ]]; then
  print_info "Resolviendo composition.yaml..."
  mkdir -p "${REPO_ROOT}/.generated"
  python3 "${SCRIPT_DIR}/resolve_composition.py" \
    --repo-root "${REPO_ROOT}" \
    --composition "${INPUT_FILE}" \
    --output "${RESOLVED_ENV_FILE}" >/dev/null
  ENV_FILE="${RESOLVED_ENV_FILE}"
  print_ok "Composition resuelta en ${ENV_FILE}"
else
  ENV_FILE="${INPUT_FILE}"
fi

eval "$("${SCRIPT_DIR}/read_environment.py" --file "${ENV_FILE}" --export)"

print_ok "Environment cargado: ${ENV_ID}"
print_info "Nombre: ${ENV_DISPLAY_NAME}"
print_info "Python requerido: ${PYTHON_VERSION}"
print_info "Ollama model por defecto: ${OLLAMA_MODEL}"
print_info "Ollama endpoint: ${OLLAMA_ENDPOINT}"
print_info "Workspace recomendado: ${WORKSPACE_LOCATION}"
echo ""

echo -e "${CYAN}¿Cuál es el stack principal del proyecto?${NC}"
echo ""
echo "  1) Python"
echo "  2) TypeScript / JavaScript"
echo "  3) Go"
echo "  4) Java / Kotlin"
echo "  5) C# / .NET"
echo "  6) Rust"
echo "  7) DevOps / Infra"
echo "  8) Otro"
echo ""
read -r -p "Selecciona (1-8): " STACK_NUM
echo ""

case "$STACK_NUM" in
  1) STACK="python"; STACK_LABEL="Python" ;;
  2) STACK="typescript"; STACK_LABEL="TypeScript/JS" ;;
  3) STACK="go"; STACK_LABEL="Go" ;;
  4) STACK="java"; STACK_LABEL="Java/Kotlin" ;;
  5) STACK="dotnet"; STACK_LABEL="C#/.NET" ;;
  6) STACK="rust"; STACK_LABEL="Rust" ;;
  7) STACK="devops"; STACK_LABEL="DevOps/Infra" ;;
  8) STACK="other"; STACK_LABEL="Personalizado" ;;
  *) print_err "Opción no válida"; exit 1 ;;
esac

print_ok "Stack seleccionado: ${STACK_LABEL}"
echo ""

echo -e "${CYAN}¿Qué herramientas AI quieres configurar?${NC}"
echo "  (puedes seleccionar varias separadas por espacio, ej: '1 2')"
echo ""
echo "  1) GitHub Copilot"
echo "  2) Claude CLI"
echo "  3) Codex CLI"
echo "  4) Todas"
echo ""
read -r -p "Selecciona: " TOOLS_INPUT
echo ""

[[ "$TOOLS_INPUT" == *"4"* ]] && TOOLS="1 2 3" || TOOLS="$TOOLS_INPUT"
SETUP_COPILOT=false; SETUP_CLAUDE=false; SETUP_CODEX=false
[[ "$TOOLS" == *"1"* ]] && SETUP_COPILOT=true
[[ "$TOOLS" == *"2"* ]] && SETUP_CLAUDE=true
[[ "$TOOLS" == *"3"* ]] && SETUP_CODEX=true

echo -e "${CYAN}¿Instalar dependencias base de WSL definidas en environment/composition? (Y/n)${NC}"
read -r INSTALL_WSL_BASE
INSTALL_WSL_BASE="${INSTALL_WSL_BASE:-Y}"

if [[ "$INSTALL_WSL_BASE" =~ ^[Yy]$ ]]; then
  export APT_PACKAGES
  "${INSTALL_DIR}/install-wsl-base.sh"
  echo ""
fi

echo -e "${CYAN}¿Verificar Docker en WSL? (Y/n)${NC}"
read -r CHECK_DOCKER
CHECK_DOCKER="${CHECK_DOCKER:-Y}"

if [[ "$CHECK_DOCKER" =~ ^[Yy]$ ]]; then
  if ! "${INSTALL_DIR}/install-docker-checks.sh"; then
    print_warn "Docker todavía no está operativo. Corrige esto antes de seguir con Ollama."
  fi
  echo ""
fi

echo -e "${CYAN}¿Instalar extensiones de VS Code para ${STACK_LABEL}? (Y/n)${NC}"
read -r INSTALL_VSCODE
INSTALL_VSCODE="${INSTALL_VSCODE:-Y}"

if [[ "$INSTALL_VSCODE" =~ ^[Yy]$ ]]; then
  export EDITOR_EXTENSIONS
  "${INSTALL_DIR}/install-vscode-extensions.sh" "${STACK}"
  echo ""
fi

if [[ "$SETUP_COPILOT" = true ]]; then
  print_info "Copilot se configura desde VS Code con las extensiones instaladas"
  echo ""
fi

if [[ "$SETUP_CLAUDE" = true ]]; then
  echo -e "${CYAN}Configurando Claude CLI...${NC}"
  "${INSTALL_DIR}/install-claude.sh"
  echo ""
fi

if [[ "$SETUP_CODEX" = true ]]; then
  echo -e "${CYAN}Configurando Codex CLI...${NC}"
  "${INSTALL_DIR}/install-codex.sh"
  echo ""
fi

echo -e "${CYAN}¿Configurar Ollama en Docker usando environment/composition? (y/N)${NC}"
read -r USE_OLLAMA
if [[ "$USE_OLLAMA" =~ ^[Yy]$ ]]; then
  export OLLAMA_MODEL OLLAMA_PORT OLLAMA_VOLUME OLLAMA_CONTAINER OLLAMA_IMAGE OLLAMA_ENDPOINT
  "${INSTALL_DIR}/install-ollama-docker.sh"
  echo ""
fi

echo -e "${CYAN}¿Crear entorno virtual Python local (${VENV_DIR})? (y/N)${NC}"
read -r CREATE_VENV
if [[ "$CREATE_VENV" =~ ^[Yy]$ ]]; then
  export VENV_DIR
  "${INSTALL_DIR}/install-python-base.sh"
  echo ""
fi

if [[ -f "${SCRIPT_DIR}/doctor.sh" ]]; then
  echo -e "${CYAN}Ejecutando doctor.sh...${NC}"
  "${SCRIPT_DIR}/doctor.sh" || true
  echo ""
fi

echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║               Setup completado                      ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Próximos pasos:"
echo "  1. Abrir el proyecto en VS Code Remote-WSL"
echo "  2. Activar ${VENV_DIR} si existe: source ${VENV_DIR}/bin/activate"
echo "  3. Ejecutar Claude y Codex una vez para login"
echo "  4. Verificar el entorno con ./scripts/doctor.sh"
echo "  5. Empezar el proyecto real"
echo ""