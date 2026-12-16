# Casos de prueba

El 15 de diciembre de 2026, Codex ejecutó los 16 casos del apartado 6 del
enunciado en orden, en una misma sesión de MARS 4.5. Las salidas coincidieron
con las ya registradas. La [validación de T10](evidencias/T10.md) incluye
la comparación exacta de la consola. Aquí se omite el prompt `RPN> `.

## Casos obligatorios

El caso 10 conserva los espacios reales. Su representación visible es
`␣␣␣15␣␣␣␣3␣␣␣-␣␣␣`, donde cada `␣` equivale a un espacio.

| Entrada | Salida esperada | Salida obtenida |
| --- | --- | --- |
| `3 4 +` | `Resultado: 7` | `Resultado: 7` |
| `9 4 -` | `Resultado: 5` | `Resultado: 5` |
| `4 9 -` | `Resultado: -5` | `Resultado: -5` |
| `2 3 4 * +` | `Resultado: 14` | `Resultado: 14` |
| `5 1 2 + 4 * + 3 -` | `Resultado: 14` | `Resultado: 14` |
| `6 7 * 2 /` | `Resultado: 21` | `Resultado: 21` |
| `100 7 /` | `Resultado: 14` | `Resultado: 14` |
| `8 3 - 2 * 7 /` | `Resultado: 1` | `Resultado: 1` |
| `1 2 3 4 5 + + + +` | `Resultado: 15` | `Resultado: 15` |
| <pre>   15    3   -   </pre> | `Resultado: 12` | `Resultado: 12` |
| `2147483647 0 +` | `Resultado: 2147483647` | `Resultado: 2147483647` |
| `7 0 /` | `Error: division por cero` | `Error: division por cero` |
| `3 +` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `3 4` | `Error: expresion incompleta` | `Error: expresion incompleta` |
| `3 4 #` | `Error: operador invalido '#'` | `Error: operador invalido '#'` |
| `q` | `Fin del programa.` | `Fin del programa.` |

## Casos adicionales

En [T09](evidencias/T09.md) se repitió `3 4 #` y se añadió `3 4 +x` para
comprobar qué carácter se informa cuando los dos caracteres son distintos.
En T10 se repitió `3 4 +x` y se comprobó la división negativa inmediatamente
después, antes de cerrar la sesión con `q`.

| Entrada | Salida esperada | Salida obtenida |
| --- | --- | --- |
| `+` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `3 4 + +` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `++` | `Error: operador invalido '+'` | `Error: operador invalido '+'` |
| `3 4 ++` | `Error: operador invalido '+'` | `Error: operador invalido '+'` |
| `3 4 #` | `Error: operador invalido '#'` | `Error: operador invalido '#'` |
| `8 3 3 - /` | `Error: division por cero` | `Error: division por cero` |
| `3 4 5 +` | `Error: expresion incompleta` | `Error: expresion incompleta` |
| `3 4 +x` | `Error: operador invalido '+'` | `Error: operador invalido '+'` |
| `2 9 - 3 /` | `Resultado: -2` | `Resultado: -2` |
