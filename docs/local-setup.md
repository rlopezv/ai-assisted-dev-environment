Aquí tienes el documento completo actualizado, integrando la capa de **setup real en WSL + Docker + resolución de errores** y alineado con lo que has validado en tu entorno.

---

# 📄 Documento actualizado: `local-setup.md`

---

# Configuración de modelos locales con Ollama

Guía para usar Claude Code, Codex CLI y Copilot Chat con modelos locales cuando:

* El código contiene datos sensibles que no pueden salir de la máquina
* Se trabaja sin conexión a internet (air-gapped)
* Se quiere eliminar costes de API en tareas repetitivas

---

# 🔧 0. Configuración base en WSL (recomendado)

Antes de instalar modelos o herramientas, es necesario preparar correctamente el entorno Linux en WSL.

---

## 0.1 Requisitos en Windows

* WSL2 habilitado
* Docker Desktop instalado
* VS Code instalado
* Integración WSL activada en Docker Desktop

En Docker Desktop:

```text
Settings → Resources → WSL Integration → activar distro Ubuntu
```

---

## 0.2 Preparar sistema base en WSL

```bash
sudo apt update

sudo apt install -y \
  python3 \
  python3-pip \
  python3-venv \
  git \
  curl \
  unzip \
  p7zip-full \
  unrar \
  tesseract-ocr \
  jq \
  tree
```

### ⚠️ Error frecuente: ensurepip

Si aparece:

```text
The virtual environment was not created successfully because ensurepip is not available
```

Solución:

```bash
sudo apt install python3.10-venv
```

---

## 0.3 Verificar entorno base

```bash
python3 --version
git --version
tesseract --version
7z
unrar
```

---

## 0.4 Configurar Docker en WSL

```bash
docker info
```

### ⚠️ Error frecuente

```text
permission denied while trying to connect to the docker API
```

### Solución

```bash
sudo usermod -aG docker $USER
```

Luego reiniciar WSL desde Windows:

```powershell
wsl --shutdown
```

Reabrir WSL y comprobar:

```bash
docker info
```

---

## 0.5 Ejecutar Ollama en Docker (recomendado)

En lugar de instalar Ollama directamente en WSL, se recomienda aislarlo en Docker:

```bash
docker run -d \
  --name ollama \
  -p 11434:11434 \
  -v ollama-data:/root/.ollama \
  --restart unless-stopped \
  ollama/ollama:latest
```

Verificar:

```bash
curl http://localhost:11434/api/tags
```

---

## 0.6 Descargar modelos en contenedor

```bash
docker exec -it ollama ollama pull qwen2.5:7b
```

Verificar:

```bash
curl http://localhost:11434/api/tags
```

---

# Requisitos de hardware

| VRAM disponible | Modelos recomendados    | Velocidad aprox. |
| --------------- | ----------------------- | ---------------- |
| **8 GB**        | Qwen 2.5 7B, Mistral 7B | ~60-80 tok/s     |
| **16 GB**       | Qwen 14B, GLM-4.7-Flash | ~30 tok/s        |
| **24 GB**       | DeepSeek Coder 33B      | ~20 tok/s        |

---

# 1. Modelos recomendados

Para GPUs de 8GB (ej. 3060 Ti):

```bash
# Modelo recomendado (equilibrio)
docker exec -it ollama ollama pull qwen2.5:7b

# Alternativa rápida
docker exec -it ollama ollama pull mistral:7b

# Alternativa para outputs estructurados
docker exec -it ollama ollama pull phi3:medium
```

---

# 2. Claude Code con modelo local

```bash
export ANTHROPIC_BASE_URL="http://localhost:11434"
export ANTHROPIC_AUTH_TOKEN="ollama"
export ANTHROPIC_API_KEY=""
export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

claude --model qwen2.5:7b
```

Persistente en `.bashrc`:

```bash
export ANTHROPIC_BASE_URL="http://localhost:11434"
export ANTHROPIC_AUTH_TOKEN="ollama"
export ANTHROPIC_API_KEY=""
```

Verificar:

```bash
claude --model qwen2.5:7b "¿qué modelo estás usando?"
```

---

# 3. Codex CLI con modelo local

```bash
codex --profile local
```

Modo offline:

```bash
CODEX_OFFLINE=true codex --profile local
```

---

# 4. Copilot Chat con modelo local (VS Code)

1. Abrir Copilot Chat
2. ⚙️ → Add Models → Ollama
3. Seleccionar modelo

---

# 5. CLI tools

## Claude CLI

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

## Codex CLI

```bash
npm install -g @openai/codex
```

---

# 6. Entorno virtual Python

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
```

---

# 7. Validación del entorno

Ejecutar:

```bash
./scripts/doctor.sh
```

Resultado esperado:

```text
✅ Docker daemon reachable
✅ Ollama endpoint reachable
✅ Required Ollama model available
✅ Claude CLI available
✅ Codex CLI available
```

---

# Benchmarks de calidad orientativos

| Tarea             | Local 7B | Cloud | Diferencia |
| ----------------- | -------- | ----- | ---------- |
| Autocompletado    | ✅        | ✅     | leve       |
| Refactor simple   | ✅        | ✅     | leve       |
| Refactor complejo | ⚠️       | ✅     | notable    |
| Arquitectura      | ❌        | ✅     | grande     |

---

# Troubleshooting

## Ollama no responde

```bash
docker ps
docker logs ollama
```

---

## Ollama no usa GPU

```bash
ollama ps
nvidia-smi
```

---

## Claude no usa modelo local

```bash
echo $ANTHROPIC_BASE_URL
```

Debe ser:

```text
http://localhost:11434
```

---

## Codex falla

Verificar:

```toml
wire_api = "responses"
```

---

# 🧠 Nota de arquitectura (importante)

Este setup sigue este modelo:

```text
WSL (desarrollo)
├── Python project
├── Claude CLI
├── Codex CLI
└── Docker
    └── Ollama (LLM local)
```

---

# 🎯 Conclusión

* WSL = entorno de desarrollo
* Docker = runtime de modelos
* Ollama = servicio local LLM
* Claude/Codex = orquestadores
