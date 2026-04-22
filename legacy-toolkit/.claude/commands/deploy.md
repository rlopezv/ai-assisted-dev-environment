# /deploy — Preparar rama para despliegue

Prepara el código para despliegue verificando todos los criterios de calidad.

## Instrucciones

Ejecutar en orden, deteniéndose si algún paso falla:

### Pre-flight checks

```bash
# 1. Verificar rama correcta
git branch --show-current

# 2. Verificar no hay cambios sin commitear
git status

# 3. Verificar que los tests pasan
npm run test

# 4. Verificar build
npm run build

# 5. Verificar linting
npm run lint

# 6. Verificar tipos
npm run typecheck
```

### Si todos los checks pasan

1. Crear un resumen de los cambios en este deploy
2. Listar los ficheros modificados y su propósito
3. Identificar si hay cambios de base de datos que requieren migración
4. Identificar si hay variables de entorno nuevas que configurar
5. Sugerir el mensaje del PR y los reviewers apropiados

### Si algún check falla

Mostrar el error y proponer la corrección antes de continuar.

## Entorno objetivo

$ARGUMENTS
