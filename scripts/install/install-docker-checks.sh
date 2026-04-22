#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

if ! command -v docker >/dev/null 2>&1; then
  print_err "Docker CLI no está disponible en WSL"
  print_warn "Instala Docker Desktop y activa la integración WSL para esta distro"
  exit 1
fi

print_ok "Docker CLI disponible"

if docker info >/dev/null 2>&1; then
  print_ok "Docker daemon accesible"
  exit 0
fi

print_warn "Docker está instalado pero no es accesible"

SOCK_INFO="$(ls -l /var/run/docker.sock 2>/dev/null || true)"
if [[ -n "${SOCK_INFO}" ]]; then
  print_info "docker.sock: ${SOCK_INFO}"
fi

if getent group docker >/dev/null 2>&1; then
  if id -nG "$USER" | grep -qw docker; then
    print_warn "Tu usuario ya pertenece al grupo docker. Puede ser necesario reiniciar WSL"
  else
    print_warn "Añadiendo usuario actual al grupo docker..."
    sudo usermod -aG docker "$USER"
    print_warn "Ejecuta 'wsl --shutdown' desde Windows y vuelve a abrir la sesión"
  fi
else
  print_warn "El grupo docker no existe. Creándolo..."
  sudo groupadd docker || true
  sudo usermod -aG docker "$USER"
  print_warn "Ejecuta 'wsl --shutdown' desde Windows y vuelve a abrir la sesión"
fi

print_err "Docker no está listo todavía"
exit 1