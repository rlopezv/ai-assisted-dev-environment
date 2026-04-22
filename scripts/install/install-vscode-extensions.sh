#!/usr/bin/env bash
set -euo pipefail

STACK="${1:-python}"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'

print_ok()   { echo -e "${GREEN}✓${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC}  $1"; }
print_err()  { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}→${NC} $1"; }

if ! command -v code >/dev/null 2>&1; then
  print_warn "VS Code no está disponible en PATH"
  print_warn "Instala/abre VS Code con integración Remote-WSL"
  exit 0
fi

install_ext() {
  local ext="$1"
  code --install-extension "$ext" --force >/dev/null 2>&1 && print_ok "$ext" || print_warn "No se pudo instalar $ext"
}

print_info "Instalando extensiones base..."
install_ext GitHub.copilot
install_ext GitHub.copilot-chat
install_ext usernamehw.errorlens
install_ext eamodio.gitlens
install_ext EditorConfig.EditorConfig

if [[ -n "${EDITOR_EXTENSIONS:-}" ]]; then
  print_info "Instalando extensiones del editor definidas en environment.yaml..."
  for ext in ${EDITOR_EXTENSIONS}; do
    install_ext "${ext}"
  done
fi

print_info "Instalando extensiones del stack: ${STACK}"
case "$STACK" in
  python)
    install_ext ms-python.python
    install_ext ms-python.vscode-pylance
    install_ext charliermarsh.ruff
    install_ext ms-python.debugpy
    ;;
  typescript)
    install_ext dbaeumer.vscode-eslint
    install_ext esbenp.prettier-vscode
    install_ext vitest.explorer
    ;;
  go)
    install_ext golang.go
    ;;
  java)
    install_ext redhat.java
    install_ext vscjava.vscode-java-test
    install_ext vscjava.vscode-java-debug
    ;;
  dotnet)
    install_ext ms-dotnettools.csharp
    ;;
  rust)
    install_ext rust-lang.rust-analyzer
    ;;
  devops)
    install_ext hashicorp.terraform
    install_ext ms-kubernetes-tools.vscode-kubernetes-tools
    install_ext ms-azuretools.vscode-docker
    ;;
  *)
    print_warn "Stack sin extensiones específicas: ${STACK}"
    ;;
esac