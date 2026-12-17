# PEP 3 - Calculadora RPN | Bryan Alcarruz
# Calculadora de enteros de 32 bits con tabla de saltos.

.data
.align 2
buffer:     .space 128
pila_rpn:   .space 256      # 64 enteros de 4 bytes.
cantidad:   .word 0          # Numero de operandos activos.
jump_table: .space 384

prompt:     .asciiz "RPN> "
despedida:  .asciiz "Fin del programa.\n"
resultado:      .asciiz "Resultado: "
msg_pila:       .asciiz "Error: pila insuficiente\n"
msg_operador:   .asciiz "Error: operador invalido '"
fin_operador:   .asciiz "'\n"
msg_division:   .asciiz "Error: division por cero\n"
msg_incompleta: .asciiz "Error: expresion incompleta\n"
msg_llena:      .asciiz "Error: desbordamiento de pila\n"
msg_numero:     .asciiz "Error: numero invalido\n"

.text
.globl main

# main (no hoja)
# Proposito: inicializar la tabla, leer expresiones y mostrar las respuestas.
# Entradas: ninguna.
# Salidas: mensajes de consola y fin del programa con syscall 10.
# Modifica: $a0, $a1, $v0, $v1, $t0-$t2, $s0, $s1, $ra, $sp y HI/LO.
# Preserva: $s0, $s1 y $ra en un marco de 16 bytes. Restaura $sp al salir.
main:
    addiu $sp, $sp, -16
    sw    $s0, 0($sp)
    sw    $s1, 4($sp)
    sw    $ra, 8($sp)
    jal   init_tabla        # Una vez por sesion, antes del ciclo.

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
    bne   $t0, 'q', procesar_linea
    lb    $t1, 1($a0)
    beqz  $t1, terminar
    beq   $t1, 10, terminar

procesar_linea:
    jal   evaluar           # $a0 sigue apuntando al inicio de buffer.
    move  $s0, $v0          # Una syscall reutiliza $v0 para el servicio.
    move  $s1, $v1
    beqz  $s1, imprimir_resultado

    # Seleccionar el mensaje segun el codigo devuelto por evaluar.
    beq   $s1, 2, imprimir_operador
    la    $a0, msg_pila
    beq   $s1, 1, imprimir_mensaje
    la    $a0, msg_division
    beq   $s1, 3, imprimir_mensaje
    la    $a0, msg_llena
    beq   $s1, 5, imprimir_mensaje
    la    $a0, msg_numero
    beq   $s1, 6, imprimir_mensaje
    la    $a0, msg_incompleta

imprimir_mensaje:
    li    $v0, 4
    syscall
    j     leer_linea

imprimir_operador:
    li    $v0, 4
    la    $a0, msg_operador
    syscall
    li    $v0, 11
    move  $a0, $s0          # Primer caracter del token invalido.
    syscall
    la    $a0, fin_operador
    j     imprimir_mensaje

imprimir_resultado:
    li    $v0, 4
    la    $a0, resultado
    syscall
    li    $v0, 1
    move  $a0, $s0
    syscall
    li    $v0, 11
    li    $a0, 10
    syscall
    j     leer_linea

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

# evaluar (no hoja)
# Proposito: evaluar una expresion RPN sin realizar entrada ni salida.
# Entrada: $a0 apunta a la cadena terminada en LF o NUL.
# Salidas: $v1 = 0 con resultado en $v0, o error 1 (faltan operandos),
# 2 (operador invalido, caracter en $v0), 3 (division por cero),
# 4 (sobran operandos), 5 (pila llena) o 6 (numero invalido).
# Modifica: $a0, $v0, $v1, $t0-$t2, $s0-$s2, $ra, $sp, HI/LO y pila RPN.
# Preserva: $s0-$s2 y $ra en un marco de 16 bytes. Salida comun.
evaluar:
    addiu $sp, $sp, -16
    sw    $s0, 0($sp)
    sw    $s1, 4($sp)
    sw    $ra, 8($sp)
    sw    $s2, 12($sp)      # Segundo valor de op_swap.
    move  $s0, $a0          # Cursor de la expresion.
    sw    $zero, cantidad   # Descartar incluso los restos de una linea con error.

leer_token:
    lbu   $t0, 0($s0)
    beqz  $t0, fin_expresion
    beq   $t0, 10, fin_expresion
    beq   $t0, 32, avanzar
    blt   $t0, '0', validar_operador
    bgt   $t0, '9', validar_operador

    move  $a0, $s0
convertir_literal:
    jal   parse_numero
    beqz  $v1, numero_invalido
    lbu   $t0, 0($s0)       # Recuperar el comienzo del token tras el jal.
    bne   $t0, '-', literal_positivo

    # Un literal negativo debe terminar en espacio, LF o NUL.
    lbu   $t1, 0($v1)
    beqz  $t1, aplicar_signo
    beq   $t1, 10, aplicar_signo
    bne   $t1, 32, op_invalido
aplicar_signo:
    subu  $v0, $zero, $v0   # 0 - 0x80000000 representa -2147483648.
    j     apilar_literal

