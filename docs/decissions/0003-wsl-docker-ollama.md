# ADR-0003 — Entorno base: WSL + Docker (+ soporte opcional de IA local)

## Estado
Aceptado

---

## Contexto
El sistema necesita un entorno de desarrollo local que permita:

- ejecutar tooling CLI (Python, scripts, agentes)
- integrar asistentes de código (Copilot, Claude, Codex)
- ofrecer soporte opcional para ejecución de modelos de IA (local o remoto)
- evitar inconsistencias entre sistemas operativos

Se parte de un escenario común:
- host Windows
- desarrollo local
- uso intensivo de herramientas CLI y contenedores

---

## Decisión
Se define como entorno base recomendado:

- Host: Windows
- Runtime: WSL2 (Linux)
- Editor: VS Code con Remote-WSL
- Contenedores: Docker integrado con WSL

Soporte de IA:

- La ejecución de modelos locales de IA es **opcional**
- Cuando se utilicen modelos locales:
  - se recomienda uso de GPU si está disponible
  - se ejecutan preferentemente en contenedores (Docker)

- No se fija un único proveedor de runtime de IA:
  - Ollama es la opción de referencia inicial
  - se permite uso de alternativas como vLLM
  - se permite uso de proveedores cloud

---

## Justificación
Esta configuración permite:

- entorno Linux real para tooling CLI
- evitar problemas de compatibilidad de Windows nativo
- flexibilidad en la elección de runtime de IA
- posibilidad de escalar desde local a cloud sin cambiar el modelo

Alternativas consideradas:

- Windows nativo → descartado por incompatibilidades y fricción con CLI
- Linux nativo → válido, pero fuera del foco inicial
- devcontainers → evaluados, pero descartados en esta fase por complejidad adicional
- fijar un único proveedor de IA → descartado por falta de flexibilidad

---

## Consecuencias

### Positivas
- entorno reproducible y consistente
- desacoplamiento entre entorno de desarrollo y runtime de IA
- flexibilidad para elegir:
  - IA local (Ollama, vLLM)
  - IA remota (cloud)
- mejor adaptación a capacidades hardware (CPU/GPU)

### Negativas / trade-offs
- mayor complejidad conceptual (múltiples opciones de IA)
- necesidad de gestionar GPU si se usa IA local intensiva
- posibles diferencias de comportamiento entre local y cloud

---

## Limitaciones abiertas
- no se define aún un modelo unificado para múltiples proveedores de IA
- no se define detección automática de GPU
- no se define estrategia de fallback entre local y cloud
- el soporte real actual está centrado en Ollama

---

## Siguiente paso
- abstraer el runtime de IA en el modelo (`runtime.local_ai` o equivalente)
- permitir configuración explícita de proveedor (ollama, vllm, cloud)
- evaluar detección de capacidades (CPU/GPU) en `doctor.sh`
- mantener IA local como opción, no como requisito