# Overview

Este repositorio separa la definición del entorno en capas independientes para evitar mezclar configuración de editor, runtime, rol y contexto de proyecto.

## Capas

### Profile
Define cómo deben trabajar los asistentes, qué tareas cubren mejor y qué restricciones operativas tienen.

### Context
Describe el sistema a construir: dominio, pipeline, entidades y restricciones funcionales.

### Environment
Define el runtime de desarrollo. En este piloto, el entorno recomendado es WSL2 con VS Code Remote-WSL y Ollama ejecutándose en Docker.

### Stack
Aporta convenciones y tooling compartido por lenguaje o plataforma.

### Policy
Aplica restricciones transversales como `local-first` o `enterprise-strict`.
