// ================================================
// src/builtins.s - Comandos internos del MiniShell
// ================================================

.data
    name_clear:   .asciz "clear"
    name_help:    .asciz "help"
    name_echo:    .asciz "echo"
    name_exit:    .asciz "exit"

    help_text:    .asciz "Comandos internos disponibles:\n  help  - Muestra esta ayuda\n  clear - Limpia la pantalla\n  echo  - Imprime argumentos en consola\n  exit  - Termina el MiniShell\n"
    clear_text:   .asciz "\033[2J\033[H"
    space_text:   .asciz " "
    newline_text: .asciz "\n"

.text

//========================================================
// dispatch_builtin
// Verifica si argv[0] es un comando interno y lo ejecuta
// Entrada:
//   x0 = direccion de argv
// Salida:
//   x0 = 1 si era un comando interno y se ejecuto 0 si no lo es
//========================================================
dispatch_builtin:
    stp x19, x30, [sp, #-16]!       // Guardar x19 (callee-saved) y x30 (LR)
    mov x19, x0                     // Guardar puntero a argv en x19

    ldr x0, [x19]                   // Cargar dirección de argv[0]
    cbz x0, not_builtin             // Si argv[0] es NULL, no hacer nada

    // ¿Es "help"?
    ldr x1, =name_help
    bl string_equal
    cbnz x0, do_help

    // ¿Es "echo"?
    ldr x0, [x19]
    ldr x1, =name_echo
    bl string_equal
    cbnz x0, do_echo

    // ¿Es "clear"?
    ldr x0, [x19]
    ldr x1, =name_clear
    bl string_equal
    cbnz x0, do_clear

    // ¿Es "exit"?
    ldr x0, [x19]
    ldr x1, =name_exit
    bl string_equal
    cbnz x0, do_exit

not_builtin:
    mov x0, #0                      // No es comando interno, retornar 0
    b dispatch_done

do_help:
    bl builtin_help
    b recognized

do_echo:
    mov x0, x19                     // Pasar argv a builtin_echo
    bl builtin_echo
    b recognized

do_clear:
    bl builtin_clear
    b recognized

do_exit:
    bl builtin_exit
    b recognized

recognized:
    mov x0, #1                      // Sí era comando interno 1

dispatch_done:
    ldp x19, x30, [sp], #16         // Restaurar x19 y x30
    ret

//========================================================
// builtin_help: Muestra la lista de comandos
//========================================================      
builtin_help:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    ldr x1, =help_text
    bl print_z

    ldp x29, x30, [sp], #16
    ret

//========================================================          
// builtin_clear: Limpia la consola mediante códigos ANSI
//========================================================
builtin_clear:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    ldr x1, =clear_text
    bl print_z

    ldp x29, x30, [sp], #16
    ret

//========================================================
// builtin_echo: Imprime desde argv[1] separado por espacios
// Entrada:
//   x0 = dirección de argv
//========================================================
builtin_echo:
    stp x19, x30, [sp, #-16]!
    add x19, x0, #8                 // Comenzar en argv[1] (saltar argv[0] que es "echo")

echo_word:
    ldr x1, [x19]                   // Cargar dirección de la palabra actual
    cbz x1, echo_newline            // Si es NULL, terminamos de imprimir palabras
    bl print_z                      // Imprimir palabra actual

    add x19, x19, #8                // Avanzar al siguiente argumento
    ldr x0, [x19]                   // Revisar si existe un siguiente argumento
    cbz x0, echo_newline            // Si el siguiente es NULL, no imprimir espacio extra

    ldr x1, =space_text             // Imprimir espacio entre palabras
    bl print_z
    b echo_word

echo_newline:
    ldr x1, =newline_text           // Imprimir salto de línea al final de echo
    bl print_z
    ldp x19, x30, [sp], #16
    ret

//========================================================          
// builtin_exit: Termina la ejecución del MiniShell con código 0
//========================================================
builtin_exit:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    mov x0, #0                      // Código de salida 0
    mov x8, #93                     // Syscall exit (93)
    svc #0
    