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

RF1 a RF8 y los 16 casos oficiales describen la base validada en T10.
T11 amplía RF3 a RF8 solo en los casos indicados en su sección.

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
representa un espacio. Las salidas obtenidas se registran en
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

### T11. Cinco extensiones seleccionadas

El apartado 10 permite optar a un punto por cada grupo implementado, probado
y documentado, con un máximo de cinco. Las [salidas obtenidas](../tests/casos.md)
se contrastaron con estos criterios de aceptación.

| Grupo | Dado | Cuando | Entonces |
| --- | --- | --- | --- |
| T11.1 AND y OR | Dos enteros de 32 bits | Se evalúan `12 10 &` y `12 10 \|` | Se obtiene `Resultado: 8` y `Resultado: 14`, respectivamente. |
| T11.2 Resto | Dos enteros con divisor distinto de cero | Se evalúan `17 5 %` y `0 17 - 5 %` | Se obtiene 2 y −2. El resto distinto de cero tiene el signo del dividendo. |
| T11.2 Divisor cero | Dos operandos, con cero en el tope | Se evalúa `8 0 %` | Se informa el error 3 y se puede ingresar otra expresión. |
| T11.3 NOT y cambio de signo | Un valor en el tope | Se evalúan `5 ~`, `5 n` y `0 n` | Se obtiene −6, −5 y 0. Cada operador reemplaza solo el tope. |
| T11.4 Duplicar | Un valor y espacio para otro | Se evalúa `7 d +` | La pila pasa de [7] a [7, 7] y el resultado es 14. Con `7 d` quedan dos valores y corresponde el error 4. |
| T11.4 Intercambiar | Dos valores con el tope a la derecha | Se evalúa `3 8 s -` | [3, 8] pasa a [8, 3] y la resta da 5. Los demás elementos conservan su posición. |
| T11.5 Signo y resta | Tokens separados por espacios | Se evalúan `-7 2 *`, `7 -2 -` y `7 2 -` | Se obtiene −14, 9 y 5. Solo el menos unido a un dígito inicia un literal negativo. |
| T11.5 Límites | Un literal decimal con signo opcional `-` | Se ingresan `-2147483648`, `2147483647` y `-0` | Se aceptan ambos extremos del intervalo y se imprime 0 para `-0`. |

**Reglas comunes.** Se comprueba la cantidad antes de retirar valores.
`&`, `|`, `%` y `s` requieren dos. `~`, `n` y `d` requieren uno. Con menos
valores se aplica el error 1. Un token como `nn`, `--` o `-x` conserva el
error 2 con su primer carácter. Se mantienen los cuatro mensajes originales,
la recuperación, la línea exacta `q` y la exigencia de un único resultado.

**Dos protecciones aprobadas.** El apartado 10 da los textos
de estos errores opcionales. Los códigos internos y su aplicación limitada
a los siguientes casos son decisiones del proyecto.

| Dado | Cuando | Entonces |
| --- | --- | --- |
| Una pila de 64 enteros | Se intenta duplicar el tope o apilar otro literal | Código 5, `Error: desbordamiento de pila`. Se conserva la pila sin escribir fuera de ella. |
| Un literal fuera del rango con signo | Se ingresa `2147483648` o `-2147483649` | Código 6, `Error: numero invalido`. Se descarta la expresión sin apilar un valor truncado. |

Ambas rutas vuelven al prompt. No se solicita una sexta bonificación.
Siguen fuera del alcance los diagnósticos generales de línea vacía, números
mal formados y desbordamiento aritmético, y el modo de pruebas integrado.
Como en T10, se suponen resultados representables en 32 bits con signo.
Esto excluye negar el entero mínimo con `n` o dividirlo entre −1 con `/`.

## 2. Plan técnico (cómo)

Bryan Alcarruz aprobó el diseño técnico de T03 el 15 de diciembre de 2026.
Los contratos siguen los apartados 5.1 y 5.2 del enunciado. La distribución
de registros y los marcos son decisiones de diseño del proyecto.
Las secciones 2.1 a 2.6 documentan la base. Bryan aprobó el 15 de diciembre
de 2026 los cambios de 2.7, los códigos 5 y 6 y el plan de pruebas incremental.

### 2.1. Arquitectura y contratos

