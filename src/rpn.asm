# PEP 3 - Calculadora RPN | Bryan Alcarruz
# T06: pila de operandos. La consola conserva el diagnostico de T05.

.data
.align 2
buffer:     .space 128
pila_rpn:   .space 256      # 64 enteros de 4 bytes.
cantidad:   .word 0          # Numero de operandos activos.
jump_table: .space 384

prompt:     .asciiz "RPN> "
despedida:  .asciiz "Fin del programa.\n"
prueba_num: .asciiz "[T05] Primer numero: "
prueba_pos: .asciiz " | Cursor: "
prueba_sin: .asciiz "[T05] Sin numero inicial.\n"

.text
.globl main

# main (no hoja)
# Proposito: leer lineas y probar la conversion hasta recibir q exacta.
# Entradas: ninguna.
# Salidas: mensajes de consola y fin del programa con syscall 10.
# Modifica: $a0, $a1, $v0, $v1, $t0-$t2, $s0, $s1, $ra y $sp.
# Preserva: $s0, $s1 y $ra en un marco de 16 bytes. Restaura $sp al salir.
main:
    addiu $sp, $sp, -16
    sw    $s0, 0($sp)
    sw    $s1, 4($sp)
    sw    $ra, 8($sp)

leer_linea:
    li    $v0, 4
    la    $a0, prompt
    syscall

    li    $v0, 8
    la    $a0, buffer
    li    $a1, 128
    syscall

    # Comprobar q antes de saltar espacios. Solo puede seguir LF o NUL.
    lb    $t0, 0($a0)
    bne   $t0, 'q', prueba_t05
    lb    $t1, 1($a0)
    beqz  $t1, terminar
    beq   $t1, 10, terminar

    # Inicio provisional T05. Sustituir por la llamada a evaluar en T08.
prueba_t05:
    lb    $t0, 0($a0)
    bne   $t0, 32, prueba_digito
    addiu $a0, $a0, 1
    j     prueba_t05

prueba_digito:
    blt   $t0, '0', prueba_sin_numero
    bgt   $t0, '9', prueba_sin_numero
    jal   parse_numero
    move  $s0, $v0          # Guardar el valor antes de preparar las syscalls.
    la    $t0, buffer
    subu  $s1, $v1, $t0     # Posicion del siguiente caracter, desde cero.

    li    $v0, 4
    la    $a0, prueba_num
    syscall
    li    $v0, 1
    move  $a0, $s0
    syscall
    li    $v0, 4
    la    $a0, prueba_pos
    syscall
    li    $v0, 1
    move  $a0, $s1
    syscall
    li    $v0, 11
    li    $a0, 10
    syscall
    j     leer_linea

prueba_sin_numero:
    li    $v0, 4
    la    $a0, prueba_sin
    syscall
    j     leer_linea
    # Fin provisional T05.

terminar:
    li    $v0, 4
    la    $a0, despedida
    syscall
    lw    $s0, 0($sp)
    lw    $s1, 4($sp)
    lw    $ra, 8($sp)
    addiu $sp, $sp, 16
    li    $v0, 10
    syscall

# parse_numero (hoja)
# Proposito: convertir digitos ASCII de un entero entre 0 y 2147483647.
# Entrada: $a0 apunta al primer digito.
# Salidas: $v0 contiene el valor y $v1 apunta al primer byte no decimal.
# Modifica: $v0, $v1, $t0, $t1 y $t2. No necesita marco de stack.
parse_numero:
    move  $v0, $zero
    move  $v1, $a0

leer_digito:
    lb    $t0, 0($v1)
    blt   $t0, '0', fin_numero
    bgt   $t0, '9', fin_numero
    addiu $t0, $t0, -48     # ASCII de '0' = 48.
    sll   $t1, $v0, 3       # valor * 8
    sll   $t2, $v0, 1       # valor * 2
    addu  $v0, $t1, $t2     # valor * 10
    addu  $v0, $v0, $t0     # Incorporar el nuevo digito.
    addiu $v1, $v1, 1
    j     leer_digito

fin_numero:
    jr    $ra               # El cursor queda sobre el separador o terminador.

# push (hoja)
# Proposito: apilar un entero en pila_rpn. Requiere cantidad < 64.
# Entrada: $a0 contiene el entero.
# Salidas: sin valor de retorno. Actualiza pila_rpn y cantidad.
# Modifica: $t0, $t1 y $t2. No usa el stack del sistema.
push:
    lw    $t0, cantidad
    sll   $t1, $t0, 2       # Indice libre * 4 bytes por entero.
    la    $t2, pila_rpn
    addu  $t2, $t2, $t1
    sw    $a0, 0($t2)
    addiu $t0, $t0, 1
    sw    $t0, cantidad
    jr    $ra

# pop (hoja)
# Proposito: retirar el ultimo operando si la pila contiene elementos.
# Entradas: ninguna.
# Salidas: $v1 = 0 y valor en $v0 al extraer. Si esta vacia, $v1 = 1
# y se ignora $v0. En ese caso cantidad no cambia.
# Modifica: $t0, $t1, $t2, $v0 y $v1. No usa el stack del sistema.
pop:
    lw    $t0, cantidad
    beqz  $t0, pop_vacia    # Evitar el indice -1 y cualquier lectura de pila.
    addiu $t0, $t0, -1      # El tope estaba en cantidad - 1.
    sw    $t0, cantidad
    sll   $t1, $t0, 2
    la    $t2, pila_rpn
    addu  $t2, $t2, $t1
    lw    $v0, 0($t2)
    li    $v1, 0
    jr    $ra

pop_vacia:
    li    $v1, 1
    jr    $ra
