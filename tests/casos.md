# Casos de prueba

El 16 de diciembre de 2026 se validaron en MARS 4.5 los 16 casos obligatorios
del §6, las 9 pruebas adicionales, las 70 pruebas de extensiones de T11 y los
3 casos de regresión incorporados tras corregir la validación de delimitador
en literales positivos (`3 4+`, `12a`, `12n`). Todas las sesiones terminaron
con código de salida 0 y coincidieron exactamente con las salidas esperadas.
Las tablas omiten el prompt `RPN> `.

La [validación de la base](evidencias/T10.md) y las [pruebas incrementales](evidencias/T11.md)
detallan las comprobaciones anteriores.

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

## Extensiones de T11

Los 16 casos oficiales anteriores se repitieron sin diferencias tras cada
subtarea. Estas 70 filas corresponden a la última ejecución acumulada del
15 de diciembre de 2026. Las entradas de 127 caracteres se describen por
su composición. Las [evidencias](evidencias/T11.md) incluyen las recuperaciones
y las pruebas con la pila precargada.

### T11.1. AND y OR

| Entrada | Salida esperada | Salida obtenida |
| --- | --- | --- |
| `12 10 &` | `Resultado: 8` | `Resultado: 8` |
| `12 10 \|` | `Resultado: 14` | `Resultado: 14` |
| `1 &` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `1 \|` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `0 1 - 12 &` | `Resultado: 12` | `Resultado: 12` |
| `0 1 - 12 \|` | `Resultado: -1` | `Resultado: -1` |
| `15 10 & 1 \|` | `Resultado: 11` | `Resultado: 11` |
| `3 4 &&` | `Error: operador invalido '&'` | `Error: operador invalido '&'` |

### T11.2. Resto

| Entrada | Salida esperada | Salida obtenida |
| --- | --- | --- |
| `17 5 %` | `Resultado: 2` | `Resultado: 2` |
| `0 17 - 5 %` | `Resultado: -2` | `Resultado: -2` |
| `17 0 5 - %` | `Resultado: 2` | `Resultado: 2` |
| `17 0 1 - %` | `Resultado: 0` | `Resultado: 0` |
| `8 0 %` | `Error: division por cero` | `Error: division por cero` |
| `1 %` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `8 3 3 - %` | `Error: division por cero` | `Error: division por cero` |
| `17 5 % 3 +` | `Resultado: 5` | `Resultado: 5` |

### T11.3. Operadores unarios

| Entrada | Salida esperada | Salida obtenida |
| --- | --- | --- |
| `5 ~` | `Resultado: -6` | `Resultado: -6` |
| `5 n` | `Resultado: -5` | `Resultado: -5` |
| `0 n` | `Resultado: 0` | `Resultado: 0` |
| `0 ~` | `Resultado: -1` | `Resultado: -1` |
| `~` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `n` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `nn` | `Error: operador invalido 'n'` | `Error: operador invalido 'n'` |
| `5 3 n +` | `Resultado: 2` | `Resultado: 2` |
| `2147483647 ~` | `Resultado: -2147483648` | `Resultado: -2147483648` |
| `0 ~ 1 %` | `Resultado: 0` | `Resultado: 0` |

### T11.4. Operaciones de pila

| Entrada | Salida esperada | Salida obtenida |
| --- | --- | --- |
| `7 d +` | `Resultado: 14` | `Resultado: 14` |
| `7 d` | `Error: expresion incompleta` | `Error: expresion incompleta` |
| `3 8 s -` | `Resultado: 5` | `Resultado: 5` |
| `d` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `1 s` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `1 3 8 s - +` | `Resultado: 6` | `Resultado: 6` |
| `4 d *` | `Resultado: 16` | `Resultado: 16` |
| `3 8 s 0 %` | `Error: division por cero` | `Error: division por cero` |
| `3 8 s + +` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `3 8 s #` | `Error: operador invalido '#'` | `Error: operador invalido '#'` |
| `3 8 s` | `Error: expresion incompleta` | `Error: expresion incompleta` |
| `1` seguido de 63 tokens `d` | `Error: expresion incompleta` | `Error: expresion incompleta` |

### T11.5. Literales con signo y límites

| Entrada | Salida esperada | Salida obtenida |
| --- | --- | --- |
| `-7 2 *` | `Resultado: -14` | `Resultado: -14` |
| `7 -2 -` | `Resultado: 9` | `Resultado: 9` |
| `7 2 -` | `Resultado: 5` | `Resultado: 5` |
| `-2147483648` | `Resultado: -2147483648` | `Resultado: -2147483648` |
| `2147483647` | `Resultado: 2147483647` | `Resultado: 2147483647` |
| `-0` | `Resultado: 0` | `Resultado: 0` |
| `2147483648` | `Error: numero invalido` | `Error: numero invalido` |
| `-2147483649` | `Error: numero invalido` | `Error: numero invalido` |
| `-17 5 %` | `Resultado: -2` | `Resultado: -2` |
| `-2147483648 -1 %` | `Resultado: 0` | `Resultado: 0` |
| `-2147483648 3 %` | `Resultado: -2` | `Resultado: -2` |
| `-2147483648 2 /` | `Resultado: -1073741824` | `Resultado: -1073741824` |
| `-7x` | `Error: operador invalido '-'` | `Error: operador invalido '-'` |
| `--` | `Error: operador invalido '-'` | `Error: operador invalido '-'` |
| `-x` | `Error: operador invalido '-'` | `Error: operador invalido '-'` |
| `-` | `Error: pila insuficiente` | `Error: pila insuficiente` |
| `-00000002147483648` | `Resultado: -2147483648` | `Resultado: -2147483648` |
| `-17 -5 %` | `Resultado: -2` | `Resultado: -2` |
| `-7 -2 /` | `Resultado: 3` | `Resultado: 3` |
| `-3 n` | `Resultado: 3` | `Resultado: 3` |
| `-1 12 &` | `Resultado: 12` | `Resultado: 12` |
| `-2 1 \|` | `Resultado: -1` | `Resultado: -1` |
| `-2147483648 ~` | `Resultado: 2147483647` | `Resultado: 2147483647` |
| `3 8 s 2147483648` | `Error: numero invalido` | `Error: numero invalido` |
| 127 dígitos `9` | `Error: numero invalido` | `Error: numero invalido` |
| `-` seguido de 126 dígitos `9` | `Error: numero invalido` | `Error: numero invalido` |
| 126 ceros seguidos de `7` | `Resultado: 7` | `Resultado: 7` |
| `-5 d +` | `Resultado: -10` | `Resultado: -10` |
| `-3 -7 s -` | `Resultado: -4` | `Resultado: -4` |
| <pre>  -7   2  *  </pre> | `Resultado: -14` | `Resultado: -14` |
| `-21474836480` | `Error: numero invalido` | `Error: numero invalido` |
| `21474836480` | `Error: numero invalido` | `Error: numero invalido` |
| `3 4+` | `Error: numero invalido` | `Error: numero invalido` |
| `12a` | `Error: numero invalido` | `Error: numero invalido` |
| `12n` | `Error: numero invalido` | `Error: numero invalido` |
