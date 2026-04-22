---
applyTo: "**/*.py"
---

## Convenciones Python

### Estilo
- Formatter: **ruff format** (reemplaza black). Linter: **ruff check**
- Naming: `snake_case` para variables, funciones y módulos; `PascalCase` para clases; `UPPER_CASE` para constantes
- Type hints en todas las funciones públicas — usar `from __future__ import annotations` para compatibilidad
- Docstrings en funciones públicas: formato Google o NumPy (el que ya use el proyecto)

### Imports
```python
# Orden: stdlib → third-party → local (separados por línea en blanco)
import os
import sys
from pathlib import Path

import httpx
from pydantic import BaseModel

from myapp.core import config
from myapp.models import User
```

### Async
- Preferir `async/await` para I/O (BD, HTTP, filesystem)
- No mezclar código sync bloqueante en coroutines — usar `asyncio.to_thread()` si es necesario
- Usar `asyncio.gather()` para operaciones concurrentes, no loops secuenciales

### Pydantic (validación)
```python
# v2 — usar model_config en lugar de class Config
class UserCreate(BaseModel):
    email: EmailStr
    name: str = Field(min_length=2, max_length=100)
    
    model_config = ConfigDict(str_strip_whitespace=True, frozen=True)
```

### Gestión de errores
```python
# Excepciones de dominio: heredar de una base del proyecto
class AppError(Exception):
    def __init__(self, message: str, status_code: int = 500):
        self.message = message
        self.status_code = status_code
        super().__init__(message)

class NotFoundError(AppError):
    def __init__(self, resource: str, id: Any):
        super().__init__(f"{resource} {id} not found", status_code=404)
```

### Tests con pytest
```python
# Fixtures reutilizables en conftest.py
# Scope: function (default) → class → module → session

@pytest.fixture
def user_factory():
    def _make(**kwargs):
        defaults = {"email": "test@example.com", "name": "Test User"}
        return User(**{**defaults, **kwargs})
    return _make

# Parametrize para múltiples casos
@pytest.mark.parametrize("email,expected", [
    ("valid@example.com", True),
    ("invalid-email", False),
    ("", False),
])
def test_email_validation(email, expected):
    assert is_valid_email(email) == expected
```
