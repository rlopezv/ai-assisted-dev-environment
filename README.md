# ai-assisted-dev-environments

Repositorio para definir y componer entornos de trabajo AI Assisted a partir de cinco capas:

- `profiles/` — cómo trabajan los asistentes según el rol
- `contexts/` — qué sistema o proyecto se está construyendo
- `environments/` — dónde corre el entorno y con qué runtime
- `stacks/` — overlays técnicos reutilizables
- `policies/` — restricciones transversales

La composición final se declara en `compositions/*.yaml` y puede generar artefactos como:

- `.vscode/settings.json`
- `.vscode/extensions.json`
- `.github/copilot-instructions.md`
- `.claude/CLAUDE.md`
- `.codex/config.toml`

---

## Estructura

```text
profiles/
contexts/
environments/
stacks/
policies/
compositions/
templates/
scripts/
schema/
legacy-toolkit/
````

---

## Modelo de composición

Una composición (`composition.yaml`) define un entorno completo combinando:

* `profile`
* `context`
* `environment`
* `stack`
* `policy`
* `overrides` (opcional)

Ejemplo:

```yaml
id: document-intelligence-local

profile: custom-document-intelligence-engineer
context: local-document-intelligence
environment: local-dev-wsl-ollama-docker
stack: python
policy: local-first

overrides:
  runtime:
    local_ai:
      model: qwen2.5:7b

outputs:
  - .vscode/settings.json
  - .vscode/extensions.json
  - .github/copilot-instructions.md
  - .claude/CLAUDE.md
  - .codex/config.toml
```

---

## Flujo de trabajo

El sistema tiene dos pipelines diferenciados:

### 1. Setup del entorno (runtime)

```text
composition.yaml
        ↓
resolve_composition.py
        ↓
resolved-environment.yaml
        ↓
setup.sh
```

Este flujo se encarga de:

* instalar dependencias del sistema
* configurar Docker
* levantar Ollama
* preparar entorno Python
* validar el entorno (`doctor.sh`)

---

### 2. Generación de artefactos (tooling)

```text
composition.yaml
        ↓
generate.py
        ↓
.vscode/
.claude/
.codex/
.github/
```

Este flujo se encarga de:

* configuración de VS Code
* instrucciones para Copilot
* configuración de Claude
* configuración de Codex

---

## ⚠️ Limitación actual — Stack efectivo

Aunque el modelo soporta múltiples stacks (`stacks/`), en la práctica actual:

> **el sistema está optimizado y validado únicamente para Python**

Esto implica que:

✔ Funciona correctamente para:
- proyectos Python
- tooling basado en Python (scripts, generators)
- entornos con `.venv`
- integración con librerías como `jinja2`, `pyyaml`

⚠️ Limitaciones actuales:

- `setup.sh` asume flujo Python (virtualenv, pip, etc.)
- `generate.py` y scripts auxiliares están escritos en Python
- no existe todavía soporte real para:
  - Node.js / TypeScript
  - Go
  - Java / Kotlin
  - .NET
  - Rust

- los `stacks/` definidos son conceptuales, pero no están completamente implementados a nivel de setup

---

## 🎯 Decisión actual

Esta restricción es **intencional y controlada**:

> se prioriza estabilidad del modelo sobre generalización prematura

---

## 🚀 Evolución prevista

El soporte multi-stack se abordará en fases posteriores:

### Fase 1 (actual)
- Python como stack base único
- validar arquitectura completa del sistema

### Fase 2
- desacoplar `setup.sh` por stack
- introducir `install-node-base.sh`, `install-go-base.sh`, etc.

### Fase 3
- selección de runtime por stack desde `composition.yaml`
- soporte real multi-stack

---

## 📌 Recomendación

Hasta que el soporte multi-stack esté implementado:

> usar siempre `stack: python` en `composition.yaml`

---



## ⚠️ Limitación actual (importante)

El fichero generado por:

```bash
scripts/resolve_composition.py
```

produce un:

```text
resolved-environment.yaml
```

Este fichero:

✔ Incluye:

* environment
* stack
* policy
* overrides
* metadata (`_composition`, `_profile`, `_context`)

❌ NO incluye:

* profile completo
* context completo
* configuración rica de agentes
* tareas
* metadata de generación

---

### Implicación

Aunque `generate.py` puede aceptar un `resolved-environment.yaml`, este:

> **no contiene suficiente información para generar todos los artefactos correctamente**

Especialmente para:

* `.claude/CLAUDE.md`
* `.codex/config.toml`
* `.github/copilot-instructions.md`

---

## Recomendación de uso

### Para setup del entorno

Usar `resolved-environment.yaml`:

```bash
./scripts/setup.sh compositions/examples/document-intelligence-local.yaml
```

(o internamente se resolverá automáticamente)

---

### Para generación de artefactos

Usar siempre `composition.yaml`:

```bash
python3 scripts/generate.py \
  --repo-root . \
  --composition compositions/examples/document-intelligence-local.yaml \
  --output-dir generated/document-intelligence-local
```

---

## Futuras mejoras posibles

Para eliminar esta limitación hay dos opciones:

### Opción A — Modelo completo resuelto

Hacer que `resolve_composition.py` genere un modelo completo incluyendo:

* profile
* context
* environment
* stack
* policy

→ permitiría usar un único fichero para setup y generate

---

### Opción B — Separación explícita de modelos

Mantener dos resolvers:

* `resolve_environment.py` → runtime
* `resolve_model.py` → generación

→ separación más clara entre:

* entorno de ejecución
* modelo de asistentes

---

## Primer caso real

La composición de referencia para el piloto actual está en:

```text
compositions/examples/document-intelligence-local.yaml
```

Combina:

* `profile`: `custom-document-intelligence-engineer`
* `context`: `local-document-intelligence`
* `environment`: `local-dev-wsl-ollama-docker`
* `stack`: `python`
* `policy`: `local-first`

---

## Estado actual

Esta iteración ya permite:

* definir entornos declarativos
* resolver configuraciones reproducibles
* automatizar setup en WSL + Docker + Ollama
* generar configuración de tooling AI Assisted

La configuración previa se conserva en `legacy-toolkit/` para facilitar migración incremental.

