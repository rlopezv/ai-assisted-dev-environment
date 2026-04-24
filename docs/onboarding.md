# Onboarding — AI Assisted Dev Environment

Este documento describe el proceso para definir un nuevo entorno de desarrollo utilizando `ai-assisted-dev-environment`.

El objetivo del onboarding es capturar la información mínima necesaria para generar una `composition.yaml` válida que permita:

- configurar el entorno de desarrollo
- generar tooling (IDE + agentes IA)
- establecer una base coherente para el proyecto

---

## 🧠 Principio clave

El sistema:

- genera **entorno y tooling**
- NO genera **implementación del proyecto**

El código de negocio, arquitectura y dominio pertenecen al proyecto.

---

## 🧩 Proceso de onboarding

El onboarding se basa en una serie de preguntas estructuradas.

Cada respuesta define una parte del entorno final.

---

## 1. Identificación del proyecto

Define:

- nombre del proyecto
- descripción breve (1–2 frases)
- tipo de proyecto:

```text
A) API backend
B) Motor LLM
C) API + motor LLM
D) Plataforma de datos / documental
```

---

## 2. Stack técnico

Define:

* lenguaje principal
* framework (ej: FastAPI, Node, Spring)
* modelo de ejecución (async / sync)
* herramientas de validación o typing (ej: pydantic, zod)

---

## 3. Estrategia de LLM

Define si el sistema usa modelos de lenguaje.

Si aplica:

* modo de ejecución:

```text
A) Local (ej: Ollama)
B) Híbrido (local + cloud)
C) Cloud
```

* si se requiere funcionamiento offline

⚠️ Importante:

Esto aplica al **runtime del proyecto**, no necesariamente a las herramientas de desarrollo.

---

## 4. Función del sistema

Describe qué hace el sistema en términos de:

* **Entradas**

  * documentos, APIs, datos, etc.

* **Procesamiento**

  * extracción, clasificación, transformación, etc.

* **Salidas**

  * datos estructurados, APIs, informes, etc.

Se recomienda una descripción breve y estructurada.

---

## 5. Alcance del generador

Define qué esperas que genere el sistema.

El modelo recomendado incluye:

* infraestructura de desarrollo
* tooling base por stack
* configuración de IDE (VS Code)
* configuración de agentes IA

Confirmar explícitamente:

```text
El sistema NO debe generar lógica de negocio
```

---

## 6. Modelo de documentación

Define cómo está estructurado el proyecto.

Diferenciar:

### Documentación de proyecto

Ejemplos:

```text
docs/
src/
specs/
```

* define arquitectura, dominio y comportamiento
* es fuente de verdad
* no se genera ni se sobrescribe

---

### Documentación de entorno

Ejemplos:

```text
.github/
.claude/
.codex/
.vscode/
```

* generada por el sistema
* describe tooling y agentes
* puede regenerarse

---

## 📄 Resultado del onboarding

El resultado del proceso es una `composition.yaml`.

Ejemplo:

```yaml
id: example-project
display_name: Example Project

profile: backend-engineer
context: example-context
environment: local-dev-wsl-ollama-docker
stack: python
policy: local-first

outputs:
  - .vscode/settings.json
  - .vscode/extensions.json
  - .github/copilot-instructions.md
  - .claude/CLAUDE.md
  - .codex/config.toml
```

---

## ⚙️ Uso posterior

### Setup del entorno

```bash
./scripts/setup.sh compositions/<your-composition>.yaml
```

---

### Generación de tooling

```bash
python3 scripts/generate.py \
  --repo-root . \
  --composition compositions/<your-composition>.yaml \
  --output-dir generated/<your-project>
```

---

## 🧠 Relación con el sistema

Este proceso de onboarding:

* implementa el modelo definido en `docs/system-contract.md`
* produce composiciones alineadas con los ADRs (`docs/decisions/`)
* sirve como interfaz de entrada al sistema

---

## 🔮 Evolución

Posibles mejoras:

* onboarding automatizado como CLI interactivo
* validación automática contra schemas
* generación guiada de contextos
* integración con plantillas de proyecto
