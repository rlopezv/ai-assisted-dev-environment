#!/usr/bin/env bash
#
# install-node-base.sh
#
# Installer de stack para proyectos TypeScript / Node.js.
#
# Responsabilidades:
# - verificar disponibilidad de Node.js y npm
# - informar del gestor de versiones recomendado
# - validar que el runtime Node está disponible para el proyecto
#
# Variables soportadas:
# - NODE_BIN: binario Node.js a usar. Default: node
# - NPM_BIN: binario npm a usar. Default: npm
#
# Uso directo:
#   ./scripts/install/install-node-base.sh
#
# Uso desde setup.sh:
#   Se invoca mediante STACK_INSTALL_SCRIPT cuando:
#   setup.backend=node
#   setup.install_script=install-node-base.sh
#

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

NODE_BIN="${NODE_BIN:-node}"
NPM_BIN="${NPM_BIN:-npm}"

print_info "Verificando runtime Node.js..."

if ! command -v "${NODE_BIN}" >/dev/null 2>&1; then
  print_err "No se encontró ${NODE_BIN}"
  print_warn "Instala Node.js en WSL. Recomendado: nvm con Node 20 LTS"
  print_warn "Ejemplo:"
  print_warn "  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash"
  print_warn "  nvm install 20"
  print_warn "  nvm use 20"
  exit 1
fi

if ! command -v "${NPM_BIN}" >/dev/null 2>&1; then
  print_err "No se encontró ${NPM_BIN}"
  print_warn "npm debería venir incluido con Node.js"
  exit 1
fi

print_ok "Node.js disponible: $(${NODE_BIN} --version)"
print_ok "npm disponible: $(${NPM_BIN} --version)"

if command -v nvm >/dev/null 2>&1; then
  print_ok "nvm disponible"
else
  print_warn "nvm no detectado; recomendado para gestionar versiones de Node en WSL"
fi

if [[ -f "package.json" ]]; then
  print_ok "package.json encontrado"

  echo -e "${CYAN:-}¿Ejecutar npm install? (y/N)${NC:-}"
  read -r RUN_NPM_INSTALL

  if [[ "${RUN_NPM_INSTALL}" =~ ^[Yy]$ ]]; then
    print_info "Ejecutando npm install..."
    "${NPM_BIN}" install
    print_ok "Dependencias instaladas"
  else
    print_info "npm install omitido"
  fi
else
  print_warn "No se encontró package.json en el directorio actual"
  print_info "Runtime Node validado, pero no se instalaron dependencias de proyecto"
fi