`main` se encarga de la consola. Llama una vez a `init_tabla` y una vez a
`evaluar` por expresión. Solo `evaluar` coordina la conversión y las operaciones
de pila. Los bloques `op_suma`, `op_resta`, `op_mult`, `op_div` y `op_invalido`
pertenecen a `evaluar` y comparten su marco.

| Procedimiento | Propósito | Argumentos | Retorno | Tipo |
| --- | --- | --- | --- | --- |
| `main` | Leer líneas, mostrar respuestas y terminar con `q`. | Ninguno | Ciclo interactivo (RF1), sin valor de retorno. | No hoja |
| `init_tabla` | Preparar las 96 direcciones de salto. | Ninguno | Ninguno. Modifica la tabla en memoria. | Hoja |
| `parse_numero` | Convertir una secuencia decimal con `lb`. | `$a0` apunta al primer dígito. | `$v0` contiene el entero y `$v1` apunta al primer carácter posterior al número. | Hoja |
| `push` | Apilar un entero. | `$a0` contiene el valor. | Ninguno. Actualiza la pila y su contador. | Hoja |
| `pop` | Retirar el tope si existe. | Ninguno | `$v1 = 0` y valor en `$v0` si hay éxito. Con pila vacía, `$v1 = 1` y se ignora `$v0`. | Hoja |
| `evaluar` | Evaluar una expresión sin imprimir. | `$a0` apunta al inicio de la cadena. | `$v0` contiene el resultado si `$v1 = 0`. Los códigos de error en `$v1` van de 1 a 4. | No hoja |

**Carácter inválido.** Se usará `$v0` para devolver el primer byte
del token cuando `$v1 = 2`. En ese caso no hay resultado aritmético. Así,
`main` puede imprimir el carácter sin un tercer registro de retorno ni una
variable global. En los errores 1, 3 y 4, `main` ignora `$v0`.

### 2.2. Mapa de memoria

En `.data`, los desplazamientos se cuentan desde el inicio del búfer, alineado
a 4 bytes. Las estructuras de palabras comienzan en múltiplos de 4. Las cadenas
quedan al final para que su longitud no altere esa alineación.

| Zona | Desplazamiento en bytes | Tamaño | Contenido |
| --- | --- | --- | --- |
| `buffer` | 0–127 | 128 bytes | Línea de entrada y terminador. |
| `pila_rpn` | 128–383 | 256 bytes | 64 enteros de 32 bits. |
| `cantidad` | 384–387 | 4 bytes | Número de elementos activos, de 0 a 64. |
| `jump_table` | 388–771 | 384 bytes | 96 direcciones de 4 bytes. |
| Mensajes | Desde 772 | Variable | Prompt, prefijo de resultado, errores, comillas, salto de línea y despedida. Cadenas terminadas en cero. |
| Stack del sistema | Relativo a `$sp`, fuera de `.data` | 16 bytes por marco no hoja | Registros preservados y dirección de retorno. |

El elemento de índice `i` ocupa la dirección `base(pila_rpn) + 4 × i`.
Con `n = cantidad`, `push` escribe en el índice `n` y luego incrementa el
contador. Requiere `n < 64`, garantizado por las entradas obligatorias.
`pop` comprueba primero si `n = 0`. Si está vacía, devuelve el error sin
leer ni decrementar. En otro caso decrementa el contador y lee en el nuevo
índice. Por ejemplo, con tres elementos, el tope está a 8 bytes de la base.
Reiniciar el contador basta para descartar una expresión anterior.

### 2.3. Registros y marcos del stack

La tabla indica las escrituras previstas en cada procedimiento. Tras una
llamada con `jal`, el llamador considera reemplazables los registros `$t`,
`$a` y `$v`. Solo usa los retornos definidos por el contrato correspondiente.

| Procedimiento | Registros modificados y uso | Marco |
| --- | --- | --- |
| `main` | `$a0–$a1` y `$v0` para la consola y argumentos, `$t0–$t1` para reconocer `q`, `$s0` para el valor o carácter y `$s1` para el código. Preserva `$ra` y ajusta `$sp`. | 16 bytes |
| `init_tabla` | `$t0` para la dirección de escritura, `$t1` para el destino y `$t2` para contar entradas. | 0 bytes |
| `parse_numero` | `$v1` como cursor, `$v0` como acumulador, `$t0` para el dígito y `$t1–$t2` para formar el producto por diez mediante desplazamientos. | 0 bytes |
| `push` | `$t0` para la cantidad, `$t1` para el desplazamiento y `$t2` para la dirección. | 0 bytes |
| `pop` | `$t0–$t2` como en `push`, `$v0` para el valor y `$v1` para el estado. | 0 bytes |
| `evaluar` | `$s0` para el cursor y `$s1` para `b`. `$t0–$t3` para carácter, siguiente byte, índice y destino. `$a0` para argumentos, `$v0–$v1` para retornos, `HI/LO` para la aritmética. Preserva `$ra` y ajusta `$sp`. | 16 bytes |

