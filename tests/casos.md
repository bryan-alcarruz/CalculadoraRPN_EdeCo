# Casos de prueba

Los 16 casos siguen el orden del apartado 6 del enunciado. Completar la salida
obtenida solo después de ejecutar cada caso en MARS. Las capturas opcionales
se guardan en `tests/evidencias/`.

## Casos obligatorios

El caso 10 conserva los espacios reales. Su representación visible es
`␣␣␣15␣␣␣␣3␣␣␣-␣␣␣`, donde cada `␣` equivale a un espacio.

| Entrada | Salida esperada | Salida obtenida |
| --- | --- | --- |
| `3 4 +` | `Resultado: 7` | Pendiente |
| `9 4 -` | `Resultado: 5` | Pendiente |
| `4 9 -` | `Resultado: -5` | Pendiente |
| `2 3 4 * +` | `Resultado: 14` | Pendiente |
| `5 1 2 + 4 * + 3 -` | `Resultado: 14` | Pendiente |
| `6 7 * 2 /` | `Resultado: 21` | Pendiente |
| `100 7 /` | `Resultado: 14` | Pendiente |
| `8 3 - 2 * 7 /` | `Resultado: 1` | Pendiente |
| `1 2 3 4 5 + + + +` | `Resultado: 15` | Pendiente |
| <pre>   15    3   -   </pre> | `Resultado: 12` | Pendiente |
| `2147483647 0 +` | `Resultado: 2147483647` | Pendiente |
| `7 0 /` | `Error: division por cero` | Pendiente |
| `3 +` | `Error: pila insuficiente` | Pendiente |
| `3 4` | `Error: expresion incompleta` | Pendiente |
| `3 4 #` | `Error: operador invalido '#'` | Pendiente |
| `q` | `Fin del programa.` | Pendiente |

## Casos adicionales

| Entrada | Salida esperada | Salida obtenida |
| --- | --- | --- |
