---
applyTo: "**/{test_*,*_test,*.test,*.spec}.{py,ts,tsx,js,jsx,go,java,cs,rb}"
---

## Instrucciones para ficheros de test

> Adaptar esta sección al framework de tests del proyecto.
> Ver `.github/copilot-instructions.md` → sección Tests para los detalles específicos.

### Principios universales (aplican a cualquier stack)

**Naming descriptivo**
- El nombre del test debe leerse como una especificación de comportamiento
- Patrón recomendado: `[unidad]_[condición]_[resultado esperado]`
- Ejemplos:
  - Python: `test_create_user_with_duplicate_email_raises_conflict`
  - Go: `TestCreateUser_DuplicateEmail_ReturnsConflictError`
  - Java: `createUser_whenEmailExists_throwsConflictException`
  - JS/TS: `it('debería lanzar error cuando el email ya existe')`

**Estructura AAA — siempre**
```
# Arrange  — preparar datos, mocks, estado inicial
# Act      — ejecutar la acción bajo test
# Assert   — verificar el resultado
```

**Un concepto por test**
Cada test verifica UNA cosa. Si falla, el nombre del test debe ser suficiente para
saber exactamente qué está roto sin leer el código.

**Tests independientes**
- No depender del orden de ejecución
- Limpiar estado entre tests (teardown, fixtures con scope limitado)
- Mockear dependencias externas: red, BD, filesystem, tiempo, aleatoriedad

### Cobertura mínima esperada

Para cada unidad de código nueva:
- [ ] Caso feliz (happy path) con datos válidos representativos
- [ ] Casos edge: valores nulos/vacíos, límites, colecciones vacías
- [ ] Casos de error: inputs inválidos, dependencias que fallan
- [ ] Efectos secundarios: llamadas a servicios externos, persistencia

### Mocks y dependencias externas

```python
# Python — ejemplo con unittest.mock
# ✅ Mockear la dependencia, no la implementación interna
with patch('myapp.services.email.send_email') as mock_send:
    mock_send.return_value = True
    result = user_service.create_user(data)
    mock_send.assert_called_once_with(data.email)
```

```typescript
// TypeScript — ejemplo con vi/jest
// ✅ Mockear en el nivel correcto
vi.mock('@/lib/mailer', () => ({ sendEmail: vi.fn().mockResolvedValue(true) }));
```

```go
// Go — usar interfaces para inyectar mocks
// ✅ Definir interfaz, inyectar implementación mock en tests
type Mailer interface { Send(to, subject, body string) error }
type mockMailer struct { called bool }
func (m *mockMailer) Send(to, subject, body string) error { m.called = true; return nil }
```

### Lo que NO hacer en tests
- No usar `assert True` / `toBeTruthy()` genérico — usar el matcher más específico
- No hacer `time.sleep()` / `Thread.sleep()` — mockear el tiempo
- No conectarse a servicios reales (BD, APIs, filesystem de producción)
- No compartir estado mutable entre tests
- No testear detalles de implementación — testear comportamiento observable