Cada procedimiento no hoja reserva su propio marco al entrar. Respecto del
nuevo `$sp`, guarda `$s0` en +0, `$s1` en +4 y `$ra` en +8. Son 12 bytes
útiles y 4 de relleno en +12 para que el tamaño sea múltiplo de 8. El máximo
previsto es 32 bytes con `main` y `evaluar` activos. Las hojas usan registros
volátiles y devuelven el control con `jr $ra` sin mover `$sp`.

Cada `jal` reemplaza `$ra`. Por eso `evaluar` guarda la dirección de regreso a
`main` antes de llamar a las hojas. Todas sus salidas pasan por un epílogo que
restaura `$s0`, `$s1`, `$ra` y el valor inicial de `$sp` sin alterar el par
de retorno. `main` reserva su marco una sola vez y lo libera al salir del ciclo.

### 2.4. Tabla de saltos

Al iniciar, `init_tabla` escribe la dirección de `op_invalido` en las 96
entradas. Luego vuelve a la base de la tabla y reemplaza solo cuatro destinos.
Se cubren los códigos ASCII de 32 a 127 inclusive, según los anexos C y D.

| Operador | ASCII | Índice (ASCII − 32) | Desplazamiento en bytes | Destino |
| --- | --- | --- | --- | --- |
| `*` | 42 | 10 | 40 | `op_mult` |
| `+` | 43 | 11 | 44 | `op_suma` |
| `-` | 45 | 13 | 52 | `op_resta` |
| `/` | 47 | 15 | 60 | `op_div` |

Para un token no numérico de un carácter, se calcula `i = ASCII − 32`.
Si `i < 0` o `i >= 96`, se va a `op_invalido` sin consultar memoria de la
tabla. En caso contrario, `lw` lee la dirección guardada en
`base(jump_table) + 4 × i` y `jr` salta a esa dirección sin cambiar `$ra`.
Los operadores se seleccionan exclusivamente por la tabla. Tras apilar el
resultado, cada bloque válido vuelve al ciclo con `j`.

### 2.5. Flujo de `evaluar`

El cursor conserva la posición del token hasta identificarlo. Por ejemplo,
`++` debe informar el error 2 con el carácter `+`, incluso con la pila vacía.
Solo un operador válido exige comprobar si hay dos operandos. Para un número,
`parse_numero` acumula `valor × 10 + (dígito ASCII − 48)` hasta el primer
carácter no decimal. Antes de llamar a `push`, se copia el nuevo cursor de
`$v1` a `$s0` y el valor de `$v0` a `$a0`.

En el pseudocódigo, `salir(valor, código)` prepara `$v0` y `$v1` y transfiere
el control al epílogo común. `fin` representa tanto `\n` como `\0`.

```text
evaluar(cadena)
    guardar el marco
    cantidad ← 0
    cursor ← cadena
    repetir
        saltar espacios a partir del cursor
        c ← byte actual
        si c es fin, terminar el ciclo

        si c es un dígito decimal
            (valor, siguiente) ← parse_numero(cursor)
            cursor ← siguiente
            push(valor)
            continuar

        si el byte siguiente no es espacio ni fin, ir a op_invalido
        i ← ASCII(c) − 32
        si i < 0 o i >= 96, ir a op_invalido
        destino ← leer palabra en base(jump_table) + 4 × i
        saltar a destino

        op_invalido
            salir(ASCII(c), 2)

        en cada bloque aritmético seleccionado por la tabla
            si cantidad < 2, salir(0, 1)
            b ← valor de pop() guardado en $s1
            a ← valor de pop() disponible en $v0
            solo en op_div, si b = 0, salir(0, 3)
            calcular a op b y pasar el resultado a push
            avanzar el cursor un carácter
            volver al inicio del ciclo

    si cantidad > 1, salir(0, 4)
    si cantidad = 0, salir(0, 1)
    salir(valor de pop(), 0)

epílogo común
    restaurar registros y liberar el marco
    regresar a main con el valor y el código
```

