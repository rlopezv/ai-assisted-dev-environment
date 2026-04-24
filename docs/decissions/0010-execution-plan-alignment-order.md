# ADR-0010 — Plan de ejecución para la alineación del sistema

## Estado
Aceptado

---

## Contexto
Los ADRs anteriores definen la arquitectura objetivo del sistema:

- configuración declarativa por capas
- separación entre resolución, setup y generación
- uso de `resolved-environment.yaml` como artefacto oficial
- estrategia multi-stack progresiva
- uso de schemas para validación estructural

Sin embargo, el repositorio todavía requiere ajustes para alinearse completamente con este modelo.

Estos ajustes incluyen no solo evolución de la implementación, sino también:

- limpieza de ficheros y scripts descartados
- reubicación de componentes existentes según la arquitectura definida
- eliminación de duplicidades y lógica obsoleta
- consolidación de responsabilidades entre scripts

Es necesario definir un orden de ejecución que:

- minimice refactors innecesarios
- reduzca inconsistencias
- permita validar cada paso antes de continuar
- facilite la limpieza progresiva del repositorio sin romper el sistema

---

## Decisión
Se adopta el siguiente orden de implementación para alinear el repositorio con la arquitectura definida:

```text
1. validate.py
2. resolver
3. setup
4. stack dispatcher
```

---

## Orden de ejecución

### 1. Validación (`validate.py`)

Primero se implementa la validación estructural del sistema.

Objetivo:

* validar YAMLs contra sus schemas
* detectar errores de estructura antes de ejecutar lógica de composición o setup

Incluye:

* validación de:

  * stacks
  * environments
  * profiles
  * compositions
* validación de referencias cruzadas mínimas

Por qué va primero:

* reduce errores silenciosos
* da una base estable para el resto de la evolución

---

### 2. Resolución (`resolve_composition.py`)

Después se consolida la resolución de composición.

Objetivo:

* convertir `resolve_composition.py` en la única fuente de verdad de la resolución
* estabilizar `resolved-environment.yaml`

Incluye:

* aplicar precedencia de capas definida en ADR-0005
* producir un `resolved-environment.yaml` persistente y consistente
* preparar el terreno para que setup consuma solo el resolved

Por qué va antes que setup:

* setup debe consumir un modelo resuelto estable
* evita duplicar lógica de resolución en bash

---

### 3. Setup (`setup.sh`)

Después se alinea el setup con el modelo resuelto.

Objetivo:

* convertir `setup.sh` en orquestador puro
* eliminar lógica de resolución desde bash

Incluye:

* consumo exclusivo de `resolved-environment.yaml`
* delegación en scripts especializados
* alineación con `read_environment.py`

Por qué va antes que el dispatcher multi-stack:

* primero hay que estabilizar el flujo base
* después se introduce variabilidad por stack

---

### 4. Dispatcher por stack

Por último se introduce el desacoplamiento real del stack en setup.

Objetivo:

* hacer que el stack influya de forma efectiva en el bootstrap
* romper el acoplamiento actual con Python

Incluye:

* uso de `setup.backend`
* uso de `setup.install_script`
* dispatch hacia `install-<stack>-base.sh`
* soporte progresivo por stack

Por qué va al final:

* depende de que validación, resolución y setup base ya estén consolidados
* reduce riesgo de abrir complejidad antes de tiempo

---

### Sanitización del repositorio

La alineación del sistema incluye un proceso progresivo de sanitización del repositorio.

Esto implica:

- eliminar scripts y ficheros que queden obsoletos tras cada fase
- evitar mantener lógica duplicada entre implementaciones antigua y nueva
- reubicar componentes según la estructura definida en ADR-0001
- mantener el repositorio consistente en cada iteración

La sanitización se realiza de forma incremental y controlada:

- nunca como refactor masivo
- siempre después de validar cada fase del plan
- asegurando que el sistema sigue siendo funcional en todo momento

---
## Justificación

Este orden reduce el coste de cambio porque:

* primero asegura la estructura
* después estabiliza el modelo
* luego conecta la ejecución
* y finalmente introduce variabilidad multi-stack

Alternativas consideradas:

* empezar por el dispatcher multi-stack → descartado por complejidad prematura
* empezar por setup → descartado por falta de validación y resolución estable
* empezar por generación → descartado por no ser el punto más crítico para alineación operativa

---

## Consecuencias

### Positivas

* evolución incremental y controlada
* menor riesgo de regresiones
* reducción de lógica duplicada
* mejor alineación entre arquitectura e implementación

### Negativas / trade-offs

* el soporte multi-stack real se retrasa hasta la última fase
* durante parte de la transición convivirán piezas antiguas y nuevas
* requiere disciplina para no saltarse el orden definido

---

## Limitaciones abiertas

* no se define aún el detalle interno de `validate.py`
* no se define todavía el schema de `resolved-environment.yaml`
* no se fija aún qué stacks adicionales se implementarán tras Python

---

## Siguiente paso

* implementar `validate.py` como primer entregable del plan
* validar contra schemas y referencias cruzadas mínimas
* usar este ADR como orden de referencia para la evolución del repositorio

## Estado de implementación

El plan definido en este ADR ha sido ejecutado de forma progresiva.

Estado actual:

### 1. validate.py
✔ Implementado  
✔ Validación de schemas y referencias cruzadas operativa  

### 2. Resolución (resolve_composition.py)
✔ Implementado  
✔ Generación de `resolved-environment.yaml` estable  
✔ Uso como fuente de verdad consolidado  

### 3. Setup (setup.sh)
✔ Implementado  
✔ Orquestador puro sin lógica de resolución  
✔ Consumo exclusivo del resolved  

### 4. Dispatcher por stack
✔ Implementado  
✔ Uso de `setup.backend` y `setup.install_script`  
✔ Delegación en scripts `install-<stack>-base.sh`  

Estado por stack:

- python → soporte completo
- typescript/node → soporte parcial (validación + instalación básica)
- java → placeholder con validación diagnóstica

Validación:

- ejecución end-to-end completada:
  - validate → resolve → setup → doctor
- entorno real verificado en WSL + Docker + Ollama

Limitaciones abiertas:

- installers incompletos para stacks no-Python
- no existe aún generación automática (`generate.py`) completamente alineada
- no se usa todavía `validation.checks` como fuente de verdad en doctor.sh