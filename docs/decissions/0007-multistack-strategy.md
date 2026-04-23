# ADR-0007 — Estrategia multi-stack

## Estado
Aceptado (implementación parcial)

---

## Contexto
El sistema pretende soportar distintos tipos de proyectos con diferentes stacks tecnológicos:

- Python
- TypeScript / Node.js
- Java
- otros posibles en el futuro

Sin embargo, la implementación actual del sistema está centrada en:

- tooling del framework en Python
- setup orientado principalmente a Python
- proyectos piloto basados en Python

Es necesario definir una estrategia que permita:

- soportar múltiples stacks en el modelo
- evitar complejidad prematura en la implementación
- evolucionar progresivamente hacia soporte real multi-stack

---

## Decisión
Se adopta una estrategia **multi-stack a nivel de modelo**, pero **Python-first a nivel de implementación**.

Esto implica:

- `stacks/` define distintos stacks de forma declarativa
- `composition.yaml` puede referenciar cualquier stack
- el sistema está diseñado para soportar múltiples stacks

Pero:

- la implementación real se desarrolla de forma progresiva
- Python es el primer stack con soporte operativo completo

---

## Contrato del stack
Cada `stack.yaml` debe definir un bloque `setup` que actúa como contrato entre el modelo declarativo y la ejecución.

Este bloque incluye al menos:

- `setup.backend`
- `setup.install_script`
- `setup.create_project_env`

Esto permite:

- desacoplar `setup.sh` del lenguaje concreto
- introducir dispatch por stack
- soportar evoluciones futuras sin rehacer el modelo

---

## Niveles iniciales de soporte
Se fijan los siguientes niveles iniciales:

- **Python** → soporte completo
- **TypeScript / Node.js** → soporte parcial
- **Java** → soporte de definición

Esto implica:

### Python
- stack definido
- setup implementado
- integración efectiva con tooling y generación

### TypeScript / Node.js
- stack definido
- contrato de setup previsto
- soporte parcial hasta disponer de installer y flujo completo

### Java
- stack definido a nivel de modelo
- sin soporte operativo completo en esta fase

---

## Rol del stack en el sistema
El stack define:

- lenguaje principal del proyecto
- tooling asociado
- convenciones técnicas
- contrato de setup del proyecto

El stack no define:

- el entorno base (eso corresponde a `environment`)
- el comportamiento de los agentes (eso corresponde a `profile`)

---

## Integración con el sistema

### En el modelo
- `stack` es una capa dentro de `composition.yaml`
- participa en la composición según el orden de precedencia definido

### En setup
- el stack debe influir en el bootstrap del proyecto mediante `setup.backend` y `setup.install_script`

### En generación
- el stack debe influir progresivamente en `generate.py`
- especialmente en:
  - extensiones VS Code
  - convenciones del entorno
  - artefactos dependientes del ecosistema

---

## Justificación
Esta estrategia permite:

- validar el modelo sin bloquearse en implementación completa
- evitar complejidad prematura
- mantener flexibilidad para futuro soporte multi-stack
- introducir soporte real de forma incremental

Alternativas consideradas:

- implementar multi-stack completo desde el inicio → descartado por complejidad
- limitar el sistema a Python → descartado por falta de extensibilidad
- abstraer completamente el stack desde el inicio → descartado por sobreingeniería

---

## Consecuencias

### Positivas
- modelo preparado para múltiples stacks
- evolución progresiva del sistema
- soporte explícito y no ambiguo por nivel de madurez
- base clara para desacoplar `setup.sh`
- punto de entrada para enriquecer `generate.py`

### Negativas / trade-offs
- coexistencia temporal entre soporte teórico y soporte real
- necesidad de mantener estados de madurez distintos por stack
- necesidad futura de refactor en `setup.sh` y `generate.py`

---

## Limitaciones abiertas
- no existe aún dispatcher completo por stack en `setup.sh`
- no todos los stacks definidos tienen implementación asociada
- la influencia del stack en `generate.py` aún es parcial
- no existe validación de madurez o soporte efectivo por stack

---

## Siguiente paso
- introducir y consolidar `setup.backend` en los stacks
- implementar dispatcher por stack en `setup.sh`
- ampliar progresivamente soporte operativo para TypeScript / Node.js
- hacer que `generate.py` consuma de forma efectiva metadata específica del stack