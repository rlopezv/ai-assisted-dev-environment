#!/usr/bin/env bash
# switch-model.sh — Cambiar entre modelos cloud y locales
#
# Uso:
#   ./scripts/switch-model.sh local        → activar modelos locales (Ollama)
#   ./scripts/switch-model.sh cloud        → volver a modelos cloud
#   ./scripts/switch-model.sh status       → ver configuración actual
#   ./scripts/switch-model.sh local qwen3:7b  → local con modelo específico

set -e

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'
print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }

ENV_FILE="${HOME}/.ai-dev-toolkit-env"
MODE=${1:-status}
LOCAL_MODEL=${2:-"qwen3:14b"}

# ── STATUS ───────────────────────────────────────────────────────────────────

show_status() {
  echo ""
  echo -e "${CYAN}Estado actual de configuración AI:${NC}"
  echo ""

  # Claude Code
  if [ -n "$ANTHROPIC_BASE_URL" ] && [[ "$ANTHROPIC_BASE_URL" == *"localhost"* ]]; then
    echo -e "  Claude Code:  ${YELLOW}LOCAL${NC} ($ANTHROPIC_BASE_URL)"
  elif [ -n "$ANTHROPIC_API_KEY" ]; then
    echo -e "  Claude Code:  ${GREEN}CLOUD${NC} (Anthropic API)"
  else
    echo -e "  Claude Code:  ${YELLOW}No configurado${NC}"
  fi

  # Codex CLI
  if [ -f "$HOME/.codex/config.toml" ]; then
    CURRENT_PROFILE=$(grep -E "^model_provider\s*=" "$HOME/.codex/config.toml" 2>/dev/null | head -1 | cut -d'"' -f2 || echo "openai")
    if [[ "$CURRENT_PROFILE" == "ollama" ]]; then
      echo -e "  Codex CLI:    ${YELLOW}LOCAL${NC} (Ollama)"
    else
      echo -e "  Codex CLI:    ${GREEN}CLOUD${NC} (OpenAI)"
    fi
  else
    echo -e "  Codex CLI:    ${YELLOW}No configurado${NC}"
  fi

  # Ollama
  if command -v ollama &>/dev/null && ollama list &>/dev/null 2>&1; then
    MODEL_COUNT=$(ollama list 2>/dev/null | tail -n +2 | wc -l | tr -d ' ')
    echo -e "  Ollama:       ${GREEN}Activo${NC} ($MODEL_COUNT modelos instalados)"
    ollama list 2>/dev/null | tail -n +2 | awk '{print "    · "$1}' || true
  else
    echo -e "  Ollama:       ${YELLOW}No disponible${NC}"
  fi

  echo ""
}

# ── LOCAL ────────────────────────────────────────────────────────────────────

activate_local() {
  echo ""
  print_info "Activando modelos locales (Ollama)..."
  echo ""

  # Verificar Ollama
  if ! command -v ollama &>/dev/null; then
    echo "Error: Ollama no está instalado. Ver docs/local-setup.md"
    exit 1
  fi

  if ! ollama list &>/dev/null 2>&1; then
    print_warn "Ollama no está corriendo. Iniciando..."
    ollama serve &>/dev/null &
    sleep 2
  fi

  # Verificar modelo
  if ! ollama list 2>/dev/null | grep -q "${LOCAL_MODEL%%:*}"; then
    print_warn "Modelo $LOCAL_MODEL no encontrado. Descargando..."
    ollama pull "$LOCAL_MODEL"
  fi

  # Escribir configuración en fichero de entorno
  cat > "$ENV_FILE" << EOF
# AI Dev Toolkit — configuración local
# Generado por switch-model.sh $(date)
# Activar con: source $ENV_FILE

# Claude Code → Ollama local
export ANTHROPIC_BASE_URL="http://localhost:11434"
export ANTHROPIC_AUTH_TOKEN="ollama"
export ANTHROPIC_API_KEY=""
export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

# Indicador del modelo activo
export AI_DEV_TOOLKIT_MODE="local"
export AI_DEV_TOOLKIT_MODEL="$LOCAL_MODEL"
EOF

  # Aplicar al shell actual
  source "$ENV_FILE"

  print_ok "Claude Code → Ollama ($LOCAL_MODEL)"
  print_info "Para Codex CLI usa: codex --profile local"
  print_info "Para Copilot Chat: seleccionar modelo Ollama en el panel de VS Code"
  echo ""
  print_warn "Para persistir en nuevas terminales, añadir a ~/.bashrc o ~/.zshrc:"
  echo "  source $ENV_FILE"
  echo ""
}

# ── CLOUD ────────────────────────────────────────────────────────────────────

activate_cloud() {
  echo ""
  print_info "Volviendo a modelos cloud..."
  echo ""

  cat > "$ENV_FILE" << EOF
# AI Dev Toolkit — configuración cloud
# Generado por switch-model.sh $(date)

# Claude Code → Anthropic API
unset ANTHROPIC_BASE_URL
unset ANTHROPIC_AUTH_TOKEN
# ANTHROPIC_API_KEY debe estar en tu ~/.bashrc o ~/.zshrc

export AI_DEV_TOOLKIT_MODE="cloud"
EOF

  source "$ENV_FILE"

  print_ok "Claude Code → Anthropic API cloud"
  print_info "Para Codex CLI usa: codex (perfil por defecto GPT-5.4)"
  print_info "Para Copilot Chat: seleccionar modelo cloud en VS Code"
  echo ""
}

# ── MAIN ─────────────────────────────────────────────────────────────────────

case "$MODE" in
  local)   activate_local ;;
  cloud)   activate_cloud ;;
  status)  show_status ;;
  *)
    echo "Uso: $0 [local|cloud|status] [nombre-modelo]"
    echo ""
    echo "  local            → activar Ollama con modelo por defecto (qwen3:14b)"
    echo "  local qwen3:7b   → activar Ollama con modelo específico"
    echo "  cloud            → volver a APIs cloud"
    echo "  status           → ver configuración actual"
    exit 1
    ;;
esac
