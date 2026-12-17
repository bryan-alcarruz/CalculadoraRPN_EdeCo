# Guía de defensa · Calculadora RPN en MIPS32

Material de estudio sobre [src/rpn.asm](../src/rpn.asm) en el commit
`4ea0020`.
Los números de línea corresponden a esa versión. Los ejercicios son propuestas
de práctica.

**Cómo estudiar.** Resuelve primero una expresión en papel. Luego ubica los
bloques en MARS y predice qué registro o palabra cambiará con cada paso.
Por último, responde las preguntas del final sin mirar el fuente. El apartado
11 del enunciado prevé una defensa de unos 15 minutos y una modificación en
vivo en un máximo de 10 minutos.

## 1. Empezar por la pila

En RPN el operador aparece después de sus operandos. Un **token** es un
número o un operador separado por espacios. La pila sigue el orden LIFO.
El último valor que entra es el primero en salir. Para `4 9 -`, dibuja el
tope a la derecha.

| Token | Acción | Pila activa | `cantidad` |
| --- | --- | --- | ---: |
| Inicio | Reiniciar el contador | [] | 0 |
| `4` | Apilar 4 | [4] | 1 |
| `9` | Apilar 9 | [4, 9] | 2 |
| `-` | Retirar `b = 9`, luego `a = 4` y apilar `a − b` | [−5] | 1 |
| Fin | Retirar el resultado para devolverlo | [] | 0 |

**¿Por qué la pila queda vacía al volver a `main`?** La condición de un único
valor se comprueba antes del último `pop`. Al volver, el resultado está en
`$v0` y el código de éxito en `$v1`.

## 2. De C a MIPS

Un registro guarda 32 bits. Un mismo patrón puede representar un entero con
signo, una magnitud sin signo o una dirección. La memoria se direcciona por
bytes y una palabra ocupa cuatro bytes.

| Registro | Uso en el programa |
| --- | --- |
| `$zero` | Siempre vale cero. Sirve para inicializar, negar o complementar. |
| `$a0`, `$a1` | Argumentos. Por ejemplo, dirección y capacidad al leer la línea. |
| `$v0`, `$v1` | Retornos según el procedimiento. `$v0` también elige el servicio de consola. |
| `$t0–$t2` | Temporales. Una llamada puede reemplazarlos. |
| `$s0` | Cursor en `evaluar`. Resultado o carácter inválido en `main`. |
| `$s1` | Primer operando retirado en `evaluar`. Código de estado en `main`. |
| `$s2` | Segundo valor retirado en `op_swap`. |
| `$sp`, `$ra` | Puntero al marco activo y dirección de retorno. |
| `HI`, `LO` | Después de `div` contienen el resto y el cociente, respectivamente. |

### Instrucciones del fuente y equivalentes conceptuales en C

En la tabla, `x`, `y` y `r` son registros, `p` es una dirección en bytes,
`k` una constante y `L` una etiqueta. Se usa `uint32_t` para representar los
32 bits inferiores sin provocar desbordamiento con signo en C.

| MIPS | Modelo en C | Idea |
| --- | --- | --- |
| `li r, 8` · `la r, buffer` · `move r, x` | `r = 8` · `r = &buffer[0]` · `r = x` | Constante, dirección o copia. |
| `lb r, 0(p)` · `lbu r, 0(p)` | `r = *(int8_t *)p` · `r = *(uint8_t *)p` | Byte con o sin extensión de signo. |
| `lw r, 4(p)` · `sw r, 4(p)` | `r = *(uint32_t *)(p+4)` · `*(uint32_t *)(p+4) = r` | Leer o escribir una palabra alineada. |
| `addu` · `addiu` · `subu` | `(uint32_t)x + y` · `(uint32_t)x + k` · `(uint32_t)x - y` | Suma, suma con inmediato y resta sin excepción por desbordamiento. |
| `sll r, x, k` | `r = (uint32_t)x << k` | Desplazar a la izquierda. Dos bits multiplican el índice por cuatro. |
| `mul r, x, y` | `r = (uint32_t)x * (uint32_t)y` | Parte baja del producto. |
| `div x, y` · `mflo r` · `mfhi r` | `q = x / y` · `r = q` · `r = x % y` | División con signo si el divisor es válido y el cociente representable. |
| `and` · `or` · `nor` | `x & y` · `x \| y` · `~(x \| y)` | Operaciones sobre bits. |
| `slti r, x, 96` | `r = ((int32_t)x < 96)` | Escribe 1 o 0. |
| `beq` · `bne` · `beqz` · `bnez` | `if (x == y) goto L`, `!=` o comparación con cero | Saltos condicionales. |
| `blt` · `bgt` · `bge` · `bltz` | `<` · `>` · `>=` · `< 0` | Comparaciones con signo. |
| `bgtu x, y, L` | `if ((uint32_t)x > (uint32_t)y) goto L` | Comparar magnitudes sin signo. |
| `j L` · `jal L` · `jr r` | `goto L` · llamada · salto a dirección guardada | `jal` actualiza `$ra`. `jr $ra` regresa al llamador. |
| `syscall` | Servicio del simulador según `$v0` | Los argumentos dependen del servicio. |

