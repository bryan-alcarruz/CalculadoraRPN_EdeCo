# Bitácora de uso de IA — Calculadora RPN

Registro del trabajo realizado por **Bryan Alcarruz** con apoyo de **ChatGPT** y
**Codex** siguiendo *Spec Driven Design* (SDD). Los
[commits por tarea](../specs/spec.md#3-tareas-de-implementación) muestran la
trazabilidad desde la especificación (T02) y el diseño (T03) hasta el código,
las pruebas y el cierre final.

## Entrada 1. Análisis del enunciado y preparación del repositorio (T01)

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 13 de diciembre de 2026. ChatGPT (planificación) y Codex (inicialización). |
| Objetivo | Organizar el proyecto de la calculadora RPN bajo SDD y crear la estructura mínima del repositorio antes de escribir código MIPS32. |
| Prompt resumido | Analizar el enunciado de la PEP 3, planificar el trabajo con SDD y crear la estructura inicial y plantillas del repositorio sin implementar la calculadora todavía. |
| Qué entregó la IA | ChatGPT propuso desglosar el trabajo en especificación, plan técnico y tareas verificables (T01–T13). Codex inicializó el repositorio con ocho archivos base (`README.md`, `specs/spec.md`, `tests/casos.md`, `docs/IA.md`, `.gitignore`, `AGENTS.md` y carpetas `src/` y `tests/evidencias/`). |
| Decisión y justificación | **Aceptado.** Mantener la estructura mínima exigida por el §7.1 y separar la especificación del código desde el primer commit asegura orden y trazabilidad para el bonus SDD. |
| Verificación | Revisión directa de los archivos creados y del primer commit (`cba45d8`) en GitHub antes de avanzar a T02. |
| ¿Error de la IA detectado? | No. |

## Entrada 2. Diseño técnico y planificación (T03)

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex (propuesta técnica) y ChatGPT (apoyo en revisión). |
| Objetivo | Definir contratos de procedimientos, mapa de memoria, asignación de registros, tabla de saltos y flujo de `evaluar` antes de escribir ensamblador. |
| Prompt resumido | Con base en la especificación de T02 y los apartados 5.1–5.3 y anexos C–D del enunciado, definir el mapa de memoria, los contratos, los registros, el despacho indirecto y el plan de tareas T01–T13. |
| Qué entregó la IA | Propuso separar la pila de operandos (`pila_rpn` en `.data`) del stack del sistema (`$sp`), preservar el primer operando extraído `b` en `$s1`, devolver el carácter inválido en `$v0` cuando `$v1 = 2`, y armar una tabla de 96 direcciones (ASCII 32–127). |
| Decisión y justificación | **Aceptado.** Separar las dos pilas cumple RF5 y evita que los marcos de procedimientos interfieran con los operandos. Guardar `b` en `$s1` y usar `$v0` para el carácter inválido evita variables globales innecesarias y respeta la convención MIPS. |
| Verificación | Revisión del diseño frente a los §§5.1–5.3 del enunciado antes de programar (`f7fd09f`). El 16 de diciembre se comprobó en MARS 4.5 la ejecución real con `125 7 -` (`Resultado: 118`), verificando el orden `a - b` y el retorno limpio a `main`. |
| ¿Error de la IA detectado? | No. |

## Entrada 3. Lectura interactiva y conversión ASCII (T05)

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Implementar el ciclo de lectura en `main`, la salida exacta con `q` y el procedimiento hoja `parse_numero`. |
| Prompt resumido | Implementar RF1–RF4 y el contrato de `parse_numero` según `specs/spec.md`, recorriendo con `lb` y sin usar syscall 5, verificando en MARS antes de pasar a T06. |
| Qué entregó la IA | Implementó `main` (con marco de 16 bytes) y `parse_numero` (hoja), calculando `valor * 10` como `(valor << 3) + (valor << 1)` y devolviendo el entero en `$v0` y el puntero siguiente en `$v1`. |
| Decisión y justificación | **Aceptado.** Usar desplazamientos en vez de multiplicación sigue la sugerencia de RF4 y mantiene `parse_numero` como procedimiento hoja simple y explicable. |
| Verificación | Evidencia de pruebas en MARS 4.5 ([T05](../tests/evidencias/T05.md)) y comprobación personal el 16 de diciembre en MARS con `125 7 -`, `2147483647 0 +` y salida `q`. |
| ¿Error de la IA detectado? | No. |

## Entrada 4. Pila de operandos (T06)

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Implementar `push` y `pop` sobre `pila_rpn` (64 enteros en `.data`) como procedimientos hoja. |
| Prompt resumido | Implementar `push` y `pop` respetando RF5 y los contratos de T03, comprobando orden LIFO, capacidad y pila vacía en MARS. |
| Qué entregó la IA | Implementó `push` usando `cantidad` como índice libre (`base + cantidad * 4`) y `pop` decrementando `cantidad` antes de leer, devolviendo `$v1 = 1` sin modificar memoria si la pila está vacía. |
| Decisión y justificación | **Modificado posteriormente (16 de diciembre).** El uso del contador `cantidad` es claro y permite reiniciar la pila en cada expresión con una sola escritura (`sw $zero, cantidad`). Sin embargo, en la revisión final se observó que `push` no validaba internamente `cantidad < 64` (confiando solo en `evaluar`), por lo que se añadió una guarda interna `bge $t0, 64, push_fin` para impedir escrituras sobre `cantidad` o `jump_table` ante llamadas directas. |
| Verificación | Pruebas de 146 operaciones en MARS ([T06](../tests/evidencias/T06.md)) y verificación personal tras agregar la guarda el 16 de diciembre (16 casos obligatorios + extensiones con código de salida 0). |
| ¿Error de la IA detectado? | Sí (defensa faltante en `push`; detallada junto con el fallo de `literal_positivo` en la sección de errores corregidos). |

## Entrada 5. Tabla de saltos y despacho indirecto (T07)

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Implementar `init_tabla` y el despacho indirecto con `lw` y `jr` sin cadenas de `beq`/`bne` por operador. |
| Prompt resumido | Seguir RF7, §5.3, el diseño de T03 y el Anexo C para inicializar 96 entradas (ASCII 32–127), validar el índice y despachar con `lw` y `jr` usando destinos distinguibles antes de integrar operadores. |
| Qué entregó la IA | Implementó `init_tabla` llenando 96 palabras con `op_invalido` y sobrescribiendo los offsets `(ASCII - 32) * 4`, más el bloque `despacho` con validación de rango (`0 ≤ índice < 96`), `sll $t1, $t1, 2`, `lw` y `jr`. |
| Decisión y justificación | **Aceptado.** Multiplicar el índice por 4 con `sll` corresponde a los 4 bytes por dirección en MIPS32; validar el rango antes de indexar garantiza que ningún carácter fuera de 32–127 lea memoria ajena a `jump_table`, y usar destinos distinguibles permitió probar el salto antes de T08. |
| Verificación | Inspección de las 96 palabras y 256 valores de byte en MARS ([T07](../tests/evidencias/T07.md)) y contraste manual de los 11 desplazamientos (`40`, `44`, `52`, `60`, `24`, `368`, `20`, `376`, `312`, `272`, `332`) con el Anexo D. |
| ¿Error de la IA detectado? | No. |

## Entrada 6. Evaluación RPN y operadores aritméticos (T08)

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Integrar `evaluar` y los cuatro operadores obligatorios (`+`, `-`, `*`, `/`) con sus validaciones. |
| Prompt resumido | Retirar el código provisional de T05/T07 e integrar lectura de tokens, `parse_numero`, `push`/`pop`, tabla de saltos y los cuatro operadores según T03. |
| Qué entregó la IA | Implementó `evaluar` (marco de 16 bytes) y los bloques internos `op_suma`, `op_resta`, `op_mult` y `op_div`, guardando el tope `b` en `$s1` antes del segundo `pop` (que devuelve `a` en `$v0`) y comprobando divisor cero antes de `div`. |
| Decisión y justificación | **Aceptado.** Guardar `b` en `$s1` es indispensable porque la segunda llamada a `pop` sobrescribe `$v0`; en resta y división el orden `a op b` depende de preservar ambos valores. Usar `addu`/`subu` evita excepciones inesperadas en MARS, tal como sugiere §4.1. |
| Verificación | Evidencia de T08 ([T08](../tests/evidencias/T08.md)) y ejecución personal en MARS el 16 de diciembre de todos los casos aritméticos obligatorios (`1` al `11`). |
| ¿Error de la IA detectado? | No. |

## Entrada 7. Manejo de errores y recuperación (T09)

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Validar los cuatro mensajes exactos de error (§4.1) y que el programa continúe tras cada fallo sin residuos en la pila. |
| Prompt resumido | Revisar el código de T08 frente a §4.1, probar los casos 12–15 y tokens largos inválidos seguidos de una expresión válida, conservando lo que ya cumpla el enunciado. |
| Qué entregó la IA | Verificó los 4 mensajes exactos sin tildes y añadió el caso `3 4 +x` para asegurar que en un token de varios caracteres se informe el primer carácter (`'+'`) y no el segundo. |
| Decisión y justificación | **Aceptado.** Mantener el reinicio `sw $zero, cantidad` al comienzo de `evaluar` y validar la longitud del operador antes del despacho garantiza recuperación limpia y mensajes exactos según §4.1. |
| Verificación | Evidencia de T09 ([T09](../tests/evidencias/T09.md)) y comprobación personal en MARS el 16 de diciembre con `3 4 +x` (`Error: operador invalido '+'`) seguido inmediatamente de `6 7 *` (`Resultado: 42`), además de los casos 12–15. |
| ¿Error de la IA detectado? | No. |

## Entrada 8. Validación integral de la versión base (T10)

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Comprobar los 16 casos oficiales juntos en una sesión y revisar el cumplimiento completo de la base antes de agregar extensiones. |
| Prompt resumido | Ejecutar los 16 casos del §6 en una sola sesión de MARS, contrastar byte a byte con el enunciado y verificar los requisitos RF1–RF8 y contratos MIPS. |
| Qué entregó la IA | Validó los 16 casos obligatorios (364 bytes exactos), contrastó los contratos de los seis procedimientos y documentó los pendientes administrativos para la entrega. |
| Decisión y justificación | **Aceptado.** Validar completamente la base antes de tocar el código con extensiones redujo el riesgo de introducir regresiones en los casos obligatorios. |
| Verificación | Evidencia de T10 ([T10](../tests/evidencias/T10.md)) y re-ejecución personal en MARS el 16 de diciembre de la sesión completa de los 16 casos oficiales tras los ajustes finales. |
| ¿Error de la IA detectado? | No (Codex corrigió un límite de instrucciones de su propio script de prueba externa; no fue un error en `src/rpn.asm`). |

## Entrada 9. Extensiones opcionales y auditoría final (T11–T13)

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 y 16 de diciembre de 2026. Codex (implementación T11 y auditoría) y Antigravity/Gemini (revisión final y corrección). |
| Objetivo | Incorporar cinco grupos de extensiones opcionales (§10) mediante la tabla de saltos y auditar el código final contra todo el enunciado antes de entregar. |
| Prompt resumido | Implementar en orden T11.1 (`&`, `|`), T11.2 (`%`), T11.3 (`~`, `n`), T11.4 (`d`, `s`) y T11.5 (literales negativos), conservando `parse_numero` y los 16 casos oficiales. Luego auditar `src/rpn.asm` y la documentación para detectar fallos antes de etiquetar la entrega. |
| Qué entregó la IA | En T11, Codex añadió los siete operadores a `jump_table`, preservó `$s2` para `op_swap` en el marco de 16 bytes de `evaluar`, e incorporó soporte para literales negativos hasta `-2147483648` con códigos 5 y 6. Sin embargo, dejó sin validar el delimitador posterior en `literal_positivo` y sin guarda interna a `push`. |
| Decisión y justificación | **Modificado.** Se mantuvieron los cinco grupos de extensiones (todos despachando con `lw` + `jr` en la tabla de saltos) y el contrato de `parse_numero`, pero el 16 de diciembre se corrigió `literal_positivo` para exigir separador (`espacio`, `\n` o `\0`) igual que en literales negativos, y se agregó la guarda interna en `push`. |
| Verificación | El 16 de diciembre se reprodujo personalmente el fallo en MARS 4.5 (`3 4+`, `12a`, `12n`), se aplicó la corrección en `src/rpn.asm` y se re-ejecutaron en MARS los 16 casos obligatorios, las 5 extensiones y la regresión completa (todos con código de salida 0). |
| ¿Error de la IA detectado? | **Sí** — detallado a continuación. |

## Error de IA detectado y corregido por el estudiante

| Dato | Registro |
| --- | --- |
| Entrada y propuesta original | **Entrada 9 (T11, commit `4ea0020`).** Al extender `evaluar` para soportar literales negativos (`src/rpn.asm`, líneas 137–154), la IA agregó la comprobación de que el carácter siguiente a los dígitos sea espacio (`32`), LF (`10`) o NUL (`0`) únicamente en la rama de literales negativos (`-7x`), pero omitió esa misma comprobación en `literal_positivo`. Además, en `push` (Entrada 4 / T06) omitió una guarda interna de capacidad (`cantidad < 64`), dejando adyacente `cantidad` al final de `pila_rpn`. |
| Detección | Al revisar el código y probar entradas mal formadas en MARS 4.5 el 16 de diciembre de 2026, se observó que `3 4+` devolvía `Resultado: 7`, `12n` devolvía `Resultado: -12` y `12a` devolvía `Error: operador invalido 'a'`. Esto violaba RF3 (*"Los tokens se separan por uno o más espacios"*), pues `4+`, `12n` y `12a` son tokens pegados sin espacio y no debían separarse silenciosamente en número + operador. |
| Corrección propia | En `src/rpn.asm` se agregó en `literal_positivo` la comprobación de delimitador sobre `0($v1)` (`0`, `10` o `32`), saltando a `numero_invalido` cuando sigue cualquier otro carácter. Adicionalmente se añadió `bge $t0, 64, push_fin` al inicio de `push` como defensa interna contra escrituras fuera de `pila_rpn`, y se actualizaron `specs/spec.md` (incluyendo el orden del diagrama de flujo), `README.md` y `tests/casos.md`. |
| Comprobación | En MARS 4.5 **antes** del cambio: `3 4+` → `Resultado: 7`, `12a` → `Error: operador invalido 'a'`, `12n` → `Resultado: -12`. **Después** del cambio: `3 4+`, `12a` y `12n` devuelven `Error: numero invalido`; además, los 16 casos obligatorios (§6), las 5 extensiones y la recuperación tras error (`3 4 +x` seguido de `6 7 *` → `42`) pasaron completos con código de salida 0. |

## Reflexión final

La IA fue muy útil para estructurar el proyecto con Spec Driven Design, redactar
la especificación antes de programar, generar borradores ordenados en MIPS32 y
armar baterías amplias de pruebas en MARS. Sin embargo, no reemplazó la revisión
crítica: aun pasando los 16 casos oficiales, el código generado en T11 aceptaba
literales positivos pegados a otros caracteres (`3 4+`, `12n`, `12a`) porque
validaba el delimitador solo en negativos, y dejaba a `push` sin guarda interna
de capacidad. Reproducir esos casos borde en MARS y corregir el flujo de `evaluar`
me permitió entender en concreto cómo interactúan el cursor `$s0`, la pila de
operandos en `.data`, el stack `$sp` y la tabla de saltos, algo que habría
quedado superficial si solo hubiera copiado la solución.
