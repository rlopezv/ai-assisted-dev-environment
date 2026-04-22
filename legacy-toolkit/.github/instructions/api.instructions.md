---
applyTo: "**/{routes,controllers,handlers,views,api,endpoints}/**/*.{py,ts,js,go,java,cs,rb}"
---

## Instrucciones para endpoints / controladores de API

> Principios agnósticos al framework. Adaptar los ejemplos al stack del proyecto.

### Estructura de respuesta consistente

Usar siempre el mismo envelope de respuesta en todo el proyecto.
Definir la estructura en `.github/copilot-instructions.md` y no desviarse.

```python
# Python / FastAPI — ejemplo
from pydantic import BaseModel
from typing import Generic, TypeVar, Optional

T = TypeVar('T')

class ApiResponse(BaseModel, Generic[T]):
    success: bool
    data: Optional[T] = None
    error: Optional[str] = None

# Uso en endpoint
@router.post("/users", response_model=ApiResponse[UserOut])
async def create_user(body: UserCreate, service: UserService = Depends()):
    try:
        user = await service.create(body)
        return ApiResponse(success=True, data=user)
    except DuplicateEmailError as e:
        raise HTTPException(status_code=409, detail=str(e))
```

```go
// Go / Gin — ejemplo
type Response[T any] struct {
    Success bool   `json:"success"`
    Data    T      `json:"data,omitempty"`
    Error   string `json:"error,omitempty"`
}

func CreateUser(c *gin.Context) {
    var input CreateUserInput
    if err := c.ShouldBindJSON(&input); err != nil {
        c.JSON(400, Response[any]{Success: false, Error: err.Error()})
        return
    }
    // ...
}
```

### Checklist de seguridad — obligatorio en cada endpoint

- [ ] **Autenticación:** verificar identidad antes de cualquier operación
- [ ] **Autorización:** el usuario tiene permisos para este recurso/acción
- [ ] **Validación de entrada:** validar y sanitizar ANTES de usar los datos
- [ ] **Sin datos sensibles en respuesta:** no exponer passwords, tokens, datos internos
- [ ] **Sin stack traces en producción:** mensajes de error genéricos para errores 500
- [ ] **Rate limiting:** aplicado en endpoints públicos o sensibles

### Validación de entrada

```python
# Python — Pydantic v2
class CreateUserRequest(BaseModel):
    email: EmailStr
    name: str = Field(min_length=2, max_length=100)
    role: Literal['admin', 'user', 'viewer']

    model_config = ConfigDict(str_strip_whitespace=True)
```

```typescript
// TypeScript — Zod
const createUserSchema = z.object({
    email: z.string().email(),
    name: z.string().min(2).max(100).trim(),
    role: z.enum(['admin', 'user', 'viewer']),
});
```

```java
// Java — Bean Validation
public record CreateUserRequest(
    @Email @NotBlank String email,
    @NotBlank @Size(min = 2, max = 100) String name,
    @NotNull Role role
) {}
```

### Manejo de errores en endpoints

```python
# Python — mapear excepciones de dominio a HTTP status codes
# en un handler centralizado, no en cada endpoint

from fastapi import Request
from fastapi.responses import JSONResponse

@app.exception_handler(DomainError)
async def domain_error_handler(request: Request, exc: DomainError):
    return JSONResponse(
        status_code=exc.status_code,
        content={"success": False, "error": exc.message}
    )
```

**Mapa de status codes esperado:**
- `400` — validación fallida, datos malformados
- `401` — no autenticado
- `403` — autenticado pero sin permisos
- `404` — recurso no encontrado
- `409` — conflicto (duplicado, estado inconsistente)
- `422` — entidad no procesable (semántica inválida)
- `429` — rate limit superado
- `500` — error inesperado (loggear internamente, respuesta genérica al cliente)

### Logging en endpoints

```python
import structlog
logger = structlog.get_logger()

# ✅ Loggear contexto útil, sin datos sensibles
logger.info("user.created", user_id=user.id, email_domain=email.split('@')[1])
logger.error("payment.failed", order_id=order_id, error_code=exc.code)

# ❌ No loggear datos sensibles
logger.info("user.login", password=password)  # NUNCA
```
