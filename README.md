# PEP 3 — Calculadora RPN

- **Autor:** Bryan Alcarruz.
- **Usuario de GitHub:** [bryan-alcarruz](https://github.com/bryan-alcarruz).
- **Asignatura:** Estructura de Computadores.
- **Universidad:** Universidad de Santiago de Chile.
- **Repositorio:** https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo
- **Estado actual:** T03 y T04 completadas. Bryan Alcarruz aprobó el diseño técnico y Codex verificó el entorno con el ejemplo del Anexo A el 15 de diciembre de 2026. La implementación y la ejecución de los 16 casos oficiales siguen pendientes.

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
│   └── .gitkeep              # Conserva el directorio hasta implementar rpn.asm
├── docs/
│   └── IA.md                 # Dos entradas en borrador y reflexión pendiente
├── specs/
│   └── spec.md               # Requisitos, plan técnico aprobado y tareas
└── tests/
    ├── casos.md              # 16 casos obligatorios pendientes de ejecución
    └── evidencias/
        └── .gitkeep          # Conserva el directorio de futuras evidencias
```

El programa completo se mantendrá en `src/rpn.asm` cuando comience la implementación.
Ese archivo aún no existe.

## Instrucciones de ejecución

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

La comprobación se hizo por terminal. Las instrucciones para ejecutar la
calculadora quedan pendientes de su implementación.

## Ejemplos

Pendientes de definir a partir de la especificación aprobada.

## Mapa de memoria

El [mapa de memoria](specs/spec.md#22-mapa-de-memoria) reserva espacio para
64 operandos en el segmento de datos. El stack del sistema conserva los
registros y las direcciones de retorno.

## Tabla de saltos

El [diseño aprobado](specs/spec.md#24-tabla-de-saltos) usa 96 entradas
inicializadas al comenzar la sesión. Cada operador ocupa la posición
`ASCII − 32`. Tras validar el índice, se carga la dirección con `lw` y se
salta con `jr`.

## Limitaciones

Pendientes de definir y verificar. No hay funcionalidades implementadas.

## Extensiones

T11 es opcional. No se han seleccionado extensiones.