La comprobación previa de `cantidad` garantiza que ambos `pop` tengan éxito.
El segundo sobrescribe `$v0`, por eso se guarda `b` en `$s1` antes de llamarlo.
Con `4 9 -`, primero sale 9 y después 4. Se calcula `4 - 9`, que da −5.
En `op_div` se comprueba el divisor antes de `div` y se toma el cociente de
`LO`, truncado hacia cero. El diagrama distingue la ruta de división porque
solo ese bloque comprueba el divisor. La tabla ya seleccionó la operación.

Si al final hay cero valores, se reutilizará el error 1 como resguardo
para evitar leer la pila vacía. El enunciado excluye las líneas vacías de las
pruebas obligatorias. El mensaje específico para ellas sigue siendo opcional.

```mermaid
flowchart TD
    A["Guardar marco, iniciar cursor y poner cantidad en cero"] --> B["Saltar espacios y leer carácter"]
    B --> C{"¿Fin de línea o de cadena?"}
    C -->|Sí| F{"¿Cuántos valores quedan?"}
    F -->|Uno| OK["pop final y código 0"]
    F -->|Más de uno| E4["Error 4"]
    F -->|Cero| E1["Error 1"]
    C -->|No| D{"¿Dígito?"}
    D -->|Sí| N["parse_numero, actualizar cursor y apilar"]
    N --> B
    D -->|No| V{"¿Token de un carácter e índice entre 0 y 95?"}
    V -->|No| E2["op_invalido · primer carácter y error 2"]
    V -->|Sí| J["Leer dirección con lw y saltar con jr"]
    J -->|op_invalido| E2
    J -->|Bloque aritmético| P{"¿Hay al menos dos valores?"}
    P -->|No| E1
    P -->|Sí| R["Extraer y guardar b, luego extraer a"]
    R -->|op_div| Z{"¿b es cero?"}
    Z -->|Sí| E3["Error 3"]
    Z -->|No| O["Calcular a op b, apilar y avanzar"]
    R -->|Otros bloques válidos| O
    O --> B
    OK --> S["Preparar retornos, restaurar registros y liberar marco"]
    E1 --> S
    E2 --> S
    E3 --> S
    E4 --> S
    S --> T["Regresar a main"]
```

### 2.6. Ciclo interactivo de `main`

1. Reservar el marco y llamar a `init_tabla` una vez.
2. Imprimir `RPN> ` con la syscall 4. Leer con la syscall 8, la dirección
   de `buffer` en `$a0` y 128 en `$a1`.
3. Antes de omitir espacios, comprobar que el primer byte sea `q` y el segundo
   sea `\n` o `\0`. Solo entonces imprimir `Fin del programa.`, restaurar el
   marco y terminar con la syscall 10. Una línea como `q 2` pasa a evaluación.
4. Pasar la dirección del búfer a `evaluar`. Al regresar, copiar inmediatamente
   `$v0` a `$s0` y `$v1` a `$s1`. Preparar una syscall sustituye el contenido
   de `$v0` por el número de servicio.
5. Con código 0, imprimir `Resultado: ` y el entero de `$s0` con las syscalls
   4 y 1. Para los códigos 1 a 4, usar los mensajes exactos de la sección 1.
   En el error 2, imprimir el prefijo hasta la comilla de apertura, el carácter
   de `$s0` con la syscall 11 y la comilla de cierre.
6. Completar la línea y volver al paso 2, incluso después de un error.

### 2.7. Cambios técnicos aprobados para T11

**Despacho.** Se conservan las 96 palabras de `jump_table`, la validación
de rango y el salto indirecto con `lw` y `jr`. En cada etapa, `init_tabla`
incorpora los destinos indicados, todos internos a `evaluar`. Al final
hay 11 operadores y 85 entradas hacia `op_invalido`. Los desplazamientos
en bytes equivalen a cuatro veces el índice.

