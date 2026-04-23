# ADR-0008 — Estrategia de uso de schemas

## Estado
Aceptado (implementación parcial)

---

## Contexto
El sistema utiliza múltiples ficheros YAML para definir:

- stacks
- environments
- profiles
- compositions

Esto introduce riesgos:

- errores estructurales
- inconsistencias entre configuraciones
- ambigüedad en el modelo

Es necesario definir una estrategia de validación que:

- garantice consistencia estructural
- no limite la evolución del sistema
- sea fácil de mantener

---

## Decisión
Se adopta el uso de **JSON Schema** para validar la estructura de los ficheros YAML del sistema.

Se definen schemas para:

- `stack.yaml`
- `environment.yaml`
- `profile.yaml`
- `composition.yaml`

Adicionalmente:

- se definirá un schema específico para `resolved-environment.yaml`

---

## Alcance de los schemas
Los schemas validan:

- estructura del documento
- tipos de datos
- campos obligatorios
- restricciones básicas (enum, pattern, etc.)

Los schemas no validan:

- lógica de composición
- existencia de referencias cruzadas (profile, stack, etc.)
- coherencia semántica entre capas

---

## Rol dentro del sistema

```text
schemas → validación estructural
scripts → validación operativa
```

---

## Integración con el sistema

Los schemas se ubican en:

```
schema/
```

Se utilizan para:

* validar configuraciones antes de su uso
* documentar el modelo
* guiar la evolución del sistema

La validación se realizará mediante tooling (scripts) que:

* cargan YAML
* validan contra schema correspondiente

---

## Justificación

El uso de JSON Schema permite:

* detectar errores tempranos
* documentar el modelo de forma explícita
* evitar dependencias complejas
* mantener flexibilidad en la evolución

Alternativas consideradas:

* no usar validación → descartado por riesgo de errores
* validación ad-hoc en código → descartado por falta de claridad
* validación completa (estructura + semántica) → descartada por complejidad excesiva

---

## Consecuencias

### Positivas

* mejora de la calidad de configuración
* documentación explícita del modelo
* reducción de errores silenciosos
* base para tooling de validación

### Negativas / trade-offs

* mantenimiento adicional de schemas
* duplicación parcial entre schema y lógica
* validación limitada a nivel estructural

---

## Limitaciones abiertas

* no se validan referencias cruzadas entre capas
* no se valida el orden de precedencia en la práctica
* no existe aún tooling completo de validación (`validate_all.py`)
* no existe aún schema para `resolved-environment.yaml`

---

## Siguiente paso

* implementar script de validación (`validate_all.py`)
* definir schema para `resolved-environment.yaml`
* integrar validación en el flujo de desarrollo

