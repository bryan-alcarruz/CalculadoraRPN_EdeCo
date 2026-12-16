## 1. Especificación (qué)

### Objetivo y alcance

Evaluar expresiones de 32 bits en notación polaca inversa (RPN) desde la
consola de MARS 4.5. Cada línea es independiente y produce un resultado entero
o un mensaje de error. La línea exacta `q` termina la sesión.

En RPN, el operador viene después de sus operandos. Se lee de izquierda a
derecha y se apila cada número. Un operador aritmético binario retira primero el tope `b` y luego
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
| 1 | Faltan operandos para un operador válido. | `Error: pila insuficiente` |
| 2 | Se recibió un token que no es un literal ni un operador válido. | `Error: operador invalido 'X'` |
| 3 | El divisor es cero en `/` o `%`. | `Error: division por cero` |
| 4 | Queda más de un valor al terminar la expresión. | `Error: expresion incompleta` |

### Restricciones y casos límite

- En la base, los literales están entre 0 y 2147483647. T11 permite también
  literales negativos hasta −2147483648. Un número solo es una expresión válida.
  Se admiten resultados negativos, incluso intermedios.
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

Bryan aprobó el diseño de T03 y la ampliación de T11 el 15 de diciembre
de 2026. Esta sección describe el [fuente actual](../src/rpn.asm).
El [plan original](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/f7fd09f8ea375b8169f1e55b742c751770827df8) y la [validación de la base](../tests/evidencias/T10.md)
permiten seguir la evolución de cuatro a once operadores. En T11 se reutilizó
la última palabra del marco de `evaluar` y se añadieron los códigos 5 y 6.

### 2.1. Arquitectura y contratos

`main` se encarga de la consola. Llama una vez a `init_tabla` y una vez a
`evaluar` por expresión. Solo `evaluar` coordina la conversión y las operaciones
de pila. Los once destinos y `op_invalido` son bloques de `evaluar` y comparten su marco.

| Procedimiento | Propósito | Argumentos | Retorno | Tipo |
| --- | --- | --- | --- | --- |
| `main` | Leer líneas, mostrar respuestas y terminar con `q`. | Ninguno | Ciclo interactivo (RF1), sin valor de retorno. | No hoja |
| `init_tabla` | Preparar las 96 direcciones de salto. | Ninguno | Ninguno. Modifica la tabla en memoria. | Hoja |
| `parse_numero` | Convertir una secuencia decimal con `lb`. | `$a0` apunta al primer dígito. | `$v0` contiene la magnitud y `$v1` apunta al primer byte no decimal. Si se excede 2147483648, `$v1 = 0` y se ignora `$v0`. | Hoja |
| `push` | Apilar un entero. | `$a0` contiene el valor. | Ninguno. Actualiza la pila y su contador. | Hoja |
| `pop` | Retirar el tope si existe. | Ninguno | `$v1 = 0` y valor en `$v0` si hay éxito. Con pila vacía, `$v1 = 1` y se ignora `$v0`. | Hoja |
| `evaluar` | Evaluar una expresión sin imprimir. | `$a0` apunta al inicio de la cadena. | `$v0` contiene el resultado si `$v1 = 0`. Los códigos de error en `$v1` van de 1 a 6. | No hoja |

**Carácter inválido.** Se usa `$v0` para devolver el primer byte
del token cuando `$v1 = 2`. En ese caso no hay resultado aritmético. Así,
`main` puede imprimir el carácter sin un tercer registro de retorno ni una
variable global. En los errores 1, 3, 4, 5 y 6, `main` ignora `$v0`.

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
contador. Requiere `n < 64`, condición que garantiza `evaluar`.
Se comprueba antes de un literal y de `d`. Los demás operadores liberan
espacio suficiente antes de apilar.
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
| `evaluar` | `$s0` para el cursor, `$s1` para el primer valor extraído y `$s2` para el segundo en `s`. `$t0–$t2` para bytes, cantidad, índice y destino. `$a0` para argumentos, `$v0–$v1` para retornos, `HI/LO` para la aritmética. Preserva `$ra` y ajusta `$sp`. | 16 bytes |