| Token | ASCII | Índice | Bytes | Destino | Acción |
| --- | ---: | ---: | ---: | --- | --- |
| `&` | 38 | 6 | 24 | `op_and` | `and` sobre los 32 bits de ambos valores. |
| `\|` | 124 | 92 | 368 | `op_or` | `or` sobre ambos valores. |
| `%` | 37 | 5 | 20 | `op_mod` | `div` con signo y `mfhi` para el resto. |
| `~` | 126 | 94 | 376 | `op_not` | `nor` del tope con `$zero`. |
| `n` | 110 | 78 | 312 | `op_neg` | `subu` para restar el tope de cero. |
| `d` | 100 | 68 | 272 | `op_dup` | Duplicar el tope. |
| `s` | 115 | 83 | 332 | `op_swap` | Intercambiar los dos valores superiores. |

**Operandos y registros.** Cada destino comprueba su mínimo de operandos
antes del primer `pop`. Los binarios conservan `b` en `$s1` al extraer
`a`. En `%`, si `b = 0` se devuelve el error 3 antes de `div`. Si `b = -1`,
el resto es siempre cero y se evita la división del entero mínimo
entre −1. Los unarios hacen un `pop` y un `push`. Cada operación consume
el token una sola vez y vuelve al ciclo.

- Para `d`, comprobar primero que `1 ≤ cantidad < 64`. Extraer el tope,
  conservarlo en `$s1` y apilarlo dos veces. Comprobar también la capacidad
  antes de apilar un literal. Las operaciones restantes no aumentan el tamaño.
- Para `s`, extraer `b` y `a`, guardarlos en `$s1` y `$s2` y apilar primero
  `b` y después `a`. Así se reutilizan los procedimientos de pila sin depender
  de registros temporales tras `jal`. Solo `evaluar` guarda y restaura
  `$s2` en los 4 bytes de relleno de `12($sp)`. El marco sigue midiendo
  16 bytes. Todas las salidas comparten el epílogo.

**Literales negativos.** Al inicio de un token, `evaluar` distingue
`-` seguido inmediatamente de un dígito. Esta comprobación solo reconoce
la sintaxis numérica. El token `-` independiente sigue la ruta habitual
de la tabla hacia `op_resta`. No se usan comparaciones para seleccionar
operadores.

1. Mantener `$s0` en el inicio del token. Pasar a `parse_numero` la dirección
   del primer dígito, después del signo si lo hay. Conservar su carácter de
   hoja, la lectura con `lb` y el producto por diez mediante desplazamientos.
2. Ampliar el acumulador a magnitudes sin signo hasta 2147483648. Antes
   de incorporar cada dígito, rechazar el valor acumulado si es mayor que
   214748364, o si es igual y el dígito supera 8. Usar comparación sin signo
   para impedir que una magnitud grande vuelva a parecer pequeña.
3. En éxito, devolver la magnitud en `$v0` y el cursor siguiente en `$v1`.
   Se reserva `$v1 = 0` como dirección nula en caso de exceso de
   magnitud. `evaluar` comprueba este retorno antes de usar el cursor y
   devuelve el código 6 a `main` si corresponde.
4. Volver a leer el signo mediante `$s0`. Sin signo, rechazar 2147483648.
   Con signo, exigir espacio, LF o NUL al final de los dígitos para que
   `-7x` conserve el error 2 con `-`. Si el literal lleva signo menos,
   calcular cero menos la magnitud con `subu`. Para `-2147483648` se
   obtiene `0x80000000` sin excepción.
   Avanzar al cursor devuelto y apilar el valor.

**Mensajes.** Se añadieron dos cadenas
al final de `.data` y dos casos explícitos en `main` para los códigos 5 y 6.
Se conservan las posiciones del búfer, la pila, el contador y la tabla.

## 3. Tareas de implementación

El plan sigue Spec Driven Design (SDD). Los commits identificarán la tarea
correspondiente. T11 es opcional y no condiciona la entrega obligatoria.

