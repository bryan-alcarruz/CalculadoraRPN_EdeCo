## 1. Especificación (qué)

### Objetivo y alcance

Evaluar expresiones aritméticas en notación polaca inversa (RPN) desde la
consola de MARS 4.5. Cada línea es independiente y produce un resultado entero
o un mensaje de error. La línea exacta `q` termina la sesión.

En RPN, el operador viene después de sus operandos. Se lee de izquierda a
derecha y se apila cada número. Un operador retira primero el tope `b` y luego
`a`, calcula `a op b` y apila el resultado. Así, `4 9 -` representa `4 - 9`.
Al terminar una expresión válida queda un solo valor.

### Requisitos funcionales y criterios de aceptación

| Requisito | Dado | Cuando | Entonces |
| --- | --- | --- | --- |
| RF1. Ciclo interactivo | Una sesión que muestra `RPN> ` (con un espacio final) | Se ingresa una línea | Tras un resultado o error se vuelve a mostrar el prompt. Solo la línea exacta `q` imprime `Fin del programa.` y termina con la syscall 10. |
| RF2. Lectura | Una línea leída con la syscall 8 en un búfer de 128 bytes | Aparece el primer `\n` o `\0` | La expresión termina antes de ese carácter. |
| RF3. Tokens | Una expresión con uno o más espacios entre tokens | Se separan los números y operadores | Se ignoran espacios iniciales, finales y repetidos. Cada número contiene uno o más dígitos decimales y cada operador ocupa un carácter. |
| RF4. Conversión ASCII | Un número entre `0` y `2147483647` | Se leen sus dígitos con `lb` en un procedimiento propio | Se obtiene el entero decimal y la posición siguiente al número, sin usar la syscall 5. |
| RF5. Pila de operandos | Una pila vacía al comenzar cada expresión | Se apilan o retiran valores mediante `push` y `pop` | Sale primero el último valor apilado. La pila admite 64 enteros en el segmento de datos y es independiente del stack del sistema. |
| RF6. Operaciones | Dos operandos `a` y `b`, con `b` en el tope | Se lee `+`, `-`, `*` o `/` | Se apila `a + b`, `a - b`, `a * b` o `a / b`, respectivamente. La división entera trunca hacia cero. Si el divisor es cero, se informa el error 3. |
| RF7. Despacho | Un token de operador | Se selecciona su rutina | Se valida el rango del índice derivado del ASCII, se carga la dirección desde la tabla con `lw` y se salta con `jr`. Un índice fuera de rango se rechaza sin acceder a la tabla. |
| RF8. Salida | Una expresión distinta de la orden de salida | Finaliza la evaluación | Si queda un solo valor y no hubo error, se imprime `Resultado: N`, con `N` entero con signo. Si hay error, se imprime solo el mensaje correspondiente y se continúa sin excepciones en MARS. |

### Errores obligatorios

Los mensajes se imprimen sin tildes. En el código 2, `X` se sustituye por el
primer carácter del token y se conservan las comillas simples.

| Código | Condición | Mensaje exacto |
| --- | --- | --- |
| 1 | Un operador binario válido encuentra menos de dos valores. | `Error: pila insuficiente` |
| 2 | El token no numérico es desconocido o tiene más de un carácter. | `Error: operador invalido 'X'` |
| 3 | El divisor es cero. | `Error: division por cero` |
| 4 | Queda más de un valor al terminar la expresión. | `Error: expresion incompleta` |

### Restricciones y casos límite

- Los literales son enteros no negativos de 32 bits con signo. Se admiten
  resultados negativos, incluso intermedios. Un número solo ya es una expresión válida.
- Las pruebas obligatorias suponen líneas no vacías, números bien formados
  si el token empieza con un dígito, hasta 64 valores simultáneos y operaciones
  sin desbordamiento aritmético.
- El programa completo debe ensamblar y ejecutarse desde `src/rpn.asm` en
  MIPS32 con la configuración predeterminada de MARS 4.5. Se permiten sus
  pseudoinstrucciones y se excluyen bibliotecas externas y macros de terceros.
- Se deben respetar la convención de llamada MIPS y los contratos de `main`,
  `parse_numero`, `push`, `pop` y `evaluar` del apartado 5.2 del enunciado.
  Se preservan los registros `$s` modificados y el valor inicial de `$sp`.
  Los procedimientos no hoja guardan `$ra`. Cada procedimiento llevará su
  cabecera y se comentarán las líneas no obvias.
- Se permiten comparaciones para distinguir números y validar el rango del
  índice. Se prohíben cadenas de comparaciones para elegir el operador.

### Casos de prueba obligatorios

La numeración sigue el apartado 6 del enunciado. En el caso 10, cada `␣`
representa un espacio. Las salidas obtenidas se registrarán en
[tests/casos.md](../tests/casos.md).

| N.º | Entrada | Salida esperada |
| --- | --- | --- |
| 1 | `3 4 +` | `Resultado: 7` |
| 2 | `9 4 -` | `Resultado: 5` |
| 3 | `4 9 -` | `Resultado: -5` |
| 4 | `2 3 4 * +` | `Resultado: 14` |
| 5 | `5 1 2 + 4 * + 3 -` | `Resultado: 14` |
| 6 | `6 7 * 2 /` | `Resultado: 21` |
| 7 | `100 7 /` | `Resultado: 14` |
| 8 | `8 3 - 2 * 7 /` | `Resultado: 1` |
| 9 | `1 2 3 4 5 + + + +` | `Resultado: 15` |
| 10 | `␣␣␣15␣␣␣␣3␣␣␣-␣␣␣` | `Resultado: 12` |
| 11 | `2147483647 0 +` | `Resultado: 2147483647` |
| 12 | `7 0 /` | `Error: division por cero` |
| 13 | `3 +` | `Error: pila insuficiente` |
| 14 | `3 4` | `Error: expresion incompleta` |
| 15 | `3 4 #` | `Error: operador invalido '#'` |
| 16 | `q` | `Fin del programa.` |

### Extensiones opcionales

El apartado 10 propone operaciones bit a bit (`&`, `|`), resto (`%`), operadores
unarios (`~`, `n`), operaciones de pila (`d`, `s`), literales negativos,
errores por línea vacía, número mal formado o pila llena, detección de
desbordamiento aritmético y un modo de pruebas automáticas. Ninguna extensión
forma parte del alcance obligatorio. Todo operador que se agregue deberá usar
la tabla de saltos.

## 2. Plan técnico (cómo)

Contenido pendiente de elaboración y aprobación por el estudiante.

## 3. Tareas de implementación

| Tarea | Alcance | Estado |
| --- | --- | --- |
| T01 | Inicializar la estructura y la documentación del repositorio. | Completada (`cba45d8`) |
| T02 | Especificar RF1 a RF8 y preparar los 16 casos oficiales. | Pendiente de revisión |
