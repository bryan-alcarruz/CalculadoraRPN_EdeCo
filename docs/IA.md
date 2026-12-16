# Bitácora de uso de IA

## Entrada 1. Análisis del enunciado y preparación del repositorio (borrador)

| Campo | Registro |
| --- | --- |
| Fecha | 13 de diciembre de 2026 para la inicialización con Codex. La fecha de la planificación con ChatGPT está por confirmar. |
| Herramientas | ChatGPT para el análisis y la planificación. Codex para el trabajo local de T01. |
| Objetivo | Organizar el proyecto de la calculadora RPN y preparar la documentación antes de programar en MIPS32. |
| Prompt resumido | Analizar el enunciado y planificar el trabajo mediante SDD. Para T01, revisar el entorno, clonar el repositorio y crear la estructura y las plantillas sin implementar la calculadora. |
| Respuesta de la IA | Codex clonó el repositorio vacío y preparó ocho archivos, incluidas las plantillas de especificación, pruebas y bitácora. Queda pendiente que el estudiante precise la propuesta de ChatGPT a partir de su conversación. |
| Decisión | El estudiante autorizó el commit y la publicación de T01. Queda pendiente indicar qué propuestas aceptó, modificó o rechazó. |
| Justificación | Pendiente de completar por el estudiante. |
| Verificación | Codex comprobó los ocho archivos y la sincronización de `main` con `origin/main` tras publicar `cba45d8`. No había programa que ejecutar en MARS. La revisión del estudiante está pendiente. |
| Error de IA detectado y corrección | Pendiente de revisión por el estudiante. |

## Entrada 2. Diseño técnico y planificación de T03 (borrador)

| Campo | Registro |
| --- | --- |
| Fecha | 15 de diciembre de 2026 |
| Herramienta | Codex |
| Objetivo | Preparar un diseño sencillo de explicar en la defensa oral antes de escribir código MIPS32. |
| Prompt resumido | Usar la especificación de T02, los casos oficiales y el enunciado para definir memoria, contratos, registros, tabla de saltos y flujo de evaluación. Planificar T01 a T13 con Spec Driven Design. |
| Respuesta de la IA | Codex propuso separar las dos pilas, guardar el primer operando extraído en `$s1` y devolver el carácter inválido en `$v0` cuando `$v1 = 2`. Preparó pseudocódigo, un diagrama y criterios de finalización por tarea. |
| Decisión | Bryan Alcarruz aprobó el diseño técnico propuesto para T03 el 15 de diciembre de 2026. |
| Justificación | Pendiente de completar por el estudiante. |
| Verificación | Bryan informó que revisó el diseño con apoyo de ChatGPT y que no identificó impedimentos para continuar. Codex cotejó los contratos y los desplazamientos con el apartado 5.2 y los anexos C y D. Las verificaciones prácticas personales del estudiante sobre la calculadora siguen pendientes. |
| Error de IA detectado y corrección | Pendiente de revisión por el estudiante. |

## Entrada 3. Lectura interactiva y conversión ASCII de T05 (borrador)

| Campo | Registro |
| --- | --- |
| Fecha | 15 de diciembre de 2026 |
| Herramienta | Codex |
| Objetivo | Comprobar la lectura de líneas, la salida con `q` y la conversión de enteros antes de implementar la evaluación RPN. |
| Prompt resumido | Seguir RF1–RF4, el contrato de `parse_numero` y el marco de `main` de la especificación. Usar MARS 4.5 para verificar valores, cursores y registros sin avanzar a T06. |
| Respuesta de la IA | Codex implementó `main` y `parse_numero` en `src/rpn.asm`. El diagnóstico provisional muestra el primer número y la posición del cursor. La multiplicación por diez suma los productos por ocho y por dos obtenidos con desplazamientos. |
| Decisión | Pendiente de revisión por el estudiante. |
| Justificación | Pendiente de completar por el estudiante. |
| Verificación | Codex ejecutó las [pruebas parciales de T05](../tests/evidencias/T05.md) en MARS 4.5. Las comprobaciones personales del estudiante siguen pendientes. |
| Error de IA detectado y corrección | Pendiente de revisión por el estudiante. |

