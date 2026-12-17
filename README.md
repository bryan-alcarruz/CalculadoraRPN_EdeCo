# Calculadora RPN en MIPS32

**Bryan Alcarruz** · [bryan-alcarruz](https://github.com/bryan-alcarruz)

Estructura de Computadores · Universidad de Santiago de Chile · PEP 3

La calculadora evalúa expresiones enteras en la consola de MARS 4.5. En notación polaca
inversa (RPN), los operandos van antes del operador. Por ejemplo,
`3 4 + 2 *` calcula (3 + 4) × 2 y produce 14.

[Programa](src/rpn.asm) · [Especificación y diseño](specs/spec.md) ·
[Pruebas](tests/casos.md) · [Bitácora de IA](docs/IA.md) ·
[Guía de defensa](docs/guia-defensa.md)

## Ejecución en MARS 4.5

Se necesita Java y el [JAR de MARS 4.5](https://dpetersanderson.github.io/download.html).
El JAR se guarda fuera del repositorio. Todo el programa está en `src/rpn.asm`.

1. Abrir MARS con `java -jar Mars4_5.jar` desde la carpeta del JAR, si Java
   está en el PATH. En Windows también se puede usar el [comando local](#t04-comprobación-del-entorno-en-powershell).
2. En **File → Open**, abrir `src/rpn.asm`. Usar la configuración predeterminada
   con pseudoinstrucciones permitidas y saltos retardados desactivados.
3. Ensamblar con **Run → Assemble** (F3) y ejecutar con **Run → Go** (F5).
4. En **Run I/O**, escribir una expresión por línea y pulsar Enter. Se admiten
   espacios iniciales, finales y repetidos. Cada línea empieza con la pila vacía.
5. Escribir únicamente `q` para salir. Los errores permiten continuar en la misma sesión.

### T04. Comprobación del entorno en PowerShell

Desde la raíz del repositorio, definir las rutas y abrir la ventana de MARS.
Este ejemplo usa Temurin 25.0.5.1 de la extensión Java de VS Code en Windows.
Si Java está en el PATH, basta con asignar `$javaMARS = 'java'`.

```powershell
$javaMARS = Join-Path $env:USERPROFILE '.vscode\extensions\redhat.java-1.59.0-win32-x64\jre\25.0.5.1-win32-x86_64\bin\java.exe'
$carpetaMARS = Join-Path $env:USERPROFILE 'MARS'
$jarMARS = Join-Path $carpetaMARS 'Mars4_5.jar'
& $javaMARS -jar $jarMARS
```

Para estudiar paso a paso, seguir el [ejercicio de depuración](docs/guia-defensa.md#9-practicar-en-mars).
Para trabajar solo en la terminal, definir las mismas variables, omitir la
línea que abre la ventana y ejecutar lo siguiente.

```powershell
& $javaMARS -version
& $javaMARS -jar $jarMARS h
& $javaMARS -jar $jarMARS nc ae1 se2 a src/rpn.asm
& $javaMARS -jar $jarMARS nc ae1 se2 src/rpn.asm
```

La opción `a` solo ensambla. El último comando también ejecuta el programa.
`nc` omite el encabezado. `ae1` y `se2` distinguen los errores de ensamblado
y de simulación. Tras salir con `q`, `$LASTEXITCODE` debe valer 0.

## Ejemplos

Sesión real de MARS 4.5. Para reproducirla en PowerShell con las variables
anteriores, enviar las entradas por la tubería. La salida conserva el prompt
`RPN> ` y omite el eco de las entradas.

```powershell
'3 4 +', '5 1 2 + 4 * + 3 -', '-7 2 *', '3 8 s -', '-17 5 %', '7 0 /', '3 4 #', '7 d +', 'q' |
    & $javaMARS -jar $jarMARS nc ae1 se2 src/rpn.asm
```

```text
RPN> Resultado: 7
RPN> Resultado: 14
RPN> Resultado: -14
RPN> Resultado: 5
RPN> Resultado: -2
RPN> Error: division por cero
RPN> Error: operador invalido '#'
RPN> Resultado: 14
RPN> Fin del programa.
```

En una segunda sesión se enviaron `3 4 +x`, `2 9 - 3 /` y `q`. El primer
mensaje identifica el carácter inicial del token inválido. En la línea
siguiente, la resta da −7 y la división entre 3 trunca hacia cero.

```text
RPN> Error: operador invalido '+'
RPN> Resultado: -2
RPN> Fin del programa.
```

## Operadores y literales

Un número puede llevar un signo menos unido al primer dígito. En `7 -2 -`,
el segundo token es −2 y el tercero indica una resta. El resultado es 9.
Con dos operandos, `b` es el tope y sale antes que `a`.

| Token | Operandos | Acción | Ejemplo | Resultado |
| --- | ---: | --- | --- | ---: |
| `+` | 2 | Suma | `3 4 +` | 7 |
| `-` | 2 | Resta `a − b` | `4 9 -` | −5 |
| `*` | 2 | Multiplicación | `-7 2 *` | −14 |
| `/` | 2 | Cociente entero hacia cero | `-7 2 /` | −3 |
| `%` | 2 | Resto nulo o con el signo de `a` | `-17 5 %` | −2 |
| `&` | 2 | AND bit a bit | `12 10 &` | 8 |
| `\|` | 2 | OR bit a bit | `12 10 \|` | 14 |
| `~` | 1 | Complemento de los 32 bits | `5 ~` | −6 |
| `n` | 1 | Cambio de signo | `5 n` | −5 |
| `d` | 1 | Duplica el tope | `7 d +` | 14 |
| `s` | 2 | Intercambia los dos valores superiores | `3 8 s -` | 5 |

Las cinco extensiones son AND y OR, resto, operadores unarios, operaciones
de pila y literales negativos. Las protecciones de capacidad y rango son
parciales y no se cuentan como otra extensión.

## Mapa de memoria

Los desplazamientos de `.data` se miden en bytes desde `buffer`.

| Zona | Inicio | Tamaño | Uso |
| --- | ---: | ---: | --- |
| `buffer` | 0 | 128 | Línea de entrada y terminador nulo. |
| `pila_rpn` | 128 | 256 | 64 enteros de cuatro bytes. |
| `cantidad` | 384 | 4 | Número de valores activos. |
| `jump_table` | 388 | 384 | 96 direcciones de código. |
| Mensajes | 772 | Variable | Cadenas terminadas en cero para la consola. |

La pila de operandos crece en `.data`. Para `n = cantidad`, `push` escribe en
el índice `n` y luego incrementa el contador. `pop` comprueba que haya un valor disponible,
decrementa el contador y lee el elemento de ese índice.

El stack del sistema guarda registros. Cada marco ocupa 16 bytes y sus
desplazamientos se miden desde el `$sp` de ese procedimiento.

| Marco | +0 | +4 | +8 | +12 |
| --- | --- | --- | --- | --- |
| `main` | `$s0` | `$s1` | `$ra` | Relleno |
| `evaluar` | `$s0` | `$s1` | `$ra` | `$s2` |

El máximo simultáneo es 32 bytes. Los cuatro procedimientos hoja no mueven
`$sp`. El epílogo común de `evaluar` restaura su marco también al informar errores.

## Tabla de saltos

`main` llama una vez a `init_tabla`. Esta rutina llena 96 entradas con la
dirección de `op_invalido` y reemplaza 11. Quedan 85 destinos de error.
Para un operador de un carácter, `evaluar` calcula `i = ASCII − 32` y valida
`0 ≤ i < 96`. Un desplazamiento de dos bits multiplica el índice por cuatro.

Para `+`, ASCII 43 da el índice 11. `lw` lee la dirección de `op_suma` en
`jump_table + 44` y `jr` salta a ese bloque de `evaluar` sin sustituir `$ra`.
La [tabla completa](specs/spec.md#24-tabla-de-saltos) incluye los once destinos.

## Limitaciones

- Cada línea admite hasta 127 caracteres ASCII más el terminador nulo.
  El separador es el espacio. Los literales positivos y negativos exigen
  terminar en espacio, `\n` o `\0` (por ejemplo, `3 4+`, `12a` y `12n` se
  rechazan con `Error: numero invalido`, y `-7x` con `Error: operador invalido '-'`).
  Se suponen líneas no vacías.
- Los literales admitidos van de −2147483648 a 2147483647. La pila admite
  64 valores. Al exceder el rango de un literal se informa `Error: numero invalido`.
  La comprobación de capacidad (`Error: desbordamiento de pila` y la guarda
  interna en `push`) es una protección interna: en una sola línea de 127
  caracteres caben como máximo 64 tokens de un carácter separados por espacio.
- Los resultados deben caber en 32 bits con signo. No hay detección general
  de desbordamiento en sumas, restas, productos, `-2147483648 n` ni
  `-2147483648 -1 /`. Para `%` con divisor −1 el programa devuelve cero sin dividir.
  Tanto `/` como `%` rechazan el divisor cero.
- Una expresión válida deja un único valor. Los [casos de prueba](tests/casos.md)
  muestran los mensajes exactos. Las evidencias separan la
  [base obligatoria](tests/evidencias/T10.md) de las [extensiones](tests/evidencias/T11.md).
