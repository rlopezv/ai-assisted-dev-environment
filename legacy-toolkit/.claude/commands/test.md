# /test — Generar tests para un fichero o función

Genera tests completos para el código especificado siguiendo las convenciones del proyecto.

## Instrucciones

1. Leer el fichero objetivo y entender su propósito
2. Identificar todos los casos a testear:
   - Caso feliz (happy path)
   - Casos edge (null, undefined, vacío, extremos)
   - Casos de error esperados
   - Interacciones si es un componente React
3. Generar el fichero de test en la ubicación correcta (`__tests__/` junto al fichero)
4. Ejecutar los tests con `npm run test <ruta>` para verificar que pasan
5. Si algún test falla, analizar el error y corregir

## Convenciones obligatorias

- Framework: Vitest + @testing-library/react
- Nombres en español, tiempo condicional
- Estructura Arrange/Act/Assert con comentarios
- Mockear dependencias externas siempre
- `vi.clearAllMocks()` en `beforeEach`

## Fichero a testear

$ARGUMENTS