`.data` y `.text` separan datos e instrucciones. `.align 2` alinea a cuatro
bytes, `.space` reserva bytes, `.word` almacena una palabra, `.asciiz` añade
el terminador cero y `.globl main` expone la etiqueta de entrada. MARS
expande pseudoinstrucciones como `li`, `la`, `move` y algunas ramas. Al avanzar
con F7, una línea puede corresponder a varias instrucciones básicas.

## 3. Entrada, salida y syscalls

En [main, líneas 31–109](../src/rpn.asm#L31-L109), el programa inicializa la
tabla una vez y luego repite lectura, evaluación e impresión.

| `$v0` | Argumentos | Ejemplo conceptual en C o efecto |
| ---: | --- | --- |
| 4 | `$a0` apunta a una cadena terminada en cero | `fputs(texto, stdout)` |
| 8 | `$a0 = buffer`, `$a1 = 128` | Lectura semejante a `fgets(buffer, 128, stdin)` |
| 1 | `$a0` contiene un entero con signo | `printf("%d", valor)` |
| 11 | `$a0` contiene un carácter | `putchar(c)` |
| 10 | Ninguno | Terminar la ejecución |

Se comprueba `q` seguido de LF (10) o NUL (0) antes de omitir espacios.
Por eso `q 2` pasa a evaluación. Tras `jal evaluar`, `main` copia `$v0` en
`$s0` y `$v1` en `$s1`. Si cargara primero `li $v0, 4` para imprimir el
prefijo, perdería el resultado. Para el error 2 se imprimen el prefijo,
el primer carácter inválido y la comilla final.

## 4. Convertir ASCII sin leer un entero por syscall

En [parse_numero, líneas 346–371](../src/rpn.asm#L346-L371), `$a0` apunta
al primer dígito. Al código ASCII de `'7'` (55) se le resta el de `'0'`
(48) y se obtiene 7. Los dígitos se incorporan uno a uno.

| Byte en `125 7` | Acumulador anterior | Cálculo | Nuevo valor |
| --- | ---: | --- | ---: |
| `1` | 0 | 0 × 10 + 1 | 1 |
| `2` | 1 | 1 × 10 + 2 | 12 |
| `5` | 12 | 12 × 10 + 5 | 125 |
| Espacio | 125 | Termina la conversión | 125 |

`$v0 = 125` y `$v1 = $a0 + 3`. El cursor apunta al espacio. En la expresión
completa `125 7 -` el resultado final es 118.

```c
// Modelo de los registros de retorno. p apunta al primer digito.
uint32_t valor = 0;
while (*p >= '0' && *p <= '9') {
    unsigned digito = *p - '0';
    if (valor > 214748364u || (valor == 214748364u && digito > 8)) {
        p = NULL;
        break;
    }
    valor = (valor << 3) + (valor << 1) + digito;
    ++p;
}
// $v0 = valor, $v1 = p. Si p es NULL, se ignora valor.
```

El producto por diez combina 8 veces y 2 veces el valor. Se comprueba el
límite **antes** de multiplicar. `2147483648` cabe como magnitud sin signo.
El patrón `0x80000000` representa −2147483648 al interpretarlo con signo.
`evaluar` acepta ese extremo solo con `-`. Sin signo, `bltz` detecta el bit
alto y se devuelve el error 6. Si `$v1` es cero, se toma ese mismo error
sin leer la dirección nula.

En `-7` se conserva `$s0` en el signo y se pasa `$s0 + 1` a `parse_numero`.
En `7 2 -` el menos está solo y va a la tabla. En `-7x` el sufijo no es
espacio, LF ni NUL y se devuelve el error 2 con `-`.

## 5. Procedimientos y las dos pilas

Un procedimiento hoja puede volver con `jr $ra` sin hacer otra llamada.
Si va a llamar con `jal`, necesita conservar su propia dirección de
regreso. En este programa, `main` llama a `init_tabla` y `evaluar`.
Dentro de `evaluar` se llama a `parse_numero`, `push` y `pop`.

| Procedimiento | Entrada | Salida que importa al llamador |
| --- | --- | --- |
| `main` | Inicio del programa | Consola y finalización por syscall 10. |
| `init_tabla` | Sin argumentos | Direcciones escritas en memoria. |
| `evaluar` | `$a0` apunta al búfer | `$v1` es el estado. `$v0` es el resultado o el carácter del error 2. |
| `parse_numero` | `$a0` apunta al primer dígito | Magnitud y cursor. Un cursor nulo indica exceso de magnitud. |
| `push` | `$a0` contiene el valor | Escribe en la pila e incrementa el contador. |
| `pop` | Sin argumentos | Valor en `$v0` y estado 0 en `$v1`. En vacío, estado 1 y se ignora el valor. |

### Pila de operandos en datos

En [push y pop, líneas 378–408](../src/rpn.asm#L378-L408), las operaciones
equivalen a estas acciones de C, bajo las precondiciones indicadas.

```c
// push: evaluar ya comprobo que hay espacio o retiro valores.
pila_rpn[cantidad] = valor;
cantidad++;

// pop: comprobar primero que cantidad > 0.
cantidad--;
valor = pila_rpn[cantidad];
```

Si `cantidad = 3`, el tope está en el índice 2, a 8 bytes de la base.
El siguiente sitio libre está a 12 bytes. Reiniciar el contador basta para
descartar todos los valores activos. Pueden seguir apareciendo palabras
antiguas en **Data Segment**.

### Stack del sistema

Dibuja los dos marcos mientras `evaluar` ejecuta `op_swap`. Estos valores de
`$sp` corresponden al entorno de prueba de MARS.

```text
Dirección      Contenido guardado
0x7fffeffc     $sp inicial
0x7fffeff8     relleno
0x7fffeff4     $ra de entrada a main
0x7fffeff0     $s1 de entrada a main
0x7fffefec     $s0 de entrada a main       <- $sp de main
0x7fffefe8     $s2 de entrada a evaluar
0x7fffefe4     $ra para volver a main
0x7fffefe0     $s1 de entrada a evaluar
0x7fffefdc     $s0 de entrada a evaluar    <- $sp de evaluar
```

`addiu $sp, $sp, -16` reserva el marco. Los `sw` guardan los registros antes
del primer `jal`. Al volver, se recuperan con `lw` y se suman 16 a `$sp`.
El [epílogo de evaluar](../src/rpn.asm#L332-L338) se usa tanto en éxito como
en los seis errores. Las hojas no consumen más stack.

## 6. Resolver un operador por su dirección

[init_tabla](../src/rpn.asm#L415-L449) guarda primero 96 veces la dirección
de `op_invalido` y sobrescribe once posiciones. Una entrada contiene una
dirección de código. El [despacho](../src/rpn.asm#L177-L186) se puede razonar
con este modelo.

```c
int i = (int)c - 32;
if (i < 0 || i >= 96) goto op_invalido;
uintptr_t destino = jump_table[i];
// jr transfiere el control a destino dentro de evaluar.
```

En C el índice de un arreglo ya tiene en cuenta el tamaño del elemento.
En MIPS hay que multiplicarlo por cuatro explícitamente.

| Token | ASCII | Índice | Bytes | Dirección de la entrada con base `0x10010184` |
| --- | ---: | ---: | ---: | --- |
| `+` | 43 | 11 | 44 | `0x100101b0` |
| `s` | 115 | 83 | 332 | `0x100102d0` |
| `~` | 126 | 94 | 376 | `0x100102fc` |

Para `+`, tras `addu` el registro `$t2` contiene `0x100101b0`. Tras `lw`
contiene la dirección de `op_suma`. `jr $t2` transfiere el control sin
escribir en `$ra`. El bloque comparte el marco de `evaluar` y vuelve al
ciclo mediante `apilar_resultado` y `avanzar`. El destino de error vuelve
al epílogo. Consulta los [once desplazamientos](../specs/spec.md#24-tabla-de-saltos).

## 7. Seguir una expresión completa

En [evaluar](../src/rpn.asm#L119-L338), sigue `$s0` al entrar en `leer_token`.
Al leer un número, el nuevo cursor llega de `$v1`. Al consumir un espacio
o un operador se avanza un byte. Si se avanzara otra vez después de
`parse_numero`, se podría saltar el terminador.

### Ejemplo 1. Operaciones encadenadas

La expresión `5 1 2 + 4 * + 3 -` equivale a `5 + (1 + 2) × 4 − 3`.

| Token | Acción | Pila tras el token |
| --- | --- | --- |
| `5` | Apilar | [5] |
| `1` | Apilar | [5, 1] |
| `2` | Apilar | [5, 1, 2] |
| `+` | 1 + 2 | [5, 3] |
| `4` | Apilar | [5, 3, 4] |
| `*` | 3 × 4 | [5, 12] |
| `+` | 5 + 12 | [17] |
| `3` | Apilar | [17, 3] |
| `-` | 17 − 3 | [14] |
| Fin | `pop` final y retorno con `$v0 = 14` y `$v1 = 0` | [] |

En la última resta, el primer `pop` devuelve 3 en `$v0`. Se guarda en `$s1`
porque el segundo `pop` escribe 17 en `$v0`. La instrucción
`subu $a0, $v0, $s1` prepara 14 como argumento del siguiente `push`.

### Ejemplo 2. Intercambiar, restar y duplicar

En `3 8 s - d *` la pila evoluciona así.

```text
3    [3]
8    [3, 8]
s    [8, 3]    extraer b = 8 y a = 3, apilar b y luego a
-    [5]       8 - 3
d    [5, 5]    retirar 5 y apilarlo dos veces
*    [25]      5 x 5
fin  []        devolver 25
```

En `op_swap`, `$s2` conserva 3 durante la primera llamada a `push`.
En `op_dup`, el tope solo se retira después de comprobar que hay espacio
para la copia. Si la línea terminara justo después de `d`, sobraría un valor.

### Ejemplo 3. División por cero y recuperación

`8 3 3 - /` pasa de [8, 3, 3] a [8, 0]. El primer `pop` de `op_div` entrega
0, el segundo entrega 8. El salto a `division_cero` evita ejecutar `div`.
`evaluar` devuelve 3 en `$v1`, restaura su marco y `main` informa el error.
Si se ingresa `6 7 *` a continuación, se inicia otro recorrido y se obtiene 42.

## 8. Explicar las extensiones y los errores

- **AND y OR.** Con 12 (`1100`) y 10 (`1010`), `and` da `1000` (8) y
  `or` da `1110` (14). Se muestran cuatro bits por claridad. El programa opera sobre 32.
- **Resto.** Para −7 y 2, el cociente es −3 y el resto −1. Comprueba
  `−7 = (−3 × 2) + (−1)`. El operador `/` toma LO y `%` toma HI.
  Si el divisor es −1, el resto es cero y `op_mod` evita la división.
- **Unarios.** `5 ~` da −6 porque `nor` con cero invierte todos los bits.
  `5 n` da −5 porque `subu` calcula 0 − 5. Ambos consumen y reponen un valor.
- **Operaciones de pila.** `d` exige 1 a 63 valores y aumenta la cantidad
  en uno. `s` requiere dos o más y deja la cantidad igual.
- **Literales negativos.** En `7 -2 -` se apilan 7 y −2. La resta da 9.
  El único token que selecciona `op_resta` es el último.

| `$v1` de `evaluar` | Ejemplo | Explicación |
| ---: | --- | --- |
| 0 | `3 4 +` | Un único resultado, devuelto en `$v0`. |
| 1 | `3 +` | Faltan operandos. La comprobación precede al primer `pop`. |
| 2 | `3 4 ++` | El token es inválido. `$v0` contiene 43, el primer `+`. |
| 3 | `8 0 %` | Divisor cero. |
| 4 | `3 4` | Quedan dos valores al terminar. |
| 5 | `d` con 64 valores precargados | Se protege la pila antes de escribir. |
| 6 | `2147483648` | Magnitud fuera del intervalo positivo. |

El error 5 se verificó con una pila precargada en una prueba temporal.
Una entrada de 65 tokens de un carácter requiere al menos 129 caracteres
incluidos los espacios y excede el búfer. Los límites de los literales no
garantizan que el resultado de toda operación sea representable. Quedan
fuera del alcance el desbordamiento general, `-2147483648 n` y
`-2147483648 -1 /`. Tampoco se valida toda la sintaxis de los números.

## 9. Practicar en MARS

Abre [el programa](../src/rpn.asm) con las [instrucciones del README](../README.md#ejecución-en-mars-45)
y ensambla con **F3**. En **Execute → Text Segment**, marca la casilla **Bkpt**
de la instrucción que quieras observar. Usa **F5** para llegar a la pausa y
**F7** para ejecutar una instrucción básica. En una pseudoinstrucción, vuelve
a pulsar F7 hasta llegar a la siguiente línea del fuente. Una pausa ocurre
antes de ejecutar la instrucción marcada.

### Primera pasada · seguir una resta

Escribe `125 7 -` cuando aparezca el prompt. Observa **Registers** y **Data
Segment**. Usa direcciones hexadecimales y valores decimales para los
operandos. Con la configuración predeterminada, `buffer` comienza en
`0x10010000`, `pila_rpn` en `0x10010080`, `cantidad` en `0x10010180` y
`jump_table` en `0x10010184`. Para ver el marco, cambia la zona de memoria a
la del stack cerca de `$sp`.

Los valores siguientes son predicciones para contrastar con la ejecución.
Conviene dividir las pausas en dos recorridos si hay demasiadas.

| Pausa en el fuente | Qué comprobar |
| --- | --- |
| 39, después de `init_tabla` | `$sp` bajó de `0x7fffeffc` a `0x7fffefec`. La primera palabra de la tabla apunta a `op_invalido`. La de `-` apunta a `op_resta`. |
| 56, antes de `jal evaluar` | Anota `$s0`, `$s1`, `$s2` y `$sp`. El buffer contiene los bytes 49, 50, 53, 32, 55, 32, 45, 10 y 0. |
| 129, primera lectura | `$s0` apunta al primer dígito, `cantidad = 0` y `$sp = 0x7fffefdc`. El retorno a `main` se guardó en `8($sp)`. Desmarca esta pausa para evitar detenerte en cada espacio. |
| 371, retorno de `parse_numero` | Primero `$v0 = 125` y `$v1 = buffer + 3`. En la segunda llamada son 7 y `buffer + 5`. Ambos cursores apuntan a espacios. |
| 386, retorno de `push` | En las dos primeras visitas, la pila activa pasa de `[125]` a `[125, 7]`. Las dos palabras distan cuatro bytes. |
| 185 y 186, despacho | Para `-`, 45 − 32 = 13 y 13 × 4 = 52. Antes de `lw`, `$t2 = 0x100101b8`. Después contiene la dirección de código de `op_resta`. Con F7 sobre `jr`, comprueba que el PC llega a la línea 238 sin cambiar `$ra`. |
| 404, cada retorno de `pop` | Salen primero 7 y luego 125. El contador baja a 1 y a 0. Los bytes que permanecen en memoria ya no representan elementos activos. |
| 243, antes de `subu` | `$s1 = 7` y `$v0 = 125`. Con F7, `$a0` pasa a 118. Se apila 118 y el último `pop` lo retira como resultado. |
| 333 y 57, salida de `evaluar` | `$v0 = 118`, `$v1 = 0` y `cantidad = 0`. Sigue las restauraciones hasta `jr $ra`. En la línea 57 compara los tres `$s` y `$sp` con la línea 56 antes de que `main` los reutilice. |

**Referencia medida por Codex.** Al ejecutar solo `125 7 -` y `q` por terminal,
MARS mostró 118 y después la despedida. Al terminar, `$sp = 0x7fffeffc` y
`cantidad = 0`, aunque las dos primeras palabras de la pila aún contenían
118 y 7. La entrada de la resta en `0x100101b8` contenía `0x004002f8`.
Estas direcciones corresponden al fuente de T11 con la memoria predeterminada.

### Segunda pasada · cambios de orden, errores y límites

Desmarca las pausas anteriores y deja la línea 57 para ver los retornos.
Agrega la pausa indicada en cada fila. Continúa con F5 en la misma sesión.

| Entrada | Pausa y observación esperada |
| --- | --- |
| `3 8 s -` | En 206, `$s1 = 8` y `$s2 = 3`. Tras los dos `push` queda `[8, 3]`. La resta produce 5. |
| `8 0 /` | En 292, `$s1 = 0`. F7 lleva al error sin ejecutar `div`. En 57, `$v1 = 3` y el marco de `evaluar` ya se liberó. |
| `6 7 *` | En 129 comprueba que el contador empieza en cero. El resultado es 42. |
| `-2147483648` y luego `2147483648` | En 371, la magnitud válida como patrón de bits es `0x80000000`. La ruta de 149 acepta el mínimo negativo. La de 153 rechaza el positivo con código 6. |
| `7 -2 -` | En 174 se salta el signo del segundo token. El último `-` sí llega al despacho y la resta produce 9. |
| `q` | En 108, `$sp` vuelve al valor inicial. La syscall 10 finaliza el programa. |

**Prioridad de estudio.** Primero explica `jal`, `jr` y la restauración del
marco en una salida normal y otra con error. Luego distingue `la`, `lw` y
`sw` en la tabla y la pila. Por último, sigue `lb`, `bgtu` y `sll` en la
conversión y compara `mflo` con `mfhi` en división y resto.

Anota lo que observaste, incluso si difiere de la predicción. Usa esos datos
en la [bitácora](IA.md) indicando la fecha real de la comprobación.

### Posibles preguntas de defensa

1. **¿Por qué no usar la syscall 5?** La línea combina números y operadores.
   La syscall 8 permite recorrerla completa y convertir los dígitos en el programa.
2. **¿Qué diferencia hay entre `la` y `lw`?** `la` obtiene la dirección de una
   etiqueta. `lw` lee la palabra almacenada en una dirección.
3. **¿Por qué comparar con `-` no sustituye la tabla?** Esa comparación decide
   si hay un signo unido a un dígito. La resta se selecciona con `lw` y `jr`.
4. **¿Dónde se protege `push`?** Su contrato exige espacio libre. `evaluar`
   comprueba los literales y `d`. Las demás rutas retiran suficientes valores.
5. **¿Por qué `++` da el error 2 aunque la pila esté vacía?** Se valida el
   token antes de decidir cuántos operandos necesita.
6. **¿Qué rompería un retorno directo desde `division_cero`?** Los `jal` de
   `pop` cambiaron `$ra`. Sin el epílogo quedarían también registros y marco sin restaurar.
7. **¿Cómo demostrarías que la tabla funciona?** Calcula la entrada de `s`,
   consulta su palabra y compara su contenido con la dirección de `op_swap`.
   Avanza una instrucción después de `jr` y comprueba el contador de programa.

### Ejercicios de modificación en vivo

En cada ejercicio, intenta explicar el contrato afectado,
editar una copia, ensamblar con F3, ejecutar con F5 y comprobar un caso
normal y otro de control en menos de diez minutos. Los resultados indicados
son predicciones para las copias de práctica.

| Ejercicio independiente | Pista | Comprobación prevista |
| --- | --- | --- |
| Cambiar el prompt a `Calc> ` | Localizar la cadena `prompt` y la syscall 4. | `3 4 +` sigue dando 7 y `q` conserva la despedida. |
| Aceptar `x` como alias de multiplicación | ASCII 120, índice 88, desplazamiento 352. Reutilizar `op_mult` en `init_tabla`. | `6 7 x` da 42, `6 7 *` sigue dando 42 y `x` solo da el error 1. |
| Añadir un operador binario XOR con `^` | ASCII 94, índice 62, desplazamiento 248. Usar `xor`, validar dos valores y reutilizar `apilar_resultado`. | `12 10 ^` da 6, `1 ^` da el error 1 y `12 10 &` sigue dando 8. |

Antes de la defensa, ensaya con la versión identificada por la etiqueta de
entrega cuando esté disponible. La [bitácora](IA.md) y las
[evidencias de T11](../tests/evidencias/T11.md) permiten separar decisiones
de diseño, resultados medidos y comprobaciones propias.
