---
applyTo: "**/*.{ts,tsx,js,jsx,mts,cts}"
---

## Convenciones TypeScript / JavaScript

### Estilo
- Formatter: **Prettier**. Linter: **ESLint** con typescript-eslint
- Naming: `camelCase` variables/funciones; `PascalCase` tipos/clases/componentes; `SCREAMING_SNAKE_CASE` constantes
- TypeScript strict mode siempre — nunca `any`, usar `unknown` si el tipo es desconocido
- Imports con rutas absolutas (alias `@/`) para código del proyecto; relativos solo para ficheros hermanos

### Tipado
```typescript
// ✅ Tipos explícitos en funciones públicas
async function createUser(input: CreateUserInput): Promise<User> { ... }

// ✅ Inferir donde es obvio
const users = await db.users.findMany();  // type inferido

// ❌ Nunca
function process(data: any): any { ... }
```

### Async
```typescript
// ✅ async/await siempre
const user = await userService.findById(id);

// ❌ No .then()/.catch() salvo en casos excepcionales documentados
userService.findById(id).then(user => ...).catch(err => ...)
```

### Validación con Zod
```typescript
const schema = z.object({
    email: z.string().email(),
    name: z.string().min(2).max(100).trim(),
    role: z.enum(['admin', 'user']),
});
type Input = z.infer<typeof schema>;
```

### Tests con Vitest / Jest
```typescript
describe('UserService', () => {
    beforeEach(() => vi.clearAllMocks());

    it('debería crear usuario con datos válidos', async () => {
        // Arrange
        vi.mocked(db.users.create).mockResolvedValue(mockUser);
        // Act
        const result = await userService.create(validInput);
        // Assert
        expect(result).toMatchObject({ email: validInput.email });
    });
});
```

### Componentes React (si aplica al proyecto)
```typescript
// Props siempre tipadas con interface
interface ButtonProps {
    label: string;
    onClick: () => void;
    disabled?: boolean;
    variant?: 'primary' | 'secondary';
}

export function Button({ label, onClick, disabled = false, variant = 'primary' }: ButtonProps) {
    return <button onClick={onClick} disabled={disabled} className={variant}>{label}</button>;
}
```
