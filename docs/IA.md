# Bitácora de uso de IA — Calculadora RPN

Las nueve entradas documentan el trabajo de Bryan Alcarruz con ChatGPT y
Codex. La [especificación](../specs/spec.md) enlaza los commits T01 a T11.
Bryan autorizó cada publicación. La autorización acredita esa decisión,
pero por sí sola no demuestra una prueba en MARS ni la aceptación de cada
sugerencia técnica.

## Qué queda por completar

- **En cada entrada**, Bryan debe precisar qué aceptó, cambió o rechazó y
  por qué. Diferenciar las comprobaciones propias de las atribuidas a Codex.
  El apartado 8.1 exige al menos cuatro entradas completas.
- **En una entrada pertinente**, documentar un error de IA que Bryan haya
  detectado y corregido. Las incidencias de T06, T10 y T11 las corrigió Codex.
- **Al final**, escribir una reflexión personal de hasta diez líneas.

## Entrada 1. Análisis del enunciado y preparación del repositorio

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 13 de diciembre de 2026 para T01. ChatGPT para la planificación y Codex para la inicialización. |
| Objetivo | Organizar el proyecto de la calculadora RPN y preparar la documentación antes de programar en MIPS32. |
| Prompt resumido | Analizar el enunciado y planificar el trabajo mediante SDD. Para T01, revisar el entorno, clonar el repositorio y crear la estructura y las plantillas sin implementar la calculadora. |
| Aporte de la IA | Codex clonó el repositorio vacío y preparó ocho archivos, incluidas las plantillas de especificación, pruebas y bitácora. |
| Instrucción o decisión confirmada | Bryan pidió inicializar el repositorio siguiendo SDD. Bryan autorizó publicar T01 ([cba45d8](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/cba45d8e685170234d9eb443703f2c6501b67e70)). |
| Verificación de Codex | Comprobó los ocho archivos iniciales y la sincronización de `main`. Todavía no existía el programa. |
| **Pendiente de Bryan** | Precisar la fecha y los aportes de ChatGPT. Indicar qué propuestas se conservaron y cómo se revisó la estructura. |

## Entrada 2. Diseño técnico y planificación de T03

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex para la propuesta y ChatGPT como apoyo en la revisión. |
| Objetivo | Preparar un diseño sencillo de explicar en la defensa oral antes de escribir código MIPS32. |
| Prompt resumido | Usar la especificación de T02, los casos oficiales y el enunciado para definir memoria, contratos, registros, tabla de saltos y flujo de evaluación. Planificar T01 a T13 con Spec Driven Design. |
| Aporte de la IA | Codex propuso separar las dos pilas, guardar el primer operando extraído en `$s1` y devolver el carácter inválido en `$v0` cuando `$v1 = 2`. Preparó pseudocódigo, un diagrama y criterios de finalización por tarea. |
| Instrucción o decisión confirmada | Bryan aprobó el diseño técnico de T03 el 15 de diciembre. Informó que lo revisó con apoyo de ChatGPT y que no identificó impedimentos para continuar. Bryan autorizó publicar T03 ([f7fd09f](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/f7fd09f8ea375b8169f1e55b742c751770827df8)). |
| Verificación de Codex | Cotejó contratos, registros y desplazamientos con los apartados 5.1–5.2 y los anexos C y D. Fue una revisión de diseño. |
| **Pendiente de Bryan** | Explicar el motivo de la aprobación y distinguir la revisión del diseño de cualquier prueba práctica posterior. |

## Entrada 3. Lectura interactiva y conversión ASCII de T05

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Comprobar la lectura de líneas, la salida con `q` y la conversión de enteros antes de implementar la evaluación RPN. |
| Prompt resumido | Seguir RF1–RF4, el contrato de `parse_numero` y el marco de `main` de la especificación. Usar MARS 4.5 para verificar valores, cursores y registros sin avanzar a T06. |
| Aporte de la IA | Codex implementó `main` y `parse_numero` en `src/rpn.asm`. El diagnóstico de esa etapa mostraba el primer número y la posición del cursor. La multiplicación por diez suma los productos por ocho y por dos obtenidos con desplazamientos. T08 retiró ese diagnóstico. |
| Instrucción o decisión confirmada | Bryan pidió usar una comprobación temporal mientras faltaba `evaluar`. Bryan autorizó publicar T05 ([5c2317f](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/5c2317fb0036f18ffde8bf62767883e8fac6a96c)). |
| Verificación de Codex | Comprobó lectura, salida exclusiva con `q`, cursores y registros. [Evidencia de T05](../tests/evidencias/T05.md). |
| **Pendiente de Bryan** | Explicar la decisión sobre la conversión ASCII y registrar una comprobación propia del cursor, si se realizó. |

