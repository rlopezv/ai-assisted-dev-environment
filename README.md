# ai-assisted-dev-environments

Repositorio para definir y componer entornos de trabajo AI Assisted a partir de cinco capas:

- `profiles/` — cómo trabajan los asistentes según el rol
- `contexts/` — qué sistema o proyecto se está construyendo
- `environments/` — dónde corre el entorno y con qué runtime
- `stacks/` — overlays técnicos reutilizables
- `policies/` — restricciones transversales

La composición final se declara en `compositions/*.yaml` y puede generar artefactos como:

- `.vscode/settings.json`
- `.vscode/extensions.json`
- `.github/copilot-instructions.md`
- `.claude/CLAUDE.md`
- `.codex/config.toml`

## Estructura

```text
profiles/
contexts/
environments/
stacks/
policies/
compositions/
templates/
scripts/
schema/
legacy-toolkit/
```

## Primer caso real

La composición de referencia para el piloto actual está en:

```text
compositions/examples/document-intelligence-local.yaml
```

Combina:

- `profile`: `custom-document-intelligence-engineer`
- `context`: `local-document-intelligence`
- `environment`: `local-dev-wsl-ollama-docker`
- `stack`: `python`
- `policy`: `local-first`

## Estado actual

Esta primera iteración deja preparado el esqueleto del repositorio y conserva la configuración previa en `legacy-toolkit/` para facilitar migración incremental.