Cada procedimiento no hoja guarda `$s0`, `$s1` y `$ra` en 0, 4 y 8 bytes
desde su nuevo `$sp`. En +12, `main` deja relleno y `evaluar` guarda `$s2`.
Cada marco ocupa 16 bytes. Las hojas regresan con `jr $ra` sin mover `$sp`.
Cuando ambos marcos están activos se usan 32 bytes. El epílogo común de
`evaluar` restaura todos los registros guardados y libera el marco sin
alterar `$v0` ni `$v1`.

### 2.4. Tabla de saltos

`init_tabla` escribe 96 veces la dirección de `op_invalido` y sustituye las
once entradas siguientes. Las 85 restantes conservan el destino de error.

| Operador | ASCII | Índice | Desplazamiento en bytes | Destino |
| --- | ---: | ---: | ---: | --- |
| `%` | 37 | 5 | 20 | `op_mod` |
| `&` | 38 | 6 | 24 | `op_and` |
| `*` | 42 | 10 | 40 | `op_mult` |
| `+` | 43 | 11 | 44 | `op_suma` |
| `-` | 45 | 13 | 52 | `op_resta` |
| `/` | 47 | 15 | 60 | `op_div` |
| `d` | 100 | 68 | 272 | `op_dup` |
| `n` | 110 | 78 | 312 | `op_neg` |
| `s` | 115 | 83 | 332 | `op_swap` |
| `\|` | 124 | 92 | 368 | `op_or` |
| `~` | 126 | 94 | 376 | `op_not` |

El índice es `ASCII − 32`. Se exige que esté entre 0 y 95 antes de cargar
la palabra en `base(jump_table) + 4 × índice`. El par `lw` y `jr` selecciona
el bloque sin alterar `$ra`. Los controles de longitud y de signo distinguen
tokens antes del despacho. El signo de un número no ocupa otra entrada.

### 2.5. Flujo de `evaluar`

El procedimiento reinicia `cantidad` y recorre la línea con `$s0` hasta LF
o NUL. En el diagrama, todos los errores preparan su código antes de pasar
al mismo epílogo que la salida correcta.

```mermaid
flowchart TD
    A["Guardar marco y poner cantidad en cero"] --> B["Saltar espacios"]
    B --> C{"¿LF o NUL?"}
    C -->|Sí| F{"Valores activos"}
    F -->|Uno| OK["pop final y código 0"]
    F -->|Cero| E1["Error 1"]
    F -->|Varios| E4["Error 4"]
    C -->|No| D{"¿Dígito o menos unido a dígito?"}
    D -->|Sí| P["parse_numero desde el primer dígito"]
    P --> R{"¿Magnitud permitida para ese signo?"}
    R -->|No| E6["Error 6"]
    R -->|Sí| S{"¿Sufijo tras literal negativo?"}
    S -->|Sí| E2["Error 2 y primer carácter"]
    S -->|No| T{"¿Hay espacio?"}
    T -->|No| E5["Error 5"]
    T -->|Sí| U["Aplicar signo, actualizar cursor y apilar"] --> B
    D -->|No| V{"¿Un carácter e índice válido?"}
    V -->|No| E2
    V -->|Sí| J["Leer con lw y saltar con jr"]
    J -->|op_invalido| E2
    J -->|Operador| N{"¿Hay suficientes operandos?"}
    N -->|No| E1
    N -->|Sí| K{"¿Duplicar con pila llena?"}
    K -->|Sí| E5
    K -->|No| X["Extraer uno o dos valores"]
    X --> Z{"¿Divisor cero en división o resto?"}
    Z -->|Sí| E3["Error 3"]
    Z -->|No| H["Apilar los valores correspondientes y avanzar"] --> B
    OK --> FIN["Restaurar marco y volver a main"]
    E1 --> FIN
    E2 --> FIN
    E3 --> FIN
    E4 --> FIN
    E5 --> FIN
    E6 --> FIN
```

- **Literales.** `parse_numero` lee con `lb`. Antes de acumular, rechaza
  una magnitud parcial mayor que 214748364 o igual a ese umbral con el
  siguiente dígito mayor que 8. La comparación es sin signo. Multiplica
  por diez con `(x << 3) + (x << 1)`. El retorno nulo en `$v1` señala exceso.
  Una dirección válida permite aplicar el signo con `subu` o rechazar
  2147483648 positivo. En `-7x`, el sufijo provoca el error 2 con `-`.
