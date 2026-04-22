# Comparativa de calidad: cloud vs. modelos locales

Datos de referencia para tomar decisiones informadas sobre cuándo usar
cada herramienta según la complejidad de la tarea.

---

## SWE-bench Verified (referencia principal)

Mide resolución de bugs reales de repositorios GitHub en producción.
500 issues reales con criterios objetivos de aceptación.

### Cloud (estado abril 2026)

| Modelo | SWE-bench | Coste API (input/output por M tokens) |
|---|:---:|---|
| Claude Opus 4.7 | **82,0%** | $5 / $25 |
| Gemini 3.1 Pro | 80,6% | $2 / $12 |
| Claude Sonnet 4.6 | 79,6% | $3 / $15 |
| GPT-5.4 | ~80% | $2,50 / $15 |
| GPT-5.4 Mini | ~73% | $0,50 / $3 |

### Open source / ejecutable localmente

| Modelo | SWE-bench | VRAM necesaria | Disponible en tu 5060 Ti 16GB |
|---|:---:|---|:---:|
| MiniMax M2.5 | 80,2% | 48 GB+ | ❌ |
| Kimi K2.5 | 76,8% | 48 GB+ | ❌ |
| DeepSeek V3.2 | 72–74% | 48 GB+ completo | ❌ |
| GLM-4.7 (full) | 73,8% | 48 GB+ | ❌ |
| **GLM-4.7-Flash** | ~65% | **16 GB (MoE)** | ✅ |
| **Qwen3-Coder** | 70,6% | **Variable** | ✅ (14B cabe) |
| **Qwen3 14B** | ~57–62% | **~9 GB Q4** | ✅ |
| **GPT-OSS 20B** | ~63% | **~14 GB MXFP4** | ✅ |

---

## Por tipo de tarea

### Autocompletado inline

| Modelos | Calidad | Latencia | Veredicto |
|---|---|---|---|
| Copilot (cloud) | Alta | 200–400ms | ✅ Estándar |
| Qwen3 7B local | Media | 100–300ms | ✅ Viable |
| Qwen3 14B local | Media-alta | 800–2000ms | ⚠️ Perceptible |

> Para autocompletado, la latencia importa más que la calidad.
> Un modelo local 14B puede ser **más lento** que cloud para ghost text.

### Generación de funciones simples

Diferencia entre Qwen3 14B local y Claude Sonnet cloud: **~10%**
Para funciones bien definidas con contexto claro, la diferencia es imperceptible.

### Refactoring multi-fichero

Diferencia entre Qwen3 14B local y Claude Sonnet cloud: **~25–30%**
Los modelos 14B pierden contexto cuando trabajan con más de 10 ficheros relacionados.

### Arquitectura / IaC / Infraestructura

Diferencia entre Qwen3 14B local y Claude Sonnet cloud: **>40%**
Esta es la categoría donde más se nota el gap. Los modelos locales pequeños
no manejan bien la complejidad de Terraform, Kubernetes o diseño de sistemas.

---

## La variable más importante: el scaffolding

El benchmark SWE-bench Pro demuestra que el entorno de agente importa **más** que el modelo:

```
Mismo modelo, scaffold básico:    23% resolución
Mismo modelo, scaffold optimizado: 45%+ resolución
```

Diferencia de 22 puntos por el tooling — mayor que la diferencia entre
cualquier par de modelos frontier.

**Implicación práctica:** una buena configuración de CLAUDE.md, instrucciones
path-specific y permisos del agente aporta más que cambiar de Sonnet a Opus.

---

## Coste-beneficio orientativo (uso moderado)

| Escenario | Stack | Coste mensual aprox. |
|---|---|---|
| Solo local (16GB VRAM) | Ollama + Cline/Claude Code | ~$0 (solo electricidad) |
| Híbrido individual | Copilot Free + Ollama | $0 |
| Híbrido pro | Copilot Pro + Claude Pro | $30 |
| Full cloud profesional | Copilot Pro + Claude Code Max | $120 |
| Enterprise | Copilot Enterprise | $39/usuario |

**Punto de equilibrio local vs. cloud:**
Con uso moderado (30M tokens/día), la amortización de hardware GPU
se consigue en 1–4 meses frente a APIs cloud.

---

## Recomendación de uso por presupuesto

```
$0/mes:    Copilot Free + Ollama + Cline (autocompletado básico + agente local)
$10/mes:   Copilot Pro (autocompletado profesional + agent mode GitHub)
$30/mes:   Copilot Pro + Claude Code Pro (stack óptimo para la mayoría)
$40/mes:   Copilot Pro+ (Copilot + Claude + Codex bajo una sola suscripción)
$0 (VRAM): Modelo local para 80% tareas + $5–10 API cloud para el 20% complejo
```
