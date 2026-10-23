// ==========================================
// Funciones de Entrada/Salida
// ==========================================

.text

//========================================================
// print_z
// Imprime una cadena terminada en NUL
// Entrada:
//   x1 = dirección de la cadena terminada en NUL
//========================================================
print_z:
    stp x29, x30, [sp, #-16]!       // Guardar Frame Pointer y Link Register en el stack
    mov x29, sp

    mov x2, #0                      // x2 = contador de longitud en bytes
    mov x3, x1                      // x3 = puntero auxiliar para recorrer la cadena
count_bytes:
    ldrb w4, [x3]                   // Leer un byte (carácter actual) en w4
    cbz w4, write_text              // Si es 0 (NUL), terminamos de contar
    add x3, x3, #1                  // Avanzar al siguiente carácter
    add x2, x2, #1                  // Incrementar longitud
    b count_bytes

write_text:
    mov x0, #1                      // x0 = 1 (stdout)
    mov x8, #64                     // x8 = 64 write syscall 
    svc #0                          // Llamada al sistema

    ldp x29, x30, [sp], #16         // Restaurar stack
    ret

// ========================================================
// read_line
// Lee una línea desde el teclado (stdin)
// Entrada:
//   x1 = dirección del buffer donde guardar el texto
//   x2 = tamaño máximo a leer
// Salida:
//   x0 = cantidad de bytes leídos (0 si es EOF, <0 si error)
// ========================================================
read_line:
    stp x29, x30, [sp, #-16]!       // Guardar registros en el stack
    mov x29, sp

    mov x0, #0                      // x0 = 0 (stdin)
    mov x8, #63                     // x8 = 63 read syscall
    svc #0                          // Llamada al sistema

    ldp x29, x30, [sp], #16         // Restaurar stack
    ret