- **Binarios.** Se retira `b` antes de `a` y se conserva `b` en `$s1`.
  La suma y la resta usan `addu` y `subu`. El producto usa `mul`.
  AND y OR usan `and` y `or`. La división con signo entrega el cociente
  mediante `mflo` y el resto mediante `mfhi`. Para `%` con divisor −1
  se devuelve cero sin ejecutar `div`.
- **Unarios y pila.** `~` usa `nor` con cero y `n` resta el tope de cero.
  `d` comprueba la capacidad antes de retirar y reponer dos veces el tope.
  `s` guarda `b` y `a` en `$s1` y `$s2` para apilar primero `b` y luego `a`.
  El bloque compartido `apilar_resultado` realiza el último `push`.
- **Fin de línea.** Si hay un único valor, el `pop` final ya devuelve
  `$v1 = 0`. El resguardo con cero operandos devuelve 1. No se define un
  mensaje especial para una línea vacía.

### 2.6. Ciclo de `main`

1. Reservar el marco e inicializar la tabla una vez.
2. Mostrar `RPN> ` con el servicio 4 y leer con el 8 en `buffer`.
3. Comprobar `q` seguido de LF o NUL antes de saltar espacios. Si coincide,
   imprimir la despedida, restaurar el marco y terminar con el servicio 10.
4. Llamar a `evaluar` y copiar `$v0` y `$v1` en `$s0` y `$s1` antes de
   preparar la salida. Imprimir el resultado con los servicios 4 y 1, o el
   mensaje de error correspondiente. El servicio 11 imprime un carácter
   para el error 2 o el salto de línea del resultado. Volver al paso 2.

## 3. Tareas de implementación

La especificación funcional de T02 y el diseño de T03 precedieron al primer
fuente de T05. T10 cerró la base. En T11 se aprobó primero la ampliación,
se verificó cada grupo por separado y se publicaron juntos. Los enlaces
identifican las versiones del historial de Git.