## Entrada 4. Pila de operandos de T06 (borrador)

| Campo | Registro |
| --- | --- |
| Fecha | 15 de diciembre de 2026 |
| Herramienta | Codex |
| Objetivo | Implementar y comprobar la pila de 64 operandos antes de integrarla con la evaluación RPN. |
| Prompt resumido | Seguir RF5 y los contratos de T03 para implementar `push` y `pop` como procedimientos hoja. Probar en MARS el orden, los límites, el contador y los registros sin modificar la consola de T05. |
| Respuesta de la IA | Codex usó `cantidad` como índice libre al apilar y lo redujo antes de leer el tope al retirar. En una pila vacía, `pop` informa el error por `$v1`. |
| Decisión | Pendiente de revisión por el estudiante. |
| Justificación | Pendiente de completar por el estudiante. |
| Verificación | Codex comprobó 146 llamadas en MARS y repitió las pruebas de T05. Los [resultados](../tests/evidencias/T06.md) incluyen memoria y registros. Las verificaciones personales del estudiante siguen pendientes. |
| Error de IA detectado y corrección | Codex corrigió el límite del volcado temporal para incluir la última palabra de la prueba. Queda pendiente la revisión personal del estudiante. |

## Entrada 5. Tabla de saltos de T07 (borrador)

| Campo | Registro |
| --- | --- |
| Fecha | 15 de diciembre de 2026 |
| Herramienta | Codex |
| Objetivo | Verificar la selección de operadores antes de implementar la evaluación RPN. |
| Prompt resumido | Seguir RF7, el diseño de T03 y el Anexo C. Inicializar 96 entradas, validar el índice y despachar con `lw` y `jr` sin alterar la salida de T05. |
| Respuesta de la IA | Codex incorporó `init_tabla` y un bloque de despacho con cinco destinos provisionales. Cada destino escribe una marca en `$t3` para identificar el salto durante las pruebas. |
| Decisión | Pendiente de revisión por el estudiante. |
| Justificación | Pendiente de completar por el estudiante. |
| Verificación | Codex observó las 96 entradas, probó los 256 valores de un byte y repitió las pruebas de T05 y T06 en MARS. Las [evidencias de T07](../tests/evidencias/T07.md) corresponden a esas ejecuciones. La verificación personal del estudiante sigue pendiente. |
| Error de IA detectado y corrección | Pendiente de revisión por el estudiante. |

## Entrada 6. Evaluación RPN y operadores de T08 (borrador)

| Campo | Registro |
| --- | --- |
| Fecha | 15 de diciembre de 2026 |
| Herramienta | Codex |
| Objetivo | Evaluar expresiones completas con los cuatro operadores obligatorios. |
| Prompt resumido | Integrar la lectura, la conversión ASCII, la pila y la tabla según T03. Verificar los casos 1 a 11, la salida con `q`, los registros y la recuperación tras errores. |
| Respuesta de la IA | Codex reemplazó los bloques provisionales por `evaluar` y sus destinos internos. Guardó el primer operando extraído en `$s1` antes del segundo `pop` y comprobó el divisor antes de ejecutar `div`. |
| Decisión | Pendiente de revisión por el estudiante. |
| Justificación | Pendiente de completar por el estudiante. |
| Verificación | Codex comprobó en MARS 4.5 los casos 1 a 11 y 16, los cinco códigos de retorno y las regresiones de T05 a T07. Ver [evidencias de T08](../tests/evidencias/T08.md). La verificación personal del estudiante sigue pendiente. |
| Error de IA detectado y corrección | Pendiente de revisión por el estudiante. |

## Entrada 7. Manejo y validación de errores de T09 (borrador)

