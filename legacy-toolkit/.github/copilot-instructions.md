# Copilot Instructions

<!-- ═══════════════════════════════════════════════════════════════════════
     Este fichero se inyecta en CADA petición a Copilot (chat, agente, review).
     Mantenerlo conciso (< 2 páginas). Editar las secciones marcadas con EDITAR.
     Borrar las secciones que no apliquen a tu proyecto.
     ═══════════════════════════════════════════════════════════════════════ -->

## Proyecto

<!-- EDITAR -->
**Nombre:** [nombre-del-proyecto]
**Tipo:** [Web API / CLI / Librería / Servicio / App móvil / Data pipeline / Infra / ...]
**Dominio:** [e-commerce / fintech / salud / devtools / interno / ...]

## Stack tecnológico

<!-- EDITAR: conservar solo lo que aplique, completar lo que falte -->

| Capa | Tecnología |
|---|---|
| Lenguaje | <!-- Python 3.12 / TypeScript / Go 1.22 / Java 21 / Rust / C# / Ruby --> |
| Framework | <!-- FastAPI / Django / Spring Boot / Express / Gin / Rails / .NET / --> |
| Base de datos | <!-- PostgreSQL / MongoDB / MySQL / Redis / DynamoDB / SQLite --> |
| ORM / acceso a datos | <!-- SQLAlchemy / Prisma / Hibernate / GORM / ActiveRecord / "queries directas" --> |
| Tests | <!-- pytest / JUnit 5 / Vitest / Jest / Go test / RSpec / xUnit --> |
| Gestor de paquetes | <!-- pip + uv / npm + pnpm / Maven / Gradle / Cargo / Bundler --> |
| CI/CD | <!-- GitHub Actions / GitLab CI / Jenkins / CircleCI --> |
| Contenedores / Infra | <!-- Docker + Compose / Kubernetes / Terraform / Pulumi / Serverless --> |

## Convenciones de código

### Estilo y formato
<!-- EDITAR: indicar linter/formatter y reglas clave -->
- Formatter: [ruff / eslint+prettier / gofmt / spotless / rubocop / dotnet-format]
- Naming: [snake_case variables/funciones (Python/Ruby) | camelCase (JS/TS/Java) | PascalCase tipos]
- Longitud máxima de línea: [88 / 100 / 120 caracteres]
- Imports: [orden, agrupación, absolutos vs relativos]

### Manejo de errores
<!-- EDITAR -->
- [Cómo se propagan errores: excepciones / Result<T,E> / códigos de retorno / error wrapping]
- [Clase base de error del proyecto si existe, ej: AppException, DomainError]
- [Logging: librería y niveles — ej: structlog / loguru / zap / slf4j / Serilog]
- [Nunca exponer stack traces en respuestas de producción]

### Patrones del proyecto
<!-- EDITAR: conservar los que apliquen -->
- [Arquitectura: capas / hexagonal / CQRS / MVC / clean / modular monolith]
- [Validación de entrada: pydantic / zod / bean validation / fluent validation / cerberus]
- [Respuestas API: estructura estándar si existe, ej: {data, error, meta}]
- [Autenticación: JWT / OAuth2 / API keys / sesiones]
- [Inyección de dependencias: DI container usado si aplica]

## Estructura del proyecto

<!-- EDITAR: pegar la estructura real (tree -L 2 --dirsfirst) -->
```
[estructura del proyecto]
```

## Tests

<!-- EDITAR -->
- **Framework:** [pytest / JUnit / Vitest / Go test / RSpec / xUnit]
- **Ubicación:** [tests/ junto al código / __tests__/ / *_test.go junto al fichero]
- **Convención de nombres:** [test_*, Test*, describe/it, Should_...]
- **Mocks/stubs:** [unittest.mock / mockito / vi.mock / testify/mock]
- **Cobertura mínima:** [porcentaje o política del equipo]

## Comandos del proyecto

<!-- EDITAR: comandos reales -->
```bash
# Desarrollo
[comando arranque]          # ej: uvicorn main:app --reload | npm run dev | go run .

# Tests
[comando tests]             # ej: pytest -v | npm test | go test ./...

# Build
[comando build]             # ej: docker build . | npm run build | mvn package

# Lint / Format
[comando lint]              # ej: ruff check . | npm run lint | golangci-lint run
```

## Restricciones del proyecto

<!-- EDITAR: añadir restricciones específicas -->
- No usar [librería/patrón deprecated en este proyecto]
- No añadir dependencias sin justificarlo en el PR
- No hardcodear credenciales, URLs de entorno ni configuración de negocio
- No hacer commits directamente a `main`/`master` — siempre rama + PR
