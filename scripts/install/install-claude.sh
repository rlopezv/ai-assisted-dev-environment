#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

if command -v claude >/dev/null 2>&1; then
  print_ok "Claude CLI ya está instalado"
  claude --version || true
  exit 0
fi

print_info "Instalando Claude CLI..."
curl -fsSL https://claude.ai/install.sh | bash

if command -v claude >/dev/null 2>&1; then
  print_ok "Claude CLI instalado"
else
  print_err "Claude CLI no disponible tras la instalación"
  print_warn "Abre una nueva shell o recarga ~/.bashrc"
  exit 1
fi