## Entrada 4. Pila de operandos de T06

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Implementar y comprobar la pila de 64 operandos antes de integrarla con la evaluación RPN. |
| Prompt resumido | Seguir RF5 y los contratos de T03 para implementar `push` y `pop` como procedimientos hoja. Probar en MARS el orden, los límites, el contador y los registros sin modificar la consola de T05. |
| Aporte de la IA | Codex usó `cantidad` como índice libre al apilar y lo redujo antes de leer el tope al retirar. En una pila vacía, `pop` informa el error por `$v1`. |
| Instrucción o decisión confirmada | Bryan pidió separar la pila de 64 enteros del stack y probarla fuera del código definitivo. Bryan autorizó publicar T06 ([a5c82a7](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/a5c82a774fbcfbad103f0865ed59ee0ea3269969)). |
| Verificación de Codex | Comprobó 146 operaciones de pila, la memoria adyacente y la regresión de T05. [Evidencia de T06](../tests/evidencias/T06.md). |
| Incidencia de Codex | Codex corrigió el límite del volcado temporal para incluir la última palabra de la prueba. |
| **Pendiente de Bryan** | Justificar el uso del contador y anotar la verificación personal del orden LIFO. |

## Entrada 5. Tabla de saltos de T07

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Verificar la selección de operadores antes de implementar la evaluación RPN. |
| Prompt resumido | Seguir RF7, el diseño de T03 y el Anexo C. Inicializar 96 entradas, validar el índice y despachar con `lw` y `jr` sin alterar la salida de T05. |
| Aporte de la IA | Codex incorporó `init_tabla` y un bloque de despacho con cinco destinos provisionales. Cada destino escribía una marca en `$t3` para identificar el salto durante las pruebas. T08 sustituyó las marcas por los operadores. |
| Instrucción o decisión confirmada | Bryan pidió cinco destinos distinguibles para comprobar el despacho antes de integrar los operadores. Bryan autorizó publicar T07 ([9911430](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/99114307c4d6d5cf96498f7646b2789dd5b9420a)). |
| Verificación de Codex | Inspeccionó las 96 entradas y probó los 256 valores posibles de un byte. Repitió T05 y T06. [Evidencia de T07](../tests/evidencias/T07.md). |
| **Pendiente de Bryan** | Indicar cómo se revisó el cálculo del índice y qué decisión se tomó sobre el despacho. |

## Entrada 6. Evaluación RPN y operadores de T08

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Evaluar expresiones completas con los cuatro operadores obligatorios. |
| Prompt resumido | Integrar la lectura, la conversión ASCII, la pila y la tabla según T03. Verificar los casos 1 a 11, la salida con `q`, los registros y la recuperación tras errores. |
| Aporte de la IA | Codex reemplazó los bloques provisionales por `evaluar` y sus destinos internos. Guardó el primer operando extraído en `$s1` antes del segundo `pop` y comprobó el divisor antes de ejecutar `div`. |
| Instrucción o decisión confirmada | Bryan solicitó retirar las comprobaciones temporales e integrar los cuatro operadores según T03. Bryan autorizó publicar T08 ([94d60ad](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/94d60adaca9102939fefa1cf3b0d037f00f1b012)). |
| Verificación de Codex | Comprobó los casos 1 a 11 y 16, los cinco códigos de retorno de la base y las regresiones de T05 a T07. [Evidencia de T08](../tests/evidencias/T08.md). |
| **Pendiente de Bryan** | Justificar el orden de los operandos y registrar qué se verificó personalmente al integrar los bloques. |

## Entrada 7. Manejo y validación de errores de T09

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Comprobar los códigos 1 a 4, los mensajes exactos y la independencia entre expresiones. |
| Prompt resumido | Revisar la implementación de T08 frente al enunciado y la especificación. Probar los casos 12 a 15 y siete entradas adicionales, cada una seguida de una expresión válida. Conservar el código que ya funciona. |
| Aporte de la IA | Codex comparó la salida byte por byte y observó los registros, la pila y las instrucciones ejecutadas en MARS. Añadió la prueba `3 4 +x` porque `++` por sí solo no distingue qué carácter se imprime. Las validaciones de T08 se conservaron. |
| Instrucción o decisión confirmada | Bryan pidió conservar las validaciones de T08 si cumplían el enunciado. Bryan autorizó publicar T09 ([290ac60](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/290ac60d55ce9bb30c74ea8782fcc56f5ef12ba2)). |
| Verificación de Codex | Comparó los mensajes y verificó la recuperación tras los 11 errores solicitados y la prueba de `+x`. [Evidencia de T09](../tests/evidencias/T09.md). |
| **Pendiente de Bryan** | Indicar qué pruebas de errores se revisaron y por qué se aceptó o modificó el tratamiento propuesto. |

