#!/usr/bin/env bash
#
# install-python-base.sh
#
# Installer de stack para proyectos Python.
#
# Responsabilidades:
# - verificar disponibilidad de Python
# - crear un entorno virtual local de proyecto
# - actualizar herramientas base de packaging
#
# Variables soportadas:
# - PYTHON_BIN: binario Python a usar. Default: python3
# - VENV_DIR: directorio del entorno virtual. Default: .venv
#
# Uso directo:
#   VENV_DIR=.venv ./scripts/install/install-python-base.sh
#
# Uso desde setup.sh:
#   Se invoca mediante STACK_INSTALL_SCRIPT cuando:
#   setup.backend=python
#   setup.create_project_env=true
#

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

PYTHON_BIN="${PYTHON_BIN:-python3}"
VENV_DIR="${VENV_DIR:-.venv}"

if ! command -v "${PYTHON_BIN}" >/dev/null 2>&1; then
  print_err "No se encontró ${PYTHON_BIN}"
  exit 1
fi

print_info "Python detectado: $(${PYTHON_BIN} --version 2>&1)"
print_info "Entorno virtual objetivo: ${VENV_DIR}"

if [ -d "${VENV_DIR}" ]; then
  print_warn "El entorno virtual ya existe en ${VENV_DIR}"
  exit 0
fi

print_info "Creando entorno virtual en ${VENV_DIR}..."

if "${PYTHON_BIN}" -m venv "${VENV_DIR}"; then
  print_ok "Entorno virtual creado"
else
  print_err "No se pudo crear el entorno virtual"
  print_warn "En Ubuntu/WSL puede ser necesario instalar python3-venv o python3.10-venv"
  exit 1
fi

# shellcheck disable=SC1090
source "${VENV_DIR}/bin/activate"

python --version
pip install --upgrade pip setuptools wheel

print_ok "pip actualizado en ${VENV_DIR}"