// ==========================================
// src/main.s - Punto de entrada del MiniShell
// ==========================================

.data
    prompt:         .asciz "MiniShell> "
    prompt_len      = . - prompt
    
    msg_error_read: .asciz "Error al leer entrada.\n"
    len_error_read  = . - msg_error_read

.bss
    .balign 8
    input_buffer:   .skip 128       // Buffer de 128 bytes para el comando del usuario

.text
.global _start
.include "src/io.s"                 // Incluimos nuestras funciones de E/S

_start:
shell_loop:
    // 1. Imprimir el prompt
    ldr x1, =prompt
    mov x2, prompt_len
    bl print_string                 // Llamada a función modular (usa el stack)

    // 2. Limpiar el buffer antes de leer para no dejar basura de comandos anteriores
    ldr x0, =input_buffer
    mov x1, #128
    bl clean_buffer

    // 3. Leer entrada del usuario con syscall read (63)
    mov x0, #0                      // File descriptor 0 (stdin)
    ldr x1, =input_buffer           // Dónde guardar lo leído
    mov x2, #128                    // Cuántos bytes leer máximo
    mov x8, #63                     // Syscall read
    svc #0                          // Ejecutar syscall
    
    // Verificar si read devolvió un error (x0 < 0)
    cmp x0, #0
    b.lt handle_read_error

    // Si el usuario solo presiona Enter, x0 será 1 (solo lee el '\n')
    // Por ahora, si es 1, simplemente volvemos a mostrar el prompt
    cmp x0, #1
    b.eq shell_loop

    ldr x1, =input_buffer
    mov x2, x0                      // Imprimimos la misma cantidad de bytes leídos
    bl print_string

    // Repetir el ciclo infinito
    b shell_loop

handle_read_error:
    ldr x1, =msg_error_read
    mov x2, len_error_read
    bl print_string
    
    // Terminar programa en caso de fallo crítico
    mov x0, #1
    mov x8, #93                     // Syscall exit (93)
    svc #0