| Tarea y alcance | Requisitos | Depende de | Criterio de finalización | Estado | Commit |
| --- | --- | --- | --- | --- | --- |
| T01. Inicialización del repositorio | §7.1, §9 | — | Estructura inicial y plantillas versionadas. | Completada | [cba45d8](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/cba45d8e685170234d9eb443703f2c6501b67e70) |
| T02. Especificación funcional y casos de prueba | RF1–RF8, §6 | T01 | Ocho requisitos con criterios de aceptación y 16 casos transcritos con salidas esperadas. | Completada | [f9f4774](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/f9f477481705fd3a16121de5addb340c47610da7) |
| T03. Diseño técnico y planificación SDD | §5, §9 | T02 | Contratos, memoria, registros, despacho, flujo y tareas revisados por el estudiante antes de implementar. | Completada | [f7fd09f](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/f7fd09f8ea375b8169f1e55b742c751770827df8) |
| T04. Preparación del entorno Java y MARS | §5.4, anexo A | T01 | Java disponible y ejemplo del anexo ensamblado y ejecutado en MARS 4.5 con la configuración predeterminada. | [Completada](../README.md#t04-comprobación-del-entorno-en-powershell) | [e8aa6f9](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/e8aa6f918152d8b34a75c380cf9f11e62da520df) |
| T05. Lectura interactiva y conversión ASCII | RF1–RF4 | T03, T04 | Se muestra el prompt, se reconoce solo la línea exacta `q` y se comprueba el valor y el cursor tras convertir `0`, números de varias cifras y `2147483647`. | [Completada](../tests/evidencias/T05.md) | [5c2317f](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/5c2317fb0036f18ffde8bf62767883e8fac6a96c) |
| T06. Pila de operandos | RF5 | T05 | Se verifica el orden de extracción inverso al de inserción, la capacidad de 64 enteros y el retorno de `pop` vacío sin alterar el contador. | [Completada](../tests/evidencias/T06.md) | [a5c82a7](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/a5c82a774fbcfbad103f0865ed59ee0ea3269969) |
| T07. Tabla de saltos | RF7, §5.3 | T05 | En la versión de T07 se comprueban cuatro destinos aritméticos, 92 inválidos, límites del índice y despacho con `lw` y `jr`. | [Completada](../tests/evidencias/T07.md) | [9911430](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/99114307c4d6d5cf96498f7646b2789dd5b9420a) |
| T08. Evaluación y operadores aritméticos | RF3–RF8 | T06, T07 | Los casos 1–11 producen el valor esperado. Se respetan el orden de operandos, el truncamiento y la protección previa a la división. | [Completada](../tests/evidencias/T08.md) | [94d60ad](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/94d60adaca9102939fefa1cf3b0d037f00f1b012) |
| T09. Manejo de errores | RF1, RF8, §4.1 | T08 | Casos 12–15 con texto exacto, token inválido detectado antes de retirar operandos y siguiente expresión independiente, sin excepción. | [Completada](../tests/evidencias/T09.md) | [290ac60](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/290ac60d55ce9bb30c74ea8782fcc56f5ef12ba2) |
| T10. Pruebas obligatorias y adicionales | RF1–RF8, §6 | T09 | Registrar las 16 salidas reales en [casos.md](../tests/casos.md), resolver diferencias y comprobar además tokens largos, cociente negativo, recuperación y balance de `$sp`. | [Completada](../tests/evidencias/T10.md) | [39ceddf](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/39ceddfa1d817a0dc138d0174e873b1a5911aff3) |
| T11. Extensiones opcionales | §10 | T10 | Cinco grupos con regresión tras cada subtarea. Un solo commit reúne T11.1 a T11.5. | [Completada](../tests/evidencias/T11.md) | [4ea0020](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/4ea00204300614ef73cd67e72551822d6b1666a4) |
| T11.1. AND y OR | RF5–RF8 | T10 | Verificar ambos operadores, sus destinos y la falta de operandos. | Completada | T11 |
| T11.2. Resto | RF5–RF8 | T11.1 | Comprobar signo del resto, divisor cero y divisor −1. | Completada | T11 |
| T11.3. Operadores unarios | RF5–RF8 | T11.2 | Comprobar complemento, negación y pila vacía. | Completada | T11 |
| T11.4. Operaciones de pila | RF5–RF8 | T11.3 | Verificar orden, capacidad, contador y preservación de `$s2`. | Completada | T11 |
| T11.5. Literales negativos | RF3–RF5, RF8 | T11.4 | Distinguir signo y resta. Verificar ambos límites, valores fuera de rango y cursor. | Completada | T11 |
| T12. Documentación y bitácora | §7.2, §8.1, §9 | T11 | README con ejecución, sesión real, memoria, despacho y limitaciones. Bitácora con al menos cuatro entradas reales, un error de IA detectado y corregido por el estudiante y reflexión de hasta 10 líneas. | En revisión personal | — |
| T13. Revisión final y entrega | §7, §11–13 | T12 | Verificar acceso público, nombre, seis o más commits en al menos dos días, código explicable y ejecución final. Confirmar el tag `entrega-final` y el envío del enlace por Classroom dentro del plazo. | Pendiente | — |

### Comprobación de los criterios

| Alcance | Evidencia y resultado |
| --- | --- |
| RF1–RF4 | [Lectura y conversión](../tests/evidencias/T05.md) y [versión integrada](../tests/evidencias/T10.md). Se revisaron `q`, espacios, LF, NUL y avance del cursor. |
| RF5–RF7 | [Pila](../tests/evidencias/T06.md), [tabla original](../tests/evidencias/T07.md) y [operaciones](../tests/evidencias/T08.md). El orden de operandos y el despacho indirecto se mantienen en T11. |
| RF8 y errores 1–4 | Se contrastaron texto, comillas, orden de validación y [recuperación tras errores](../tests/evidencias/T09.md). |
| T11.1–T11.5 | Las [cinco rondas](../tests/evidencias/T11.md) cubren los siete destinos añadidos, ambos extremos de los literales, los códigos 5 y 6, la tabla de 96 palabras y la restauración de `$s2`. |
| Revisión de T12 | El 15 de diciembre de 2026 Codex repitió las [95 filas](../tests/casos.md) con el fuente de T11. Coincidieron los 16 casos oficiales en una sesión y las 9 filas adicionales y 70 de T11 en otra, cerrada con `q`. Se comparó la salida completa, incluido el prompt. |

La [bitácora](../docs/IA.md) distingue estas comprobaciones de las que
corresponden al estudiante. La [guía de defensa](../docs/guia-defensa.md)
propone ejercicios de estudio. La revisión personal y la entrega siguen abiertas.

### Plazo de entrega

El plazo para la etiqueta `entrega-final` y el enlace público por Google
Classroom es el 16 de diciembre de 2026 a las 23:59.
