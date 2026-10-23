// ==========================================
// Ejecución de comandos externos
// ==========================================

.data
    bin_prefix:     .asciz "/bin/"
    usr_bin_prefix: .asciz "/usr/bin/"
    unknown_text:   .asciz "Comando desconocido: "
    clone_err_text: .asciz "Error: clone no pudo crear el proceso hijo.\n"
    wait_err_text:  .asciz "Error: wait4 no pudo esperar al proceso hijo.\n"

    .balign 8
    empty_envp:     .quad 0         // Arreglo de variables de entorno vacío (NULL)

.bss
    .balign 4
    child_status:   .skip 4         // Entero de 4 bytes para guardar el estado de wait4
    .balign 8
    path_buffer:    .skip 256       // Buffer para construir rutas como "/bin/ls"

.text

// ==========================================
// build_path
// Construye la ruta completa del ejecutable en path_buffer.
// Si el comando ya inicia con '/' o '.', lo copia directo;
// de lo contrario, antepone el prefijo ("/bin/" o "/usr/bin/").
// Entrada:
//   x0 = dirección del buffer destino (path_buffer)
//   x1 = dirección del prefijo (.asciz)
//   x2 = dirección del comando argv[0] (.asciz)
// ==========================================
build_path:
    stp x29, x30, [sp, #-16]!       // Guardar Frame Pointer y Link Register
    mov x29, sp

    ldrb w3, [x2]                   // Leer el primer carácter de argv[0]
    cmp w3, #'/'                    // Empieza con '/' (ej. /bin/ls)?
    b.eq copy_cmd_loop
    cmp w3, #'.'                    // empieza con '.' (ej. ./programa)?
    b.eq copy_cmd_loop

copy_prefix_loop:
    ldrb w3, [x1]                   // Leer byte del prefijo ("/bin/")
    cbz w3, copy_cmd_loop           // Si llegó al NUL del prefijo, pasar a copiar el comando
    strb w3, [x0]                   // Guardar byte en path_buffer
    add x0, x0, #1                  // Avanzar destino
    add x1, x1, #1                  // Avanzar prefijo
    b copy_prefix_loop

copy_cmd_loop:
    ldrb w3, [x2]                   // Leer byte del nombre del comando
    cbz w3, build_path_done         // Si llegó al NUL, terminar
    strb w3, [x0]                   // Guardar byte en path_buffer
    add x0, x0, #1                  // Avanzar destino
    add x2, x2, #1                  // Avanzar comando
    b copy_cmd_loop

build_path_done:
    strb wzr, [x0]                  // Cerrar path_buffer con terminador NUL (0)
    ldp x29, x30, [sp], #16         // Restaurar stack
    ret

// ==========================================
// execute_external
// Crea un proceso hijo con clone, ejecuta el comando con execve
// y espera su finalización en el padre con wait4.
// Entrada:
//   x0 = dirección del arreglo argv
// ==========================================
execute_external:
    stp x29, x30, [sp, #-32]!       // Reservar 32 bytes en el stack (alineado a 16 bytes)
    mov x29, sp
    stp x19, x20, [sp, #16]         // Preservar registros callee-saved x19 y x20

    mov x20, x0                     // x20 = puntero a argv

    // Crear proceso hijo: clone(SIGCHLD, 0, NULL, NULL, NULL)
    mov x0, #17                     // SIGCHLD (17) para notificar al padre al terminar
    mov x1, #0                      // 0 = usar copia del stack actual
    mov x2, #0                      // parent_tid = NULL
    mov x3, #0                      // tls = NULL
    mov x4, #0                      // child_tid = NULL
    mov x8, #220                    // Syscall clone (220 en ARM64 Linux)
    svc #0

    cmp x0, #0
    b.lt clone_failed               // Si x0 < 0, error al clonar
    cbz x0, child_process           // Si x0 == 0, estamos en el proceso hijo
    mov x19, x0                     // Si x0 > 0, estamos en el padre (x19 = PID del hijo)

wait_child:
    mov x0, x19                     // x0 = PID del hijo a esperar
    ldr x1, =child_status           // x1 = dirección donde guardar estado de salida
    mov x2, #0                      // x2 = 0 (esperar hasta que el hijo termine)
    mov x3, #0                      // x3 = NULL (sin estructura rusage)
    mov x8, #260                    // Syscall wait4 (260 en ARM64 Linux)
    svc #0

    cmp x0, #-4                     // -4 = EINTR (si fue interrumpido por señal, reintentar)
    b.eq wait_child
    cmp x0, #0
    b.lt wait_failed                // Si x0 < 0, error en wait4

    b external_done                 // El hijo terminó; regresar al ciclo del MiniShell

child_process:
    // Intento 1: probar en "/bin/<comando>" o la ruta 
    ldr x0, =path_buffer
    ldr x1, =bin_prefix
    ldr x2, [x20]                   // Cargar argv[0]
    bl build_path

    ldr x0, =path_buffer            // x0 = ruta del programa (ej. "/bin/ls")
    mov x1, x20                     // x1 = puntero a argv
    ldr x2, =empty_envp             // x2 = puntero a envp
    mov x8, #221                    // Syscall execve (221 en ARM64 Linux)
    svc #0

    // Intento 2: si execve retornó, probar en "/usr/bin/<comando>"
    ldr x0, =path_buffer
    ldr x1, =usr_bin_prefix
    ldr x2, [x20]                   // Cargar argv[0]
    bl build_path

    ldr x0, =path_buffer
    mov x1, x20
    ldr x2, =empty_envp
    mov x8, #221                    // Syscall execve (221)
    svc #0

    // Si execve vuelve a retornar, el comando no existe
    ldr x1, =unknown_text
    bl print_z
    ldr x1, [x20]                   // Mostrar nombre del comando desconocido (argv[0])
    bl print_z
    ldr x1, =newline_text
    bl print_z

    // Terminar el proceso hijo con código de error 1
    mov x0, #1
    mov x8, #93                     // Syscall exit (93)
    svc #0

clone_failed:
    ldr x1, =clone_err_text
    bl print_z
    b external_done

wait_failed:
    ldr x1, =wait_err_text
    bl print_z

external_done:
    ldp x19, x20, [sp, #16]         // Restaurar registros callee-saved x19 y x20
    ldp x29, x30, [sp], #32         // Restaurar Frame Pointer y Link Register
    ret
