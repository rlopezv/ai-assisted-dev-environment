# CLAUDE.md — Contexto persistente para Claude Code

> Leído en cada sesión. Mantener conciso (< 2 páginas) y actualizado.
> Claude Code también usa este fichero como `project_doc` para Codex CLI.

## Proyecto

<!-- EDITAR -->
**Nombre:** [nombre-del-proyecto]
**Tipo:** [Web API / CLI / Librería / Servicio / Data pipeline / Infra / ...]
**Lenguaje / Stack:** [Python + FastAPI / Go + Gin / Java + Spring / TypeScript + ... / ...]
**Estado:** [Development / Staging / Production]
**Repo:** [URL del repositorio]

## Arrancar el proyecto

<!-- EDITAR: comandos reales del proyecto -->
```bash
# Instalar dependencias
[comando]    # pip install -e ".[dev]" | npm install | go mod download | mvn install

# Arrancar en desarrollo
[comando]    # uvicorn main:app --reload | npm run dev | go run . | mvn spring-boot:run

# Ejecutar tests
[comando]    # pytest -v | npm test | go test ./... | mvn test

# Build
[comando]    # docker build . | npm run build | go build -o bin/ ./... | mvn package

# Linting
[comando]    # ruff check . | npm run lint | golangci-lint run | mvn checkstyle:check
```

## Estructura del proyecto

<!-- EDITAR: pegar estructura real con descripción de cada directorio principal -->
```
[pegar aquí el árbol de directorios del proyecto]

Descripción de directorios clave:
  src/         → [descripción]
  tests/       → [descripción]
  docs/        → [descripción]
  infra/       → [descripción si aplica]
```

## Arquitectura y decisiones clave

<!-- EDITAR: las decisiones de diseño que Claude necesita conocer para no contradecirlas -->

### Estructura de capas / módulos
- [capa 1]: [responsabilidad]
- [capa 2]: [responsabilidad]
- [capa 3]: [responsabilidad]

### Patrones establecidos
- **Manejo de errores:** [cómo se propagan — excepciones / Result types / error codes]
- **Logging:** [librería y cómo se usa — structlog / zap / slf4j / winston]
- **Validación:** [dónde y cómo — pydantic / zod / bean validation]
- **Autenticación:** [mecanismo — JWT / OAuth2 / API keys / sesiones]
- **Configuración:** [cómo se lee — env vars / config files / secret manager]

### Variables de entorno
<!-- EDITAR -->
- Definidas y validadas en [fichero de config]: `[src/config.py | src/config/env.ts | internal/config/config.go]`
- Nunca leer `os.environ` / `process.env` / `os.Getenv` directamente fuera de ese módulo
- Referencia de todas las vars: `.env.example`

## Deuda técnica conocida

<!-- EDITAR: importante para que Claude no reproduzca patrones obsoletos -->
- [ ] [Módulo X] usa [patrón antiguo] — no replicar, reemplazar gradualmente al tocar esos ficheros
- [ ] Tests de integración para [módulo Y] pendientes
- [ ] Migración de [dependencia A] a [dependencia B] en curso — usar [B] en código nuevo

## Tests

```bash
# Todos los tests
[comando completo]

# Tests de un módulo/paquete específico
[comando con filtro]     # pytest tests/users/ | go test ./internal/users/... | npm test -- users

# Con cobertura
[comando con cobertura]  # pytest --cov=src | go test -cover ./... | npm run test:coverage
```

**Umbrales de cobertura:** [porcentaje o política — ej: 80% statements, 75% branches]

## Notas para el agente

<!-- EDITAR: instrucciones operacionales específicas del proyecto -->
- Antes de modificar la BD: verificar si hay migraciones pendientes
- Tras cambios en el schema/modelos: regenerar [tipos / cliente / docs] con [comando]
- No commitear directamente a `main`/`master` — siempre rama + PR
- El fichero `.env.local` / `.env` existe localmente pero NO en el repo — usar `.env.example`
- [Cualquier otra nota operacional relevante]
