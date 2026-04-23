# ADR-0004 — Separación de setup, resolución y generación

## Estado
Aceptado (implementación parcial)

---

## Contexto
El sistema necesita cubrir tres responsabilidades distintas:

- resolver configuraciones declarativas (`composition.yaml`)
- configurar el entorno de ejecución (instalación de dependencias, Docker, etc.)
- generar artefactos de desarrollo (VS Code, Copilot, Claude, Codex)

En una implementación inicial, estas responsabilidades tienden a mezclarse en scripts únicos, lo que genera:

- acoplamiento entre lógica y ejecución
- duplicidad de lógica entre bash y Python
- dificultad de mantenimiento y evolución

---

## Decisión
Se separan explícitamente tres responsabilidades:

### 1. Resolución de configuración
- Implementada en Python (`resolve_composition.py`)
- Produce un artefacto oficial: `resolved-environment.yaml`

Este artefacto representa la configuración final del entorno tras aplicar la composición.

### 2. Setup del entorno
- Orquestado por `setup.sh`
- Ejecuta instalación y configuración del sistema
- Consume exclusivamente configuración resuelta (`resolved-environment.yaml`)

### 3. Generación de artefactos
- Implementada en Python (`generate.py`)
- Genera configuración de herramientas de desarrollo a partir de la composición

---

## Justificación
Separar estas responsabilidades permite:

- centralizar la lógica en Python
- reducir la complejidad de los scripts de shell
- evitar inconsistencias entre distintas implementaciones de la misma lógica
- introducir un artefacto intermedio explícito (`resolved-environment.yaml`)
- mejorar testabilidad y mantenibilidad

Alternativas consideradas:

- un único script de setup con toda la lógica → descartado por acoplamiento
- lógica distribuida entre bash y Python → descartado por riesgo de divergencia
- no introducir artefacto intermedio → descartado por pérdida de trazabilidad

---

## Consecuencias

### Positivas
- separación clara de responsabilidades
- mejor mantenibilidad del sistema
- mayor claridad del flujo de ejecución
- trazabilidad explícita de la configuración final (`resolved-environment.yaml`)
- posibilidad de evolucionar cada parte de forma independiente

### Negativas / trade-offs
- mayor número de componentes
- necesidad de coordinar el flujo entre scripts
- introducción de un paso adicional (`resolve`)
- necesidad de gestionar artefactos intermedios

---

## Limitaciones abiertas
- `setup.sh` aún contiene lógica que debería delegarse completamente
- la resolución no está completamente centralizada en Python
- `generate.py` depende del modelo completo de composición
- no existe aún un modelo unificado para setup y generación

---

## Siguiente paso
- consolidar `resolve_composition.py` como única fuente de verdad para la resolución
- hacer que `setup.sh` delegue completamente en `resolved-environment.yaml`
- evaluar separación futura entre modelo de runtime y modelo de generación