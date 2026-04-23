# ADR-0001 — Estructura del repositorio

## Estado
Aceptado

---

## Contexto
El repositorio define un sistema para crear entornos de desarrollo AI Assisted de forma declarativa.

Es necesario estructurar el repositorio de forma que:

- se separen claramente las distintas dimensiones del sistema (rol, contexto, entorno, stack, políticas)
- se facilite la composición y reutilización
- se permita evolución independiente de cada capa
- se soporte generación de artefactos y automatización de setup

---

## Decisión
El repositorio se organiza en las siguientes carpetas principales:

- `profiles/`  
  Define cómo trabajan los asistentes según el rol (capacidades, herramientas, agentes, tareas).

- `contexts/`  
  Describe el tipo de sistema o proyecto a desarrollar.

- `environments/`  
  Define el entorno de ejecución (host, guest, runtime, dependencias, docker, etc.).

- `stacks/`  
  Define overlays técnicos asociados a un lenguaje o ecosistema (python, typescript, java, etc.).

- `policies/`  
  Define reglas transversales que afectan al comportamiento del entorno o los agentes.

- `compositions/`  
  Define configuraciones finales combinando profile, context, environment, stack y policy.

- `templates/`  
  Contiene plantillas utilizadas para generar artefactos (VS Code, Copilot, Claude, Codex, etc.).

- `scripts/`  
  Contiene tooling del sistema (setup, resolve, generate, validate, etc.).

- `schema/`  
  Define los JSON Schema utilizados para validar los distintos ficheros YAML del sistema.

---

## Justificación
Se separan las distintas dimensiones del sistema para:

- evitar acoplamientos innecesarios
- facilitar reutilización
- permitir evolución incremental
- hacer explícito el modelo declarativo

Alternativas consideradas:

- estructura monolítica con configuración única → descartada por falta de flexibilidad
- agrupar lógica en scripts → descartado para evitar hardcoding y favorecer configuración declarativa

---

## Consecuencias

### Positivas
- alta modularidad del sistema
- composición declarativa clara
- facilidad para introducir nuevos perfiles, contextos o stacks
- mejor mantenibilidad a medio plazo

### Negativas / trade-offs
- mayor número de ficheros y carpetas
- curva de aprendizaje inicial más alta
- necesidad de tooling adicional (scripts y validación)

---

## Limitaciones abiertas
- la estructura soporta múltiples stacks, pero la implementación actual está centrada en Python
- no existe aún validación completa de referencias cruzadas entre carpetas
- la semántica completa del modelo aún está en evolución

---

## Siguiente paso
- definir y validar schemas para cada tipo de configuración
- consolidar `resolve_composition.py` como única fuente de verdad para la resolución de configuraciones
- hacer que `setup.sh` actúe como orquestador consumiendo el resultado resuelto
- avanzar hacia desacoplamiento real del stack en `setup.sh`