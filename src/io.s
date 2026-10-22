// ==========================================
// src/io.s - Funciones de Entrada/Salida
// ==========================================

.text

// ----------------------------------------------------
// print_string
// Imprime una cadena en la consola
// Parámetros:
//   x1: Dirección de la cadena
//   x2: Longitud de la cadena
// ----------------------------------------------------
print_string:
    stp x29, x30, [sp, #-16]!       // Prólogo: Guardar Frame Pointer y Link Register
    mov x29, sp

    mov x0, #1                      // File descriptor 1 (stdout)
    mov x8, #64                     // Syscall write
    svc #0

    ldp x29, x30, [sp], #16         // Epílogo: Restaurar registros
    ret

// ----------------------------------------------------
// clean_buffer
// Llena un buffer con ceros (null bytes)
// Parámetros:
//   x0: Dirección base del buffer
//   x1: Tamaño en bytes a limpiar
// ----------------------------------------------------
clean_buffer:
    stp x29, x30, [sp, #-16]!       // Prólogo
    mov x29, sp

    mov x2, #0                      // Contador = 0
.L_clean_loop:
    cmp x2, x1                      // ¿Contador == Tamaño?
    b.ge .L_clean_done
    
    strb wzr, [x0, x2]              // Guardar byte 0 (wzr) en la posición [x0 + x2]
    add x2, x2, #1                  // Contador++
    b .L_clean_loop

.L_clean_done:
    ldp x29, x30, [sp], #16         // Epílogo
    ret