literal_positivo:
    bltz  $v0, numero_invalido  # La magnitud 2147483648 solo admite signo menos.
    # Un literal positivo tambien debe terminar en espacio, LF o NUL.
    lbu   $t1, 0($v1)
    beqz  $t1, apilar_literal
    beq   $t1, 10, apilar_literal
    bne   $t1, 32, numero_invalido

apilar_literal:
    move  $s0, $v1          # Ya apunta al separador o al fin de la linea.
    lw    $t0, cantidad
    bge   $t0, 64, pila_llena
    move  $a0, $v0
    jal   push
    j     leer_token

validar_operador:
    lbu   $t1, 1($s0)
    beqz  $t1, despacho
    beq   $t1, 10, despacho
    beq   $t1, 32, despacho

    # Un token de varios caracteres puede empezar por un signo y un digito.
    # La resta de un solo caracter ya siguio la ruta de la tabla.
    bne   $t0, '-', op_invalido
    blt   $t1, '0', op_invalido
    bgt   $t1, '9', op_invalido
    addiu $a0, $s0, 1       # Saltar solo el signo y conservar el cursor.
    j     convertir_literal

despacho:
    addiu $t1, $t0, -32     # Indice = ASCII - 32.
    bltz  $t1, op_invalido
    slti  $t2, $t1, 96
    beqz  $t2, op_invalido  # Ningun acceso a la tabla fuera de 0..95.
    sll   $t1, $t1, 2       # Cuatro bytes por direccion.
    la    $t2, jump_table
    addu  $t2, $t2, $t1
    lw    $t2, 0($t2)       # Cargar el destino almacenado en la entrada.
    jr    $t2               # Salto indirecto sin modificar $ra.

op_dup:
    lw    $t0, cantidad
    beqz  $t0, pila_insuficiente
    bge   $t0, 64, pila_llena  # Rechazar antes de retirar el tope.
    jal   pop
    move  $s1, $v0
    move  $a0, $s1
    jal   push              # Reponer el original.
    move  $a0, $s1          # Apilar la copia por la ruta comun.
    j     apilar_resultado

op_swap:
    lw    $t0, cantidad
    blt   $t0, 2, pila_insuficiente
    jal   pop
    move  $s1, $v0          # b era el tope.
    jal   pop
    move  $s2, $v0          # Preservar a durante el primer push.
    move  $a0, $s1
    jal   push
    move  $a0, $s2          # a queda arriba de b.
    j     apilar_resultado

    # Operadores unarios: reemplazar solo el tope.
op_not:
    lw    $t0, cantidad
    beqz  $t0, pila_insuficiente
    jal   pop
    nor   $a0, $v0, $zero   # Complementar los 32 bits.
    j     apilar_resultado

op_neg:
    lw    $t0, cantidad
    beqz  $t0, pila_insuficiente
    jal   pop
    subu  $a0, $zero, $v0   # Cambiar el signo sin excepcion por overflow.
    j     apilar_resultado

    # Operadores binarios. Con dos valores, ambos pop son seguros.
    # El primero entrega b y el segundo sobrescribe $v0 con a.
op_suma:
    lw    $t0, cantidad
    blt   $t0, 2, pila_insuficiente
    jal   pop
    move  $s1, $v0
    jal   pop
    addu  $a0, $v0, $s1
    j     apilar_resultado

op_resta:
    lw    $t0, cantidad
    blt   $t0, 2, pila_insuficiente
    jal   pop
    move  $s1, $v0
    jal   pop
    subu  $a0, $v0, $s1     # a - b
    j     apilar_resultado

op_mult:
    lw    $t0, cantidad
    blt   $t0, 2, pila_insuficiente
    jal   pop
    move  $s1, $v0
    jal   pop
    mul   $a0, $v0, $s1
    j     apilar_resultado

op_and:
    lw    $t0, cantidad
    blt   $t0, 2, pila_insuficiente
    jal   pop
    move  $s1, $v0
    jal   pop
    and   $a0, $v0, $s1
    j     apilar_resultado

op_or:
    lw    $t0, cantidad
    blt   $t0, 2, pila_insuficiente
    jal   pop
    move  $s1, $v0
    jal   pop
    or    $a0, $v0, $s1
    j     apilar_resultado

op_mod:
    lw    $t0, cantidad
    blt   $t0, 2, pila_insuficiente
    jal   pop
    move  $s1, $v0
    jal   pop
    beqz  $s1, division_cero
    move  $a0, $zero
    beq   $s1, -1, apilar_resultado  # Resto cero incluso con -2147483648.
    div   $v0, $s1
    mfhi  $a0               # HI contiene el resto con signo.
    j     apilar_resultado

op_div:
    lw    $t0, cantidad
    blt   $t0, 2, pila_insuficiente
    jal   pop
    move  $s1, $v0
    jal   pop
    beqz  $s1, division_cero
    div   $v0, $s1          # Division con signo de a por b.
    mflo  $a0               # LO contiene el cociente truncado hacia cero.

apilar_resultado:
    # Los pop liberaron espacio. op_dup ya comprobo que cabe la copia.
    jal   push
avanzar:
    addiu $s0, $s0, 1       # Consumir un operador o un espacio.
    j     leer_token

