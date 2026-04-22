#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

PACKAGES="${APT_PACKAGES:-python3 python3-pip python3-venv git curl unzip p7zip-full unrar tesseract-ocr jq tree}"

if ! grep -qi microsoft /proc/version 2>/dev/null && [[ -z "${WSL_DISTRO_NAME:-}" ]]; then
  print_err "Este script debe ejecutarse dentro de WSL"
  exit 1
fi

print_info "Instalando dependencias base en WSL..."
print_info "Paquetes: ${PACKAGES}"

sudo apt update
sudo apt install -y ${PACKAGES}

print_ok "Dependencias base instaladas"

print_info "Versiones detectadas:"
python3 --version || true
git --version || true
tesseract --version | head -n 1 || true