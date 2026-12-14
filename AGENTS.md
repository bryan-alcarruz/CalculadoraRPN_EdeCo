# Instrucciones para Codex — Calculadora RPN

Estas instrucciones corresponden al proyecto universitario individual de Bryan
Alcarruz para Estructura de Computadores de la Universidad de Santiago de Chile.

- Leer `specs/spec.md` antes de implementar cualquier tarea. Mientras su contenido
  esté pendiente de elaboración y aprobación, no iniciar la implementación.
- Respetar las decisiones técnicas aprobadas por el estudiante.
- Trabajar únicamente en la tarea solicitada.
- No introducir funcionalidades o dependencias innecesarias.
- Mantener el programa completo en `src/rpn.asm`.
- Garantizar compatibilidad con MARS 4.5 y su configuración predeterminada.
- Respetar la convención de llamada MIPS.
- Mantener separadas la pila de operandos y el stack del sistema.
- Implementar el despacho de operadores mediante una tabla de saltos con `lw`
  y `jr`, sin cadenas de comparaciones para seleccionar operadores.
- Utilizar código sencillo, legible y apropiado para un proyecto universitario.
  El estudiante debe comprender y poder explicar todo el código en su defensa oral.
- Documentar cada procedimiento con propósito, entradas, salidas, registros
  modificados y clasificación hoja/no hoja.
- Explicar las modificaciones realizadas y su justificación.
- Informar de posibles inconsistencias con la especificación antes de modificar
  el diseño.
- No inventar resultados de pruebas ni entradas de la bitácora de IA.
- No realizar commits, push ni tags sin autorización explícita.
- Mantener la documentación en español.