fin_expresion:
    lw    $t0, cantidad
    beqz  $t0, pila_insuficiente
    bgt   $t0, 1, expresion_incompleta
    jal   pop               # El pop final ya devuelve el resultado y $v1 = 0.
    j     fin_evaluar

op_invalido:
    move  $v0, $t0          # El despacho conserva el primer byte del token.
    li    $v1, 2
    j     fin_evaluar

pila_insuficiente:
    li    $v1, 1
    j     error_sin_valor
division_cero:
    li    $v1, 3
    j     error_sin_valor
expresion_incompleta:
    li    $v1, 4
    j     error_sin_valor
pila_llena:
    li    $v1, 5
    j     error_sin_valor
numero_invalido:
    li    $v1, 6
error_sin_valor:
    move  $v0, $zero

fin_evaluar:
    lw    $s2, 12($sp)
    lw    $s0, 0($sp)
    lw    $s1, 4($sp)
    lw    $ra, 8($sp)
    addiu $sp, $sp, 16
    jr    $ra

# parse_numero (hoja)
# Proposito: convertir digitos ASCII en una magnitud sin signo hasta 2147483648.
# Entrada: $a0 apunta al primer digito.
# Salidas: $v0 contiene la magnitud y $v1 apunta al primer byte no decimal.
# Si se supera el limite, $v1 = 0 y se ignora $v0.
# Modifica: $v0, $v1, $t0, $t1 y $t2. No necesita marco de stack.
parse_numero:
    move  $v0, $zero
    move  $v1, $a0

leer_digito:
    lb    $t0, 0($v1)
    blt   $t0, '0', fin_numero
    bgt   $t0, '9', fin_numero
    addiu $t0, $t0, -48     # ASCII de '0' = 48.
    # Antes de multiplicar, comprobar que 10 * valor + digito <= 2147483648.
    li    $t1, 214748364
    bgtu  $v0, $t1, exceso_magnitud
    bne   $v0, $t1, acumular
    bgt   $t0, 8, exceso_magnitud
acumular:
    sll   $t1, $v0, 3       # valor * 8
    sll   $t2, $v0, 1       # valor * 2
    addu  $v0, $t1, $t2     # valor * 10
    addu  $v0, $v0, $t0     # Incorporar el nuevo digito.
    addiu $v1, $v1, 1
    j     leer_digito

exceso_magnitud:
    move  $v1, $zero        # Direccion nula reservada para el error de rango.
fin_numero:
    jr    $ra

# push (hoja)
# Proposito: apilar un entero en pila_rpn si hay espacio (cantidad < 64).
# Entrada: $a0 contiene el entero.
# Salidas: sin valor de retorno. Actualiza pila_rpn y cantidad.
# Modifica: $t0, $t1 y $t2. No usa el stack del sistema.
push:
    lw    $t0, cantidad
    bge   $t0, 64, push_fin     # Guarda interna para no escribir fuera de pila_rpn.
    sll   $t1, $t0, 2           # Indice libre * 4 bytes por entero.
    la    $t2, pila_rpn
    addu  $t2, $t2, $t1
    sw    $a0, 0($t2)
    addiu $t0, $t0, 1
    sw    $t0, cantidad
push_fin:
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

# init_tabla (hoja)
# Proposito: inicializar las 96 direcciones para los codigos ASCII 32 a 127.
# Entradas: ninguna.
# Salidas: jump_table queda lista en memoria, sin valor de retorno.
# Modifica: $t0, $t1 y $t2. No necesita marco de stack.
init_tabla:
    la    $t0, jump_table
    la    $t1, op_invalido
    li    $t2, 96

llenar_tabla:
    sw    $t1, 0($t0)
    addiu $t0, $t0, 4       # Avanzar a la siguiente palabra.
    addiu $t2, $t2, -1
    bnez  $t2, llenar_tabla

    la    $t0, jump_table   # Volver a la base para aplicar los desplazamientos.
    la    $t1, op_mult
    sw    $t1, 40($t0)      # '*' = (42 - 32) * 4
    la    $t1, op_suma
    sw    $t1, 44($t0)      # '+' = (43 - 32) * 4
    la    $t1, op_resta
    sw    $t1, 52($t0)      # '-' = (45 - 32) * 4
    la    $t1, op_div
    sw    $t1, 60($t0)      # '/' = (47 - 32) * 4
    la    $t1, op_and
    sw    $t1, 24($t0)      # '&' = (38 - 32) * 4
    la    $t1, op_or
    sw    $t1, 368($t0)     # '|' = (124 - 32) * 4
    la    $t1, op_mod
    sw    $t1, 20($t0)      # '%' = (37 - 32) * 4
    la    $t1, op_not
    sw    $t1, 376($t0)     # '~' = (126 - 32) * 4
    la    $t1, op_neg
    sw    $t1, 312($t0)     # 'n' = (110 - 32) * 4
    la    $t1, op_dup
    sw    $t1, 272($t0)     # 'd' = (100 - 32) * 4
    la    $t1, op_swap
    sw    $t1, 332($t0)     # 's' = (115 - 32) * 4
    jr    $ra
