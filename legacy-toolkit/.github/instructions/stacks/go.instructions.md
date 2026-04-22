---
applyTo: "**/*.go"
---

## Convenciones Go

### Estilo
- Formatter: **gofmt** / **goimports** (obligatorio, no negociable)
- Linter: **golangci-lint** con la configuración del proyecto
- Naming: `camelCase` para variables/funciones privadas; `PascalCase` para exportadas; paquetes en minúsculas sin guiones
- Interfaces pequeñas: preferir interfaces de 1-3 métodos (principio de segregación)

### Manejo de errores
```go
// ✅ Siempre verificar y propagar errores
user, err := repo.FindByID(ctx, id)
if err != nil {
    return nil, fmt.Errorf("findUser %d: %w", id, err)
}

// ✅ Errores sentinela para casos conocidos
var ErrNotFound = errors.New("not found")
var ErrDuplicate = errors.New("already exists")

// ✅ Comprobar con errors.Is / errors.As
if errors.Is(err, ErrNotFound) {
    return nil, status.Error(codes.NotFound, "user not found")
}

// ❌ Nunca ignorar errores
user, _ := repo.FindByID(ctx, id)
```

### Interfaces para testabilidad
```go
// Definir interfaz en el paquete que la consume (no en el que la implementa)
type UserRepository interface {
    FindByID(ctx context.Context, id int64) (*User, error)
    Create(ctx context.Context, u *User) error
}

// En tests, implementar mock o usar testify/mock
type mockUserRepo struct { mock.Mock }
func (m *mockUserRepo) FindByID(ctx context.Context, id int64) (*User, error) {
    args := m.Called(ctx, id)
    return args.Get(0).(*User), args.Error(1)
}
```

### Context
```go
// ✅ Propagar context en todas las funciones que hagan I/O
func (s *UserService) Create(ctx context.Context, input CreateInput) (*User, error)

// ✅ Respetar cancelación
select {
case <-ctx.Done():
    return nil, ctx.Err()
default:
}
```

### Tests
```go
func TestUserService_Create(t *testing.T) {
    tests := []struct {
        name    string
        input   CreateInput
        want    *User
        wantErr bool
    }{
        {"valid input", validInput, expectedUser, false},
        {"duplicate email", duplicateInput, nil, true},
    }

    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            // setup mocks...
            got, err := svc.Create(ctx, tt.input)
            if (err != nil) != tt.wantErr {
                t.Errorf("Create() error = %v, wantErr %v", err, tt.wantErr)
            }
            // assert...
        })
    }
}
```