| Campo | Registro |
| --- | --- |
| Fecha | 15 de diciembre de 2026 |
| Herramienta | Codex |
| Objetivo | Comprobar los códigos 1 a 4, los mensajes exactos y la independencia entre expresiones. |
| Prompt resumido | Revisar la implementación de T08 frente al enunciado y la especificación. Probar los casos 12 a 15 y siete entradas adicionales, cada una seguida de una expresión válida. Conservar el código que ya funciona. |
| Respuesta de la IA | Codex comparó la salida byte por byte y observó los registros, la pila y las instrucciones ejecutadas en MARS. Añadió la prueba `3 4 +x` porque `++` por sí solo no distingue qué carácter se imprime. Las validaciones de T08 se conservaron. |
| Decisión | Pendiente de revisión por el estudiante. |
| Justificación | Pendiente de completar por el estudiante. |
| Verificación | Codex verificó los 11 pares solicitados, la prueba adicional con `+x` y el cierre con `q`. Ver [evidencias de T09](../tests/evidencias/T09.md). La comprobación personal del estudiante sigue pendiente. |
| Error de IA detectado y corrección | Codex no encontró discrepancias funcionales en los errores obligatorios. La revisión personal queda pendiente. |

## Entrada 8. Validación integral de T10 (borrador)

| Campo | Registro |
| --- | --- |
| Fecha | 15 de diciembre de 2026 |
| Herramienta | Codex |
| Objetivo | Validar la versión base y distinguir las pruebas técnicas de los requisitos de entrega pendientes. |
| Prompt resumido | Ejecutar los 16 casos juntos, contrastar las salidas con el enunciado y revisar RF1 a RF8, los contratos de T03, las evidencias de T05 a T09 y la rúbrica. Conservar el código que funciona. |
| Respuesta de la IA | Codex contrastó la salida con la tabla del PDF, observó los retornos y saltos en MARS y documentó los pendientes de entrega. Conservó `src/rpn.asm` y añadió al README una sesión real y el resumen de memoria. |
| Decisión | Pendiente de revisión por el estudiante. |
| Justificación | Pendiente de completar por el estudiante. |
| Verificación | Codex comprobó los 364 bytes de la sesión oficial y repitió la prueba con observación de registros. Ver [evidencias de T10](../tests/evidencias/T10.md). La verificación personal queda pendiente. |
| Error de IA detectado y corrección | Codex fijó un límite de 50 000 instrucciones insuficiente para la serie adicional de 131 líneas. Codex detectó el corte y repitió la serie sin ese límite. La corrección corresponde a la prueba y fue realizada por Codex. |

## Entrada 9. Extensiones de T11 (borrador)

| Campo | Registro |
| --- | --- |
| Fecha | 15 de diciembre de 2026 |
| Herramienta | Codex |
| Objetivo | Incorporar cinco grupos opcionales sin alterar las salidas obligatorias. |
| Prompt resumido | Planificar primero en la especificación. Tras la aprobación, implementar T11.1 a T11.5 en orden, comprobar límites, conservar el contrato original de conversión y repetir los casos oficiales y adicionales después de cada grupo. |
| Respuesta de la IA | Codex incorporó siete destinos a la tabla y amplió el reconocimiento de literales. Documentó los códigos 5 y 6 como protecciones parciales y mantuvo los marcos de 16 bytes. |
| Decisión | El estudiante aprobó la propuesta técnica, los cinco grupos, el uso de `$s2`, las protecciones, el caso especial de resto con divisor −1 y las pruebas incrementales. La revisión del código terminado queda pendiente. |
| Justificación | Pendiente de completar por el estudiante. |
| Verificación | Codex ejecutó cinco rondas de los 16 casos oficiales, las pruebas acumuladas y las comprobaciones internas de [T11](../tests/evidencias/T11.md). La verificación personal del estudiante queda pendiente. |
| Error de IA detectado y corrección | En T11.3, el observador temporal de Codex buscaba la última carga antes de `op_suma`, que ya no era el primer destino. Codex limitó la búsqueda al despacho y repitió la comprobación. El ajuste afectó solo a la prueba. |

## Plantilla de registro

Copiar este bloque para cada interacción que se documente.

| Campo | Contenido por completar |
| --- | --- |
| Fecha | |
| Herramienta utilizada | |
| Objetivo | |
| Prompt resumido | |
| Respuesta de la IA | |
| Decisión: aceptado, modificado o rechazado | |
| Justificación | |
| Verificación | |
| Error de IA detectado, si corresponde | |

## Reflexión final

Pendiente de elaboración por el estudiante al finalizar el proyecto, a partir
del trabajo y de las verificaciones efectivamente realizados.