## Entrada 8. Validación integral de T10

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Validar la versión base y distinguir las pruebas técnicas de los requisitos de entrega pendientes. |
| Prompt resumido | Ejecutar los 16 casos juntos, contrastar las salidas con el enunciado y revisar RF1 a RF8, los contratos de T03, las evidencias de T05 a T09 y la rúbrica. Conservar el código que funciona. |
| Aporte de la IA | Codex contrastó la salida con la tabla del PDF, observó los retornos y saltos en MARS y documentó los pendientes de entrega. Conservó `src/rpn.asm` y añadió al README una sesión real y el resumen de memoria. |
| Instrucción o decisión confirmada | Bryan solicitó validar la base antes de elegir extensiones y mantener el código que funcionara. Bryan autorizó publicar T10 ([39ceddf](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/39ceddfa1d817a0dc138d0174e873b1a5911aff3)). |
| Verificación de Codex | Comparó los 364 bytes de salida de los 16 casos en una sesión y observó los contratos de los seis procedimientos. [Evidencia de T10](../tests/evidencias/T10.md). |
| Incidencia de Codex | Codex fijó un límite de 50 000 instrucciones insuficiente para la serie adicional de 131 líneas. Codex detectó el corte y repitió la serie sin ese límite. La corrección corresponde a la prueba y fue realizada por Codex. |
| **Pendiente de Bryan** | Explicar qué evidencias se revisaron para decidir el cierre de la versión base. |

## Entrada 9. Extensiones de T11

| Campo | Registro |
| --- | --- |
| Fecha y herramienta | 15 de diciembre de 2026. Codex. |
| Objetivo | Incorporar cinco grupos opcionales sin alterar las salidas obligatorias. |
| Prompt resumido | Planificar primero en la especificación. Tras la aprobación, implementar T11.1 a T11.5 en orden, comprobar límites, conservar el contrato original de conversión y repetir los casos oficiales y adicionales después de cada grupo. |
| Aporte de la IA | Codex incorporó siete destinos a la tabla y amplió el reconocimiento de literales. Documentó los códigos 5 y 6 como protecciones parciales y mantuvo los marcos de 16 bytes. |
| Instrucción o decisión confirmada | Bryan aprobó los cinco grupos, los siete destinos, el uso de `$s2`, los códigos 5 y 6, la protección de capacidad y rango, el resto con divisor −1 y la regresión tras cada grupo. Bryan autorizó publicar T11 ([4ea0020](https://github.com/bryan-alcarruz/CalculadoraRPN_EdeCo/commit/4ea00204300614ef73cd67e72551822d6b1666a4)). |
| Verificación de Codex | Repitió los 16 casos tras cada grupo y comprobó los 70 casos acumulados, el balance del stack y la recuperación tras errores. [Evidencia de T11](../tests/evidencias/T11.md). |
| Incidencia de Codex | En T11.3, el observador temporal de Codex buscaba la última carga antes de `op_suma`, que ya no era el primer destino. Codex limitó la búsqueda al despacho y repitió la comprobación. El ajuste afectó solo a la prueba. |
| **Pendiente de Bryan** | Justificar la selección aprobada y anotar qué se comprobó personalmente en el código terminado. |

## Revisión documental de T12

El 15 de diciembre de 2026, Bryan pidió a Codex consolidar estas nueve
entradas y contrastar el README y la especificación con el código publicado.
Codex revisó las fuentes, repitió los casos documentados y preparó la
[guía de defensa](guia-defensa.md). La revisión de Bryan queda pendiente.

## Error de IA detectado y corregido por el estudiante

**Pendiente de Bryan.** Completar en la entrada correspondiente o indicar
aquí su número. Si todavía no se ha identificado un caso real, mantener
este apartado abierto.

| Dato | Aporte personal pendiente |
| --- | --- |
| Entrada y propuesta original | ¿Qué recomendó o produjo la IA? |
| Detección | ¿Qué observaste y por qué era incorrecto? |
| Corrección propia | ¿Qué cambiaste tú? |
| Comprobación | ¿Qué resultado obtuviste antes y después? |

## Reflexión final

**Pendiente de Bryan, máximo diez líneas.** Explicar con un ejemplo en qué
ayudó la IA, qué no resolvió y qué se aprendió al analizar o probar la
solución que habría quedado sin entender al copiarla.
