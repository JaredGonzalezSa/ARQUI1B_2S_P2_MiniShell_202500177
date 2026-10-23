// ==========================================
// Parser de línea y comparación de cadenas
// ==========================================

.text

//========================================================
// parse_line
// Separa el buffer en palabras y llena argv
// Entrada:
//   x0 = dirección del buffer de entrada
//   x1 = dirección del arreglo argv
//   x2 = máximo de argumentos permitidos (16)
// Salida:
//   x0 = argc (cantidad de palabras) o -1 si excede el máximo
//========================================================
parse_line:
    stp x29, x30, [sp, #-16]!       // Guardar registros en el stack
    mov x29, sp

    mov x3, x0                      // x3 = Posición actual del buffer
    mov x4, #0                      // x4 = Cantidad de argumentos (argc)
    mov x5, x1                      // x5 = Siguiente posición de argv

skip_separators:
    ldrb w6, [x3]                   // Leer carácter actual
    cbz w6, parse_done              // Si es fin de cadena (0), terminar
    cmp w6, #' '                    // ¿Es espacio (ASCII 32)?
    b.eq erase_separator
    cmp w6, #9                      // ¿Es tabulación '\t' (ASCII 9)?
    b.eq erase_separator
    cmp w6, #10                     // ¿Es salto de línea '\n' (ASCII 10)?
    b.eq erase_separator
    cmp w6, #13                     // ¿Es retorno de carro '\r' (ASCII 13)?
    b.eq erase_separator

    cmp x4, x2                      // Verificar si ya alcanzamos el límite de 16 argumentos
    b.ge parse_overflow             // Dejar espacio para el NULL final

    str x3, [x5]                    // Guardar la dirección de inicio de la palabra en argv[argc]
    add x5, x5, #8                  // Avanzar al siguiente puntero de 64 bits (8 bytes)
    add x4, x4, #1                  // Incrementar argc

scan_word:
    ldrb w6, [x3]                   // Leer carácter dentro de la palabra
    cbz w6, parse_done              // Si es NUL, terminar
    cmp w6, #' '                    // Si encuentra espacio, termina la palabra actual
    b.eq erase_separator
    cmp w6, #9                      // Si encuentra tabulación, termina la palabra
    b.eq erase_separator
    cmp w6, #10                     // Si encuentra '\n', termina la palabra
    b.eq erase_separator
    cmp w6, #13                     // Si encuentra '\r', termina la palabra
    b.eq erase_separator
    add x3, x3, #1                  // Seguir avanzando dentro de la palabra
    b scan_word

erase_separator:
    strb wzr, [x3]                  // Reemplazar separador con NUL (0) para terminar la palabra
    add x3, x3, #1                  // Avanzar al siguiente carácter
    b skip_separators

parse_done:
    str xzr, [x5]                   // argv[argc] = NULL (requerido por execve y echo)
    mov x0, x4                      // Retornar argc en x0
    ldp x29, x30, [sp], #16         // Restaurar stack
    ret

parse_overflow:
    str xzr, [x5]                   // Mantener argv terminado en NULL
    mov x0, #-1                     // Retornar -1 indicando exceso de argumentos
    ldp x29, x30, [sp], #16         // Restaurar stack
    ret

//========================================================
// string_equal
// Compara dos cadenas terminadas en NUL
// Entrada:
//   x0 = dirección de cadena 1
//   x1 = dirección de cadena 2
// Salida:
//   x0 = 1 si son exactamente iguales, 0 si son distintas
//========================================================
string_equal:
    stp x29, x30, [sp, #-16]!       // Guardar registros en el stack
    mov x29, sp

compare_byte:
    ldrb w2, [x0]                   // Leer byte de cadena 1
    ldrb w3, [x1]                   // Leer byte de cadena 2
    cmp w2, w3                      // Comparar ambos caracteres
    b.ne unequal                    // Si son distintos, entonces no son iguales 
    cbz w2, equal                   // Si ambos son iguales y llegaron a NUL (0), son iguales
    add x0, x0, #1                  // Siguiente byte cadena 1
    add x1, x1, #1                  // Siguiente byte cadena 2
    b compare_byte

equal:
    mov x0, #1                      // Retornar 1 (iguales)
    ldp x29, x30, [sp], #16
    ret

unequal:
    mov x0, #0                      // Retornar 0 (distintas)
    ldp x29, x30, [sp], #16
    ret
