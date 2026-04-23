# ADR-0006 — Modelo de resolved-environment.yaml

## Estado
Aceptado (implementación parcial)

---

## Contexto
El sistema introduce un paso explícito de resolución de configuración:

- `composition.yaml` define la intención declarativa
- `resolve_composition.py` genera una configuración final

Es necesario definir qué representa exactamente este resultado, cómo debe utilizarse y cómo debe persistirse.

---

## Decisión
Se define `resolved-environment.yaml` como el artefacto oficial que representa:

> la configuración final del entorno tras aplicar la composición de todas las capas.

Este artefacto:

- es generado por `resolve_composition.py`
- es consumido por `setup.sh`
- refleja el estado final operativo del entorno
- se almacena de forma persistente en el repositorio como artefacto intermedio explícito

---

## Rol dentro del sistema

```text
composition.yaml → intención declarativa
resolved-environment.yaml → configuración final operativa
```

---

## Contenido esperado

`resolved-environment.yaml` contiene:

* configuración consolidada de:

  * `environment`
  * `runtime`
  * `docker`
  * dependencias del sistema
* valores resultantes tras aplicar:

  * precedencia de capas
  * overrides

No debe contener, por ahora:

* modelo completo de generación
* configuración rica de profile/context
* información no necesaria para setup

El contenido exacto podrá evolucionar a partir de los proyectos piloto y de la validación del modelo.

---

## Persistencia

`resolved-environment.yaml` se considera un artefacto persistente dentro del repositorio.

No se trata como artefacto temporal ni efímero.

Esto permite:

* trazabilidad
* inspección
* debugging
* validación explícita del resultado de la resolución

---

## Uso

El artefacto se utiliza como:

* entrada única para `setup.sh`
* fuente de verdad para configuración del entorno
* punto de validación del estado final

---

## Justificación

Introducir un artefacto explícito y persistente permite:

* separar intención de ejecución
* mejorar trazabilidad
* facilitar debugging
* permitir validación independiente del setup

Alternativas consideradas:

* resolver en memoria sin artefacto → descartado por falta de trazabilidad
* usar directamente `composition.yaml` → descartado por mezclar intención y ejecución
* tratar el resolved como artefacto temporal → descartado por menor visibilidad del estado final

---

## Consecuencias

### Positivas

* separación clara entre definición y ejecución
* mejor observabilidad del sistema
* posibilidad de validar antes de ejecutar setup
* simplificación de `setup.sh`
* persistencia explícita del estado final del entorno

### Negativas / trade-offs

* necesidad de gestionar un artefacto intermedio
* duplicación parcial de información respecto a `composition.yaml`
* necesidad de mantener sincronización con el modelo
* posible tentación de usarlo fuera del propósito previsto

---

## Limitaciones abiertas

* no está completamente definido el esquema de `resolved-environment.yaml`
* no existe aún validación formal mediante schema específico
* el contenido exacto del resolved puede evolucionar a partir de los proyectos piloto
* no se define aún si otros procesos además de `setup.sh` podrán consumirlo

---

## Siguiente paso

* definir un schema específico para `resolved-environment.yaml`
* alinear completamente `setup.sh` con este artefacto
* revisar la evolución del contenido del resolved a partir de proyectos piloto

