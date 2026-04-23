# ADR-0005 — Modelo de composición

## Estado
Aceptado (implementación parcial)

---

## Contexto
El sistema necesita definir entornos de desarrollo AI Assisted de forma:

- declarativa
- reutilizable
- extensible
- desacoplada de la implementación

Para ello es necesario un modelo que permita combinar distintas dimensiones:

- comportamiento de los asistentes
- tipo de proyecto
- entorno de ejecución
- stack técnico
- políticas de uso

---

## Decisión
Se define un modelo de composición basado en un fichero `composition.yaml` que combina múltiples capas independientes:

- `profile`
- `context`
- `environment`
- `stack`
- `policy`

La composición produce una configuración final que puede ser:

- utilizada para generar artefactos (`generate.py`)
- resuelta en una configuración operativa (`resolved-environment.yaml`)

---

## Capas del modelo

### Profile
Define cómo trabajan los asistentes:
- herramientas
- agentes
- tareas
- capacidades

### Context
Define los detalles del sistema o proyecto:
- dominio
- objetivos
- restricciones funcionales
- particularidades del proyecto

El `context` se mantiene deliberadamente flexible para permitir modelar proyectos con distinta granularidad o complejidad.

### Environment
Define el entorno de ejecución:
- sistema operativo
- runtime
- dependencias
- docker

### Stack
Define el stack técnico:
- lenguaje
- tooling
- convenciones

### Policy
Define reglas transversales:
- restricciones de uso
- prácticas obligatorias

---

## Orden de precedencia
La precedencia entre capas queda fijada de la siguiente forma:

```text
environment
→ policy
→ stack
→ profile
→ context
→ overrides
```

Esto implica que:

* `environment` aporta la base operativa del entorno
* `policy` ajusta restricciones transversales
* `stack` añade convenciones y metadata técnica
* `profile` define comportamiento de asistentes y forma de trabajo
* `context` añade detalles específicos del proyecto
* `overrides` tiene prioridad final

---

## Overrides

El modelo permite definir `overrides` en `composition.yaml` para ajustar la configuración final.

Los overrides se aplican al final del proceso de composición y prevalecen sobre el resto de capas.

---

## Justificación

Separar estas capas permite:

* reutilizar configuraciones
* evitar duplicación
* evolucionar cada dimensión de forma independiente
* mantener el sistema declarativo

Fijar explícitamente el orden de precedencia permite además:

* guiar la implementación
* reducir ambigüedad
* evitar conflictos silenciosos entre capas

Alternativas consideradas:

* configuración monolítica → descartada por falta de flexibilidad
* configuración basada en código → descartada para favorecer declaratividad
* precedencia implícita → descartada por riesgo de inconsistencias

---

## Consecuencias

### Positivas

* modelo declarativo claro
* alta reutilización
* facilidad para definir nuevos entornos
* separación de responsabilidades
* precedencia explícita para implementación y validación

### Negativas / trade-offs

* mayor complejidad conceptual
* necesidad de tooling para resolver composición
* necesidad de mantener consistencia entre capas

---

## Limitaciones abiertas

* no se valida aún la existencia de las referencias (profile, context, etc.)
* los overrides no tienen validación estructural completa
* la composición no está completamente desacoplada de la implementación

---

## Siguiente paso

* introducir validación de referencias cruzadas
* reforzar la integración con `resolve_composition.py`
* alinear `generate.py` y `setup.sh` con este orden de precedencia

