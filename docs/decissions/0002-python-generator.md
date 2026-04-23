# ADR-0002 — Python como lenguaje del generador

## Estado
Aceptado

---

## Contexto
El repositorio necesita implementar tooling para:

- resolver composiciones (`resolve_composition.py`)
- generar artefactos (`generate.py`)
- validar configuraciones (schemas)
- leer y exportar configuración (`read_environment.py`)

Estas capacidades requieren:

- parsing y manipulación de YAML
- renderizado de plantillas
- lógica de composición
- facilidad de scripting

---

## Decisión
El tooling del sistema (generador, resolución y validación) se implementa en Python.

Esto incluye:

- `resolve_composition.py`
- `generate.py`
- `read_environment.py`
- futuros scripts de validación

---

## Justificación
Python se selecciona por:

- ecosistema maduro para YAML y templating (`pyyaml`, `jinja2`)
- simplicidad y legibilidad para lógica de composición
- facilidad de integración con scripts de sistema
- bajo coste de implementación y mantenimiento

Alternativas consideradas:

- Bash puro → descartado por complejidad y mantenibilidad
- Node.js → viable, pero menos alineado con el tipo de scripting requerido
- Go → demasiado rígido para esta fase

---

## Consecuencias

### Positivas
- implementación rápida y clara del generador
- facilidad para evolucionar el modelo
- mejor capacidad de testeo de lógica de resolución
- separación clara entre lógica (Python) y ejecución (Bash)

### Negativas / trade-offs
- dependencia de Python en el entorno de desarrollo
- necesidad de gestionar entorno Python (`.venv`)
- posible percepción de acoplamiento con proyectos Python

---

## Limitaciones abiertas
- el sistema soporta múltiples stacks, pero el generador está implementado en Python
- existe riesgo de confundir el runtime del generador con el runtime del proyecto objetivo
- no existe aún separación completa entre lógica de entorno y lógica de proyecto

---

## Siguiente paso
- reforzar la separación entre runtime del framework (Python) y runtime del proyecto (stack)
- consolidar Python como motor de resolución (`resolve_composition.py`)
- evitar introducir lógica de negocio en Bash