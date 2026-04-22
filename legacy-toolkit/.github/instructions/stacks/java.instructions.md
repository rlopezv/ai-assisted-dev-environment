---
applyTo: "**/*.java"
---

## Convenciones Java

### Estilo
- Formatter: **Spotless** con Google Java Format o el perfil del proyecto
- Linter: **Checkstyle** / **SpotBugs** / **PMD** según configuración CI
- Naming: `camelCase` variables/métodos; `PascalCase` clases; `UPPER_CASE` constantes; paquetes en minúsculas
- Preferir `var` para tipos obvios (Java 10+); no abusar para tipos no evidentes

### Inyección de dependencias (Spring)
```java
// ✅ Constructor injection — más testeable, inmutable
@Service
@RequiredArgsConstructor  // Lombok
public class UserService {
    private final UserRepository userRepository;
    private final EmailService emailService;
    // ...
}

// ❌ Field injection — dificulta tests y oculta dependencias
@Autowired
private UserRepository userRepository;
```

### Manejo de errores
```java
// Excepciones de dominio — checked vs unchecked según la política del proyecto
public class UserNotFoundException extends RuntimeException {
    public UserNotFoundException(Long id) {
        super("User not found: " + id);
    }
}

// Handler global con @ControllerAdvice
@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(UserNotFoundException.class)
    @ResponseStatus(HttpStatus.NOT_FOUND)
    public ApiError handleNotFound(UserNotFoundException ex) {
        return new ApiError(ex.getMessage());
    }
}
```

### Validación con Bean Validation
```java
public record CreateUserRequest(
    @Email @NotBlank String email,
    @NotBlank @Size(min = 2, max = 100) String name,
    @NotNull Role role
) {}

// En el controlador
@PostMapping("/users")
public ResponseEntity<UserDto> create(@Valid @RequestBody CreateUserRequest request) { ... }
```

### Tests con JUnit 5 + Mockito
```java
@ExtendWith(MockitoExtension.class)
class UserServiceTest {

    @Mock UserRepository userRepository;
    @InjectMocks UserService userService;

    @Test
    @DisplayName("Debería lanzar excepción cuando el email ya existe")
    void createUser_whenEmailExists_throwsDuplicateException() {
        // Arrange
        when(userRepository.existsByEmail("test@example.com")).thenReturn(true);

        // Act & Assert
        assertThrows(DuplicateEmailException.class,
            () -> userService.create(new CreateUserRequest("test@example.com", "Test", Role.USER)));
        verify(userRepository, never()).save(any());
    }
}
```

### Records e inmutabilidad (Java 16+)
```java
// Preferir records para DTOs y value objects
public record UserId(Long value) {
    public UserId {
        Objects.requireNonNull(value, "UserId cannot be null");
        if (value <= 0) throw new IllegalArgumentException("UserId must be positive");
    }
}
```
