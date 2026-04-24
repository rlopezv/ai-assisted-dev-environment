# ADR-0011 — Modelo de generación basado en arquetipos reutilizables

## Estado
Aceptado

---

## Contexto

El sistema `ai-assisted-dev-environment` ha evolucionado desde un conjunto de scripts de setup hacia un modelo declarativo completo para definir y generar entornos de desarrollo asistidos por IA.

Actualmente el sistema dispone de:

- configuración declarativa por capas (compositions, stacks, environments, profiles, contexts, policies)
- flujo validado end-to-end:
  - validate → resolve → setup → generate
- uso de `resolved-environment.yaml` como artefacto de referencia
- separación entre resolución, provisión y generación
- soporte multi-stack progresivo
- un system contract explícito (`docs/system-contract.md`)

Sin embargo, para ser realmente útil en proyectos reales, el sistema debe evolucionar desde la generación de configuraciones aisladas hacia un modelo reutilizable que permita inicializar entornos completos de forma consistente.

---

## Decisión

Se adopta un modelo basado en **arquetipos reutilizables y generación declarativa de entornos**.

Un arquetipo representa una combinación coherente de:

- tipo de proyecto
- stack técnico
- entorno de ejecución
- tooling de desarrollo
- configuración de agentes IA
- políticas

Las **compositions** actúan como instancias concretas de estos arquetipos.

La definición de una composition se realiza mediante un proceso de onboarding estructurado que captura la información necesaria del proyecto.

El sistema genera una base operativa para el desarrollo, pero no genera la implementación del dominio del proyecto.

---

## Onboarding del proyecto

La definición de una composition se realiza mediante un proceso guiado de onboarding.

Este proceso captura:

- tipo de proyecto (ej: API, LLM engine, API + LLM)
- stack técnico (framework, lenguaje, tooling)
- estrategia de LLM (local, híbrido, cloud)
- función del sistema (inputs, procesamiento, outputs)
- alcance esperado del generador
- relación con la documentación del proyecto

El resultado del onboarding es una `composition.yaml` válida alineada con el modelo del sistema.

---

## Alcance de generación

El sistema genera una base coherente para comenzar a desarrollar.

### Incluye

#### 1. Infraestructura de desarrollo

- runtime local (ej: WSL/Linux)
- Docker
- servicios locales (ej: Ollama)
- configuración de entorno
- flujo de validación (`doctor.sh`)

---

#### 2. Tooling de desarrollo

- dependencias base por stack
- linters, typing y testing
- configuración base del entorno de desarrollo

Ejemplos:

- `requirements-dev.txt`
- configuración de Ruff, Pytest, etc.

---

#### 3. Configuración de IDE

- `.vscode/settings.json`
- `.vscode/extensions.json`

Incluye:

- extensiones por stack
- recomendaciones de uso (ej: Remote WSL)

---

#### 4. Configuración de agentes IA

- `.github/copilot-instructions.md`
- `.claude/CLAUDE.md`
- `.codex/config.toml`

Estas configuraciones adaptan el comportamiento de los agentes al:

- stack
- contexto del proyecto
- políticas definidas

---

## Fuera de alcance

El sistema no genera:

- lógica de negocio
- código de aplicación específico
- arquitectura del dominio
- estructura completa del proyecto
- decisiones funcionales del sistema

El proyecto es responsable de extender y adaptar la base generada.

---

## Separación entre proyecto y entorno

El sistema distingue dos ámbitos claramente diferenciados:

### Documentación de proyecto (source of truth)

- ubicada en `docs/` del proyecto
- define dominio, arquitectura, datos y comportamiento
- guía el desarrollo
- no es generada por el sistema
- no debe ser sobrescrita

---

### Documentación de entorno de desarrollo

- generada por el sistema
- describe herramientas, agentes y uso
- puede regenerarse
- no forma parte del dominio del proyecto

---

## Justificación

Este enfoque permite:

- reducir la fricción al iniciar proyectos
- reutilizar configuraciones validadas
- separar claramente entorno de desarrollo y producto
- evitar generación excesivamente específica
- trabajar sobre proyectos existentes sin sobrescribirlos
- escalar a múltiples stacks de forma progresiva
- introducir un modelo de arquetipos reutilizable

Alternativas consideradas:

- generar solo configuración de agentes → insuficiente para entornos reales
- generar aplicaciones completas → descartado por acoplamiento excesivo
- mantener templates ad-hoc → descartado por baja reutilización

---

## Consecuencias

### Positivas

- el sistema evoluciona hacia un generador de entornos reutilizable
- mejora la consistencia entre proyectos
- reduce el coste de arranque
- permite trabajar sobre repositorios existentes
- alinea implementación con arquitectura definida

---

### Negativas / trade-offs

- aumenta la complejidad del diseño de templates
- requiere disciplina en la separación stack vs context
- puede haber duplicidad con configuraciones existentes del proyecto
- exige definir políticas claras de no sobrescritura

---

## Limitaciones abiertas

- no existe aún una taxonomía formal de arquetipos
- el onboarding no está automatizado (actualmente vía prompt)
- los outputs siguen siendo una lista plana (no agrupados por tipo)
- la integración con contextos de proyecto es limitada
- no todos los stacks tienen soporte equivalente
- no se define aún el comportamiento ante ficheros existentes

---

## Relación con otros documentos

Este ADR se complementa con:

- `docs/system-contract.md` → define el comportamiento global del sistema
- ADRs anteriores → definen arquitectura base (resolución, setup, stacks, etc.)

---

## Siguiente paso

- formalizar una taxonomía inicial de arquetipos
- evolucionar los templates para hacerlos reutilizables por stack
- agrupar outputs por tipo (infraestructura, tooling, agentes)
- validar el modelo con proyectos piloto reales (ej: `mag-intel-local`)
- explorar automatización del onboarding (CLI o wizard)