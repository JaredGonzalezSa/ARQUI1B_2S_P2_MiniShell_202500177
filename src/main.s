// ==========================================
// Ciclo principal del MiniShell
// ==========================================

.data
    prompt:          .asciz "MiniShell> "
    limit_error:     .asciz "Error: máximo 16 argumentos\n"
    unknown_text:    .asciz "Comando desconocido: "
    msg_error_read:  .asciz "Error al leer entrada.\n"

.bss
    .balign 8
    input_buffer:    .skip 256      // Buffer para almacenar la línea leída
    .balign 8
    argv:            .skip 136      // 16 punteros de 8 bytes (128) + 1 NULL final (8) = 136 bytes

.text
.global _start

.include "src/io.s"
.include "src/parser.s"
.include "src/builtins.s"

_start:
shell_loop:
    //Mostrar el prompt
    ldr x1, =prompt
    bl print_z

    //Leer comando del usuario
    ldr x1, =input_buffer
    mov x2, #255                    // Dejar 1 byte para asegurar terminador NUL
    bl read_line

    // Verificar si hubo error (< 0) o fin de entrada Ctrl+D (== 0)
    cmp x0, #0
    b.lt read_failed
    b.eq exit_shell                 // Si presiona Ctrl+D (EOF), salir limpiamente

    //Colocar terminador NUL al final de los bytes leidos: input_buffer[x0] = 0
    ldr x1, =input_buffer
    strb wzr, [x1, x0]

    //Analizar la línea (convertir input_buffer en arreglo argv)
    ldr x0, =input_buffer
    ldr x1, =argv
    mov x2, #16
    bl parse_line                   // Retorna argc en x0 o -1 16 palabras  

    // Si el usuario solo presionó Enter o espacios (argc == 0), volver al prompt
    cbz x0, shell_loop

    // Si excedió los 16 argumentos (x0 < 0), mostrar error
    cmp x0, #0
    b.lt too_many_args

    //Intentar ejecutar como comando interno (help, clear, echo, exit)
    ldr x0, =argv
    bl dispatch_builtin
    cbnz x0, shell_loop             // Si retornó 1, ya se ejecutó; volver al prompt

    //Si retornó 0.
    ldr x1, =unknown_text
    bl print_z
    ldr x2, =argv
    ldr x1, [x2]                    // Cargar argv[0]
    bl print_z
    ldr x1, =newline_text
    bl print_z
    b shell_loop

too_many_args:
    ldr x1, =limit_error
    bl print_z
    b shell_loop

read_failed:
    ldr x1, =msg_error_read
    bl print_z
exit_shell:
    bl builtin_exit
    