# ADR-0009 — Ajustes pendientes de alineación arquitectura / implementación

## Estado
Aceptado

---

## Contexto
Se han definido decisiones de arquitectura que establecen:

- estructura del repositorio
- modelo de composición
- separación de responsabilidades (resolve / setup / generate)
- estrategia multi-stack
- uso de schemas

Sin embargo, la implementación actual del repositorio no refleja completamente estas decisiones.

Es necesario identificar de forma explícita los ajustes pendientes para:

- alinear implementación con arquitectura
- evitar inconsistencias
- permitir continuar el desarrollo desde un punto claro

---

## Decisión
Se documentan los ajustes pendientes como guía explícita de evolución del sistema.

Este ADR no introduce nuevas decisiones de arquitectura, sino que:

- identifica gaps actuales
- establece prioridades de alineación
- define próximos pasos coherentes con los ADRs anteriores

---

## Áreas de ajuste

### 1. Resolución y setup

Estado actual:
- `setup.sh` contiene lógica propia
- `resolve_composition.py` no es única fuente de verdad

Objetivo:
- `resolve_composition.py` como única fuente de resolución
- `setup.sh` como orquestador puro

Ajustes:
- eliminar lógica de resolución en bash
- consumir exclusivamente `resolved-environment.yaml`

---

### 2. Uso de `resolved-environment.yaml`

Estado actual:
- uso parcial o inconsistente

Objetivo:
- artefacto central y persistente del sistema

Ajustes:
- integrar completamente en `setup.sh`
- definir ubicación clara en el repo
- evitar uso directo de `composition.yaml` en setup

---

### 3. Multi-stack real

Estado actual:
- soporte conceptual
- implementación centrada en Python

Objetivo:
- soporte progresivo real por stack

Ajustes:
- introducir `setup.backend` en todos los stacks
- implementar dispatcher en `setup.sh`
- añadir scripts de instalación por stack

---

### 4. Integración del stack en generación

Estado actual:
- impacto limitado en `generate.py`

Objetivo:
- el stack influye en artefactos generados

Ajustes:
- usar metadata del stack en templates
- adaptar configuración generada (VS Code, tooling, etc.)

---

### 5. Validación mediante schemas

Estado actual:
- schemas definidos parcialmente
- sin validación integrada

Objetivo:
- validación estructural consistente

Ajustes:
- implementar `validate_all.py`
- integrar validación en flujo de desarrollo
- definir schema para `resolved-environment.yaml`

---

### 6. Validación de referencias cruzadas

Estado actual:
- no se valida existencia de:
  - profiles
  - contexts
  - stacks
  - environments

Objetivo:
- evitar referencias inválidas

Ajustes:
- validar existencia de recursos referenciados en `composition.yaml`

---

### 7. Modelo de `resolved-environment.yaml`

Estado actual:
- contenido no completamente formalizado

Objetivo:
- contrato claro para setup

Ajustes:
- definir schema específico
- estabilizar estructura
- iterar con proyectos piloto

---

## Prioridad de ejecución

Se recomienda el siguiente orden:

1. Consolidar `resolved-environment.yaml` y su uso en setup
2. Centralizar resolución en Python
3. Implementar validación básica (schemas + referencias)
4. Introducir dispatcher multi-stack en setup
5. Enriquecer `generate.py` con información de stack

---

## Consecuencias

### Positivas
- alineación progresiva sin ruptura del sistema
- reducción de inconsistencias
- base clara para evolución futura

### Negativas / trade-offs
- necesidad de refactor incremental
- coexistencia temporal de modelos antiguos y nuevos
- esfuerzo adicional de mantenimiento durante transición

---

## Limitaciones abiertas
- no se define timeline exacto de implementación
- algunos ajustes dependen de validación en proyectos piloto
- el modelo puede evolucionar en función de uso real

---

## Siguiente paso
- ejecutar los ajustes definidos de forma incremental
- validar cada cambio contra los ADRs establecidos
- utilizar este ADR como punto de referencia para continuar el desarrollo