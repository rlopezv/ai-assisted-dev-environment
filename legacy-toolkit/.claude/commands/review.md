# /review — Revisión de código completa

Realiza una revisión completa del código modificado o del fichero especificado.

## Instrucciones

Revisa el código con estos criterios en orden de prioridad:

### 1. Seguridad (CRÍTICO)
- Inyección SQL, XSS, CSRF, path traversal
- Exposición de datos sensibles (tokens, passwords, PII)
- Autenticación y autorización incorrectas
- Dependencias con CVEs conocidos

### 2. Correctitud
- La lógica implementa lo que se pide
- Casos edge manejados (null, undefined, array vacío, valores extremos)
- Condiciones de carrera en operaciones async
- Manejo correcto de errores y excepciones

### 3. Rendimiento
- Queries N+1 en base de datos
- Re-renders innecesarios en React
- Cálculos costosos sin memoización
- Memory leaks en efectos o suscripciones

### 4. Mantenibilidad
- Nombres descriptivos (variables, funciones, componentes)
- Funciones con responsabilidad única (<20 líneas idealmente)
- Duplicación de lógica que debería extraerse
- Comentarios solo donde la intención no es obvia

### 5. Tests
- Cobertura de los cambios introducidos
- Casos edge no cubiertos
- Mocks correctamente limpiados

## Formato de respuesta

Para cada problema encontrado:
```
[SEVERIDAD] Descripción del problema
Línea/fichero: X
Sugerencia: cómo corregirlo
```

Severidades: CRÍTICO | ALTO | MEDIO | BAJO | SUGERENCIA

Al final, un resumen: "X problemas encontrados (Y críticos)"

$ARGUMENTS
