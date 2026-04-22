# Composition model

Composición objetivo:

```text
environment + profile + context + stack + policy
→ generated workspace configuration
```

## Orden de precedencia sugerido

1. `base`
2. `stack`
3. `policy`
4. `profile`
5. `context`
6. `composition` overrides

## Regla práctica

- El `profile` define comportamiento del entorno asistido.
- El `context` define el sistema a construir.
- El `environment` define el runtime real.
