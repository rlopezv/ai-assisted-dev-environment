# System Contract — AI Assisted Dev Environment

## Estado
Activo

---

## Propósito

`ai-assisted-dev-environment` es un sistema para definir, validar y generar entornos de desarrollo asistidos por IA de forma declarativa.

Su objetivo es reducir la fricción al iniciar proyectos reales proporcionando:

- infraestructura de desarrollo coherente
- configuración de herramientas de desarrollo
- configuración de agentes IA
- una base reproducible y reutilizable por stack

El sistema está diseñado para trabajar tanto en proyectos nuevos como en proyectos existentes.

---

## No es

Este sistema no es:

- un generador de aplicaciones completas
- un framework de desarrollo de negocio
- un sustituto del diseño de arquitectura del proyecto
- un generador de código de dominio

La implementación funcional del proyecto pertenece exclusivamente al proyecto.

---

## Modelo conceptual

El sistema se basa en un modelo declarativo por capas:

- **compositions** → describen el caso de uso concreto
- **stacks** → definen capacidades técnicas
- **environments** → definen runtime de ejecución
- **profiles** → definen el rol del desarrollador
- **contexts** → describen el proyecto
- **policies** → definen restricciones y reglas

### Flujo de ejecución

```text
composition.yaml
  → validate.py
  → resolve_composition.py
  → resolved-environment.yaml
  → setup.sh
  → generate.py
```

### Responsabilidades

* **validate.py** → validación estructural
* **resolve_composition.py** → resolución declarativa
* **setup.sh** → provisión de entorno
* **generate.py** → generación de artefactos

---

## Alcance de generación

El sistema genera una base operativa para comenzar a desarrollar.

### 1. Infraestructura de desarrollo

* runtime local (WSL/Linux)
* Docker
* servicios locales (ej: Ollama)
* configuración de entorno
* flujo de validación (`doctor.sh`)

---

### 2. Tooling de desarrollo

* dependencias base por stack
* configuración de linters, typing y testing
* configuración de entorno de desarrollo

Ejemplos:

* `requirements-dev.txt`
* configuración de Ruff, Pytest, etc.

---

### 3. Configuración de IDE

* `.vscode/settings.json`
* `.vscode/extensions.json`

Incluye:

* extensiones por stack
* recomendaciones de entorno (ej: Remote WSL)

---

### 4. Configuración de agentes IA

* `.github/copilot-instructions.md`
* `.claude/CLAUDE.md`
* `.codex/config.toml`

Estas configuraciones adaptan el comportamiento de los agentes al:

* stack
* contexto del proyecto
* políticas definidas

---

## Fuera de alcance

El sistema no genera:

* lógica de negocio
* código de aplicación específico
* arquitectura del dominio
* estructura completa del proyecto
* decisiones funcionales del sistema

El proyecto es responsable de extender y adaptar la base generada.

---

## Separación de responsabilidades

El sistema distingue claramente dos tipos de documentación:

### Documentación de proyecto (source of truth)

Ubicada típicamente en:

```text
docs/
```

Incluye:

* negocio (PRD)
* arquitectura
* datos
* prompts
* QA / evaluación

Características:

* define el comportamiento del sistema
* guía el desarrollo
* no es generada por el sistema
* no debe ser sobrescrita

---

### Documentación de entorno de desarrollo

Ejemplos:

* `.github/copilot-instructions.md`
* `.claude/CLAUDE.md`
* `.codex/config.toml`
* documentación de setup

Características:

* generada por el sistema
* describe herramientas y uso
* puede regenerarse
* no forma parte del dominio del proyecto

---

## Modelo de arquetipos

El sistema evoluciona hacia un modelo basado en arquetipos reutilizables.

Un arquetipo representa una combinación de:

* tipo de proyecto (ej: API + LLM)
* stack técnico
* entorno de ejecución
* tooling de desarrollo
* configuración de agentes IA
* políticas

Las **compositions** actúan como instancias concretas de estos arquetipos.

---

## Principios de diseño

El sistema sigue los siguientes principios:

* **declarativo sobre imperativo**
* **separación de responsabilidades**
* **no invasivo sobre proyectos existentes**
* **reutilización por stack**
* **configuración explícita**
* **evolución progresiva multi-stack**

---

## Justificación

Este diseño permite:

* reducir la fricción al iniciar proyectos
* reutilizar configuraciones validadas
* evitar generación excesivamente específica
* trabajar sobre proyectos existentes sin sobrescribirlos
* escalar a múltiples stacks sin rehacer el sistema
* separar claramente entorno y producto

---

## Estado actual del sistema

* validación → implementada
* resolución → estable
* setup → alineado con resolved-environment
* dispatcher multi-stack → operativo
* generación de artefactos → funcional

---

## Ejemplo de uso

Caso: proyecto de inteligencia documental local (`mag-intel-local`)

Características:

* API FastAPI
* procesamiento de documentos
* uso de LLM local (Ollama)
* entorno WSL + Docker

El sistema proporciona:

* entorno reproducible
* tooling base Python
* configuración de agentes IA
* integración con runtime local

El proyecto aporta:

* lógica de negocio
* arquitectura de procesamiento
* prompts y modelos de extracción
* decisiones funcionales

---

## Futuro

Líneas de evolución:

* formalización de taxonomía de arquetipos
* agrupación de outputs por tipo (infraestructura, tooling, agentes)
* mejora de templates reutilizables por stack
* integración más profunda con contextos de proyecto
* validación avanzada de outputs generados