| Tarea y alcance | Requisitos | Depende de | Criterio de finalización | Estado |
| --- | --- | --- | --- | --- |
| T01. Inicialización del repositorio | §7.1, §9 | — | Estructura inicial y plantillas versionadas. | Completada (`cba45d8`) |
| T02. Especificación funcional y casos de prueba | RF1–RF8, §6 | T01 | Ocho requisitos con criterios de aceptación y 16 casos transcritos con salidas esperadas. | Completada (`f9f4774`) |
| T03. Diseño técnico y planificación SDD | §5, §9 | T02 | Contratos, memoria, registros, despacho, flujo y tareas revisados por el estudiante antes de implementar. | Completada |
| T04. Preparación del entorno Java y MARS | §5.4, anexo A | T01 | Java disponible y ejemplo del anexo ensamblado y ejecutado en MARS 4.5 con la configuración predeterminada. | [Completada](../README.md#t04-comprobación-del-entorno-en-powershell) |
| T05. Lectura interactiva y conversión ASCII | RF1–RF4 | T03, T04 | Se muestra el prompt, se reconoce solo la línea exacta `q` y se comprueba el valor y el cursor tras convertir `0`, números de varias cifras y `2147483647`. | [Completada](../tests/evidencias/T05.md) |
| T06. Pila de operandos | RF5 | T05 | Se verifica el orden de extracción inverso al de inserción, la capacidad de 64 enteros y el retorno de `pop` vacío sin alterar el contador. | [Completada](../tests/evidencias/T06.md) |
| T07. Tabla de saltos | RF7, §5.3 | T05 | Se comprueban cuatro destinos aritméticos, 92 inválidos, límites del índice y despacho con `lw` y `jr`. | [Completada](../tests/evidencias/T07.md) |
| T08. Evaluación y operadores aritméticos | RF3–RF8 | T06, T07 | Los casos 1–11 producen el valor esperado. Se respetan el orden de operandos, el truncamiento y la protección previa a la división. | [Completada](../tests/evidencias/T08.md) |
| T09. Manejo de errores | RF1, RF8, §4.1 | T08 | Casos 12–15 con texto exacto, token inválido detectado antes de retirar operandos y siguiente expresión independiente, sin excepción. | [Completada](../tests/evidencias/T09.md) |
| T10. Pruebas obligatorias y adicionales | RF1–RF8, §6 | T09 | Registrar las 16 salidas reales en [casos.md](../tests/casos.md), resolver diferencias y comprobar además tokens largos, cociente negativo, recuperación y balance de `$sp`. | [Completada](../tests/evidencias/T10.md) |
| T11. Extensiones opcionales | §10 | T10 | Cinco grupos seleccionados. Aplicar el plan de regresión tras cada subtarea. | [Completada](../tests/evidencias/T11.md) |
| T11.1. AND y OR | RF5–RF8 | T10 | Verificar ambos operadores, sus destinos y la falta de operandos. | Completada |
| T11.2. Resto | RF5–RF8 | T11.1 | Comprobar signo del resto, divisor cero y divisor −1. | Completada |
| T11.3. Operadores unarios | RF5–RF8 | T11.2 | Comprobar complemento, negación y pila vacía. | Completada |
| T11.4. Operaciones de pila | RF5–RF8 | T11.3 | Verificar orden, capacidad, contador y preservación de `$s2`. | Completada |
| T11.5. Literales negativos | RF3–RF5, RF8 | T11.4 | Distinguir signo y resta. Verificar ambos límites, valores fuera de rango y cursor. | Completada |
| T12. Documentación y bitácora | §7.2, §8.1, §9 | T10 | README con ejecución, sesión real, memoria, despacho y limitaciones. Bitácora con al menos cuatro entradas reales, un error de IA detectado y corregido por el estudiante y reflexión de hasta 10 líneas. | Pendiente |
| T13. Revisión final y entrega | §7, §11–13 | T12 | Verificar acceso público, nombre, seis o más commits en al menos dos días, código explicable y ejecución final. Confirmar el tag `entrega-final` y el envío del enlace por Classroom dentro del plazo. | Pendiente |

### Verificación de T11

Tras cada grupo se ejecutaron en MARS 4.5 los 16 casos oficiales en una
sesión y las pruebas acumuladas de las extensiones en otra. Se comprobaron
la recuperación tras errores, los destinos de la tabla, los registros y
el balance de `$sp`. La capacidad de 64 elementos se verificó también con
la pila precargada en MARS, sin ampliar el búfer original.

Las [salidas por caso](../tests/casos.md) y las [evidencias de T11](../tests/evidencias/T11.md)
distinguen las pruebas de consola de las comprobaciones internas de Codex.

### Plazo de entrega

El plazo del enunciado para el tag y el enlace es el 16 de diciembre de 2026
a las 23:59. La planificación no autoriza publicar ni enviar la entrega.
