#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

if command -v codex >/dev/null 2>&1; then
  print_ok "Codex CLI ya está instalado"
  codex --version || true
  exit 0
fi

if ! command -v npm >/dev/null 2>&1; then
  print_err "npm no está instalado"
  print_warn "Instala Node.js antes de instalar Codex CLI"
  exit 1
fi

print_info "Instalando Codex CLI..."
npm install -g @openai/codex

if command -v codex >/dev/null 2>&1; then
  print_ok "Codex CLI instalado"
else
  print_err "Codex CLI no disponible tras la instalación"
  exit 1
fi