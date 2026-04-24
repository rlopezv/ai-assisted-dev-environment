#!/usr/bin/env bash
#
# install-java-base.sh
#
# Installer de stack para proyectos Java (placeholder).
#
# Estado:
# - soporte parcial (validación básica)
# - instalación completa pendiente
#
# Responsabilidades actuales:
# - detectar si Java está disponible
# - informar sobre herramientas recomendadas
#
# Futuro:
# - integración con sdkman / jenv
# - soporte para Maven / Gradle
#

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

JAVA_BIN="${JAVA_BIN:-java}"

print_info "Verificando runtime Java..."

if command -v "${JAVA_BIN}" >/dev/null 2>&1; then
  print_ok "Java disponible: $(${JAVA_BIN} -version 2>&1 | head -n 1)"
else
  print_warn "Java no está instalado"

  print_info "Recomendación:"
  echo "  Instalar mediante sdkman:"
  echo "    curl -s \"https://get.sdkman.io\" | bash"
  echo "    sdk install java 21-tem"
fi

# Build tools (placeholder)
if command -v mvn >/dev/null 2>&1; then
  print_ok "Maven disponible"
else
  print_warn "Maven no detectado"
fi

if command -v gradle >/dev/null 2>&1; then
  print_ok "Gradle disponible"
else
  print_warn "Gradle no detectado"
fi

print_warn "Java stack installer en estado parcial (sin instalación automática aún)"