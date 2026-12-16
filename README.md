# PEP 3 — Calculadora RPN

- **Autor:** Bryan Alcarruz.
- **Usuario de GitHub:** [bryan-alcarruz](https://github.com/bryan-alcarruz).
- **Asignatura:** Estructura de Computadores.
- **Universidad:** Universidad de Santiago de Chile.
- **Repositorio:** https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo
- **Estado actual:** T10 completada. La versión base superó los [16 casos oficiales](tests/casos.md) en una sola sesión de MARS 4.5. La [validación integral](tests/evidencias/T10.md) reúne las comprobaciones y los pendientes de entrega.

## Objetivo

Desarrollar un proyecto universitario individual: una calculadora interactiva en
notación polaca inversa (RPN), utilizando ensamblador MIPS32 y el simulador MARS 4.5.
El estudiante debe comprender y poder explicar todo el código en una defensa oral.

## Tecnologías

- Ensamblador MIPS32.
- Simulador MARS 4.5.
- Git para el control de versiones.

## Metodología

El proyecto sigue Spec Driven Design (SDD). La [especificación](specs/spec.md)
reúne los requisitos, el plan técnico aprobado y las tareas T01 a T13 con
sus criterios de finalización. El estudiante revisa el diseño antes de programar
y registra el uso de ChatGPT y Codex en la [bitácora de IA](docs/IA.md).

## Estructura del repositorio

```text
CalculadoraRPN_EdeCo/
├── README.md                 # Presentación y guía del proyecto
├── AGENTS.md                 # Instrucciones de trabajo para Codex
├── .gitignore                # Exclusiones del control de versiones
├── src/
│   └── rpn.asm               # Calculadora RPN interactiva en MIPS32
├── docs/
│   └── IA.md                 # Ocho entradas en borrador y reflexión pendiente
├── specs/
│   └── spec.md               # Requisitos, plan técnico aprobado y tareas
└── tests/
    ├── casos.md              # Salidas de los casos obligatorios y adicionales
    └── evidencias/
        ├── T05.md            # Pruebas de lectura, conversión y registros
        ├── T06.md            # Pruebas de pila, memoria y regresión de T05
        ├── T07.md            # Destinos, límites y regresiones de T05 y T06
        ├── T08.md            # Evaluación, registros y regresiones de T05 a T07
        ├── T09.md            # Mensajes de error, recuperación y registros
        └── T10.md            # Validación de la versión base y revisión de la rúbrica
```

## Instrucciones de ejecución

### Calculadora interactiva

Desde la raíz del repositorio, con las variables `$javaMARS` y `$jarMARS`
definidas en T04, ejecutar en PowerShell

```powershell
& $javaMARS -jar $jarMARS nc ae1 se2 src/rpn.asm
```

Escribir una expresión tras el prompt `RPN> ` y pulsar Enter. Separar los
números y operadores con espacios. Cada línea empieza con la pila vacía,
incluso después de un error. Para terminar, escribir solo `q` y pulsar Enter.

### T04. Comprobación del entorno en PowerShell

El 15 de diciembre de 2026, `java -version` no encontró Java en el PATH de
Windows x64. Se usó el ejecutable de la extensión Java de Red Hat para VS Code
por su ruta completa. La ruta depende de la versión de la extensión y puede
cambiar al actualizarla. No se instaló un JDK ni se modificó el PATH.

Se descargó [MARS 4.5 desde el sitio de los autores](https://dpetersanderson.github.io/download.html)
y se guardó el ejemplo `hola.asm` del Anexo A.3 junto al JAR, fuera del
repositorio. Estos comandos reproducen la prueba con los archivos ya guardados.

```powershell
$javaMARS = Join-Path $env:USERPROFILE '.vscode\extensions\redhat.java-1.59.0-win32-x64\jre\25.0.5.1-win32-x86_64\bin\java.exe'
$carpetaMARS = Join-Path $env:USERPROFILE 'MARS'
$jarMARS = Join-Path $carpetaMARS 'Mars4_5.jar'
$ejemploMARS = Join-Path $carpetaMARS 'hola.asm'

& $javaMARS -version
& $javaMARS -jar $jarMARS h
& $javaMARS -jar $jarMARS nc a ae1 $ejemploMARS
$LASTEXITCODE
& $javaMARS -jar $jarMARS nc ae1 se2 $ejemploMARS
$LASTEXITCODE
```

| Comprobación | Resultado observado |
| --- | --- |
| Java por ruta directa | Eclipse Temurin OpenJDK 25.0.5.1 LTS, 64 bits. |
| Ayuda del simulador (`h`) | MARS 4.5 reconoció las opciones de terminal. |
| Solo ensamblado (`a`) | Código de salida 0. |
| Ensamblado y ejecución | Se imprimió `Hola MARS!` y el proceso terminó con código 0. |

Según la [ayuda de MARS](https://dpetersanderson.github.io/Help/MarsHelpCommand.html),
`nc` omite el encabezado, `ae1` devuelve 1 si falla el ensamblado y `se2`
devuelve 2 si falla la simulación. Se mantuvo la configuración predeterminada
del simulador. En el entorno restringido, Java mostró advertencias de acceso
al registro de preferencias de Windows. No impidieron la ejecución.

## Ejemplos

Con `3 4 +` se obtiene `Resultado: 7`. En esta sesión real de T10 se enviaron
`3 4 +x`, `2 9 - 3 /` y `q`, una entrada por línea. Al redirigir la entrada,
MARS imprimió los prompts y las respuestas sin repetir lo escrito.

```text
RPN> Error: operador invalido '+'
RPN> Resultado: -2
RPN> Fin del programa.
```

El token `+x` tiene dos caracteres. La siguiente expresión empieza con la pila
vacía, calcula 2 − 9 y divide −7 entre 3 con truncamiento hacia cero.

## Mapa de memoria

En `.data`, `buffer` ocupa 128 bytes, `pila_rpn` reserva 256 bytes para
64 enteros y `cantidad` ocupa 4 bytes. Después vienen los 384 bytes de
`jump_table` y los mensajes terminados en cero. El [mapa detallado](specs/spec.md#22-mapa-de-memoria)
indica los desplazamientos. En el stack del sistema, `main` y `evaluar`
reservan 16 bytes cada uno para conservar `$s0`, `$s1` y `$ra`.

### T06. Pila de operandos

`cantidad` indica cuántos enteros están activos. Si hay tres, ocupan los
índices 0, 1 y 2. El siguiente `push` escribe en el índice 3 y aumenta el
contador. Un `pop` con tres elementos reduce primero el contador a 2 y lee
el índice 2. Cada índice se multiplica por cuatro para obtener el desplazamiento
en bytes. Si la pila está vacía, `pop` devuelve `$v1 = 1` sin cambiarla.

Las [pruebas de T06](tests/evidencias/T06.md) llamaron directamente a ambos
procedimientos desde un programa temporal.

## Tabla de saltos

Al comenzar la sesión, `main` llama una vez a `init_tabla`. Este procedimiento
llena las 96 entradas con la dirección de `op_invalido` y reemplaza cuatro
por los destinos de `*`, `+`, `-` y `/`. Las 96 palabras ocupan 384 bytes.

Para `+`, el índice es `43 − 32 = 11`. Tras comprobar que está entre 0 y 95,
se multiplica por cuatro. En `jump_table + 44`, `lw` lee la dirección de
`op_suma` y `jr` salta a ella sin cambiar `$ra`.

Los destinos son bloques internos de `evaluar`. Cada operador válido comprueba
que haya dos valores, extrae primero `b` y luego `a`, y apila `a op b`.
Al terminar la línea debe quedar un único resultado.

## Limitaciones

El búfer tiene 128 bytes, incluido el terminador nulo. El alcance obligatorio
supone líneas no vacías, números bien formados entre 0 y 2147483647, hasta
64 operandos simultáneos y operaciones sin desbordamiento de 32 bits con signo.
El separador es el espacio ASCII. Los resultados pueden ser negativos.
La versión base no detecta desbordamientos ni valida números mal formados.

## Extensiones

T11 es opcional. No se han seleccionado extensiones.
