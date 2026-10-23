# REPORTE TÉCNICO: MINISHELL EN ARM-64 PURO

**Universidad de San Carlos de Guatemala (USAC)**

**Facultad de Ingeniería - Escuela de Ciencias y Sistemas**

**Curso:** Arquitectura de Computadores y Ensambladores 1 (Segundo Semestre 2026)

**Estudiante:** Carlos Alfonzo Jared González Sagastume

**Carné:** 202500177

## 1. Decisiones de Diseño y Explicación del Código Fuente

El intérprete de comandos MiniShell se diseñó en ensamblador ARM-64 puro (GAS) sin uso de bibliotecas de C, dividiendo el sistema en 5 módulos dentro de la carpeta `src/` integrados mediante la directiva `.include`. 

1. **`src/main.s` (`_start` y `shell_loop`):** Reserva en la sección `.bss` el buffer de lectura `input_buffer` (256 bytes) y el arreglo de punteros `argv` (136 bytes: espacio para 16 punteros de 8 bytes más un `NULL` final). Ejecuta el ciclo principal: muestra el prompt `MiniShell>`, lee el comando del usuario, coloca el terminador nulo (`strb wzr, [x1, x0]`), invoca a `parse_line`, evalúa si es un comando interno con `dispatch_builtin` y, si retorna 0, delega la ejecución a `execute_external`.

2. **`src/io.s` (`print_z` y `read_line`):** `print_z` recibe en `x1` la dirección de una cadena `.asciz`, recorre byte por byte con `ldrb w4, [x3]` incrementando la longitud en `x2` hasta detectar el carácter nulo con `cbz w4, write_text`, e invoca la syscall `write` (`x8 = 64`). `read_line` captura la entrada del teclado desde stdin (`x0 = 0`) con la syscall `read` (`x8 = 63`).

3. **`src/parser.s` (`parse_line` y `string_equal`):** `parse_line` tokeniza la cadena directamente sobre `input_buffer` (in-situ) sin desperdiciar memoria adicional. Salta espacios (`' '`), tabulaciones (`#9`), saltos de línea (`#10`) y retornos de carro (`#13`). Al hallar el inicio de una palabra, almacena su dirección de memoria en `argv` (`str x3, [x5]`) e incrementa `argc` (`x4`). Cuando termina la palabra, sobrescribe el separador con un byte cero (`strb wzr, [x3]`) y al finalizar cierra el arreglo con `NULL` (`str xzr, [x5]`):

   **Fragmento real de `parse_line` (`src/parser.s`):**

   ```asm
   erase_separator:
       strb wzr, [x3]       // Reemplazar separador con NUL (0)
       add x3, x3, #1       // Avanzar al siguiente carácter
       b skip_separators

   parse_done:
       str xzr, [x5]        // argv[argc] = NULL
       mov x0, x4           // Retornar argc en x0
       ldp x29, x30, [sp], #16
       ret
   ```

   Por su parte, `string_equal` compara dos cadenas byte a byte (`ldrb w2, [x0]` y `ldrb w3, [x1]`) usando `cmp w2, w3` y `b.ne`, retornando 1 en `x0` si ambas llegan juntas al terminador nulo (`cbz w2, equal`) o 0 si difieren.

4. **`src/builtins.s` (`dispatch_builtin`, `builtin_help`, `builtin_clear`, `builtin_echo`, `builtin_exit`):** `dispatch_builtin` recibe `argv` en `x0`, lo respalda en el registro preservado `x19` y compara `argv[0]` contra `"help"`, `"echo"`, `"clear"` y `"exit"`. `builtin_echo` recorre `argv` a partir de `argv[1]` (`add x19, x0, #8`) imprimiendo cada argumento separado por un espacio hasta encontrar el puntero `NULL`. `builtin_clear` envía la secuencia ANSI `\033[2J\033[H` y `builtin_exit` finaliza el programa con la syscall `exit` (`x8 = 93`).

5. **`src/external.s` (`build_path` y `execute_external`):** Debido a que la syscall `execve` exige la ruta completa del binario, se diseñó la función generalizada `build_path`. Si `argv[0]` no empieza con `/` ni `.`, concatena automáticamente el prefijo `/bin/` (y como segundo intento `/usr/bin/`) con el nombre del comando en `path_buffer`. `execute_external` crea un proceso hijo con `clone` (`x8 = 220`), ejecuta el binario en el hijo con `execve` (`x8 = 221`) y sincroniza al padre con `wait4` (`x8 = 260`):

   **Fragmento real de `execute_external` (`src/external.s`):**

   ```asm
   mov x0, #17          // SIGCHLD (17) para notificar al padre
   mov x1, #0           // 0 = usar copia del stack actual
   mov x2, #0
   mov x3, #0
   mov x4, #0
   mov x8, #220         // Syscall clone (220 en ARM64 Linux)
   svc #0
   cmp x0, #0
   b.lt clone_failed    // Si x0 < 0, error
   cbz x0, child_process // Si x0 == 0, estamos en el proceso hijo
   mov x19, x0          // Si x0 > 0, padre guarda PID del hijo en x19
   ```

## 2. Manejo del Stack y Convenciones de Llamada ARM-64

Todas las subrutinas del proyecto respetan el estándar AAPCS64, manteniendo el Stack Pointer (`sp`) alineado a múltiplos de 16 bytes y preservando los registros con `stp` (Store Pair) al entrar y `ldp` (Load Pair) antes de `ret`:

- **Funciones con marco de 16 bytes (`print_z`, `read_line`, `parse_line`, `string_equal`, `builtin_*`):** Reservan 16 bytes en la pila para resguardar el Frame Pointer (`x29`) y el Link Register (`x30`):

  - **Prólogo:** `stp x29, x30, [sp, #-16]!` seguido de `mov x29, sp`.
  - **Epílogo:** `ldp x29, x30, [sp], #16` seguido de `ret`.

- **Preservación de registro callee-saved `x19` (`dispatch_builtin` y `builtin_echo`):** Como estas funciones realizan llamadas internas con `bl string_equal` y `bl print_z` que modifican los registros `x0-x4`, almacenan `x19` y `x30` en el stack mediante `stp x19, x30, [sp, #-16]!`, guardando en `x19` la dirección de `argv` durante toda la función y restaurándola con `ldp x19, x30, [sp], #16`.

- **Marco extendido de 32 bytes (`execute_external`):** Reserva 32 bytes para preservar simultáneamente `x29`, `x30` (en `[sp]`) y los registros callee-saved `x19` (PID del hijo) y `x20` (puntero a `argv`) en el desplazamiento `[sp, #16]`:

  - **Prólogo:** `stp x29, x30, [sp, #-32]!` y `stp x19, x20, [sp, #16]`.
  - **Epílogo:** `ldp x19, x20, [sp, #16]` y `ldp x29, x30, [sp], #32`.

## 3. Llamadas al Sistema (Syscalls) Empleadas

Se utilizaron 6 llamadas al sistema de Linux AArch64, colocando el número de syscall en `x8`, los argumentos en `x0-x4` e invocando al kernel con `svc #0`:

| Syscall | Registro `x8` | Parámetros de Entrada | Función donde se emplea | Descripción |
|---|---:|---|---|---|
| `read` | `63 (0x3f)` | `x0 = 0 (stdin), x1 = input_buffer, x2 = 255` | `read_line (src/io.s)` | Lee los caracteres ingresados por el usuario en consola. |
| `write` | `64 (0x40)` | `x0 = 1 (stdout), x1 = cadena, x2 = longitud` | `print_z (src/io.s)` | Imprime el prompt, mensajes de ayuda, `echo` y errores. |
| `exit` | `93 (0x5d)` | `x0 = código de salida (0 o 1)` | `builtin_exit` y `child_process` | Cierra el MiniShell o termina el proceso hijo si `execve` falla. |
| `clone` | `220 (0xdc)` | `x0 = 17 (SIGCHLD), x1..x4 = 0` | `execute_external (src/external.s)` | Crea un proceso hijo duplicando el proceso actual (fork en ARM64). |
| `execve` | `221 (0xdd)` | `x0 = path_buffer, x1 = argv, x2 = empty_envp` | `execute_external (src/external.s)` | Reemplaza el proceso hijo por el binario externo (`/bin/ls`, `/bin/pwd`, etc.). |
| `wait4` | `260 (0x104)` | `x0 = PID, x1 = &child_status, x2 = 0, x3 = 0` | `execute_external (src/external.s)` | Hace que el proceso padre espere hasta que el hijo termine. |

## 4. Evidencia de Depuración con GDB y StackScope

La depuración se realizó en Visual Studio Code conectando `gdb-multiarch` al servidor de `qemu-aarch64` en el puerto 1234 y utilizando la herramienta StackScope para inspeccionar la memoria del stack y los registros en tiempo real. Se colocaron 4 breakpoints en `io.s` (línea 14), `parser.s` (línea 18), `builtins.s` (línea 27) y `external.s` (línea 72).

### Captura 1: Inspección del Stack (`$sp`) y Registros en `print_z` (`src/io.s`)

![Captura 1: Inspección del Stack ($sp) y Registros en print_z](images/1.png)

**Análisis de la captura:** La ejecución se detuvo en `print_z` (línea 15: `mov x29, sp`) justo después de ejecutar la instrucción de prólogo `stp x29, x30, [sp, #-16]!`.

En el panel izquierdo de Registers se observa que el Stack Pointer descendió 16 bytes hasta `sp = 0x70b00597c490` y el Link Register contiene `x30 = 0x400448` (la dirección de retorno hacia `_start` en `main.s`).

En el panel StackScope consultando `$sp` en la dirección `0x000070B00597C490`, se visualizan los 16 bytes recién apilados en formato Little Endian: los primeros 8 bytes son `00 00 00 00 00 00 00 00` (valor de `x29`) y los siguientes 8 bytes son `48 04 40 00 00 00 00 00`, que corresponden exactamente a la dirección de retorno `0x0000000000400448` (`x30`).

### Captura 2: Tokenización y Arreglo `argv` en `parse_line` (`src/parser.s`)

![Captura 2: Tokenización y Arreglo argv en parse_line](images/2.png)

**Análisis de la captura:** Se ingresó el comando `echo hola mundo` en la terminal del MiniShell y se avanzó hasta el final de `parse_line` (línea 66: `ldp x29, x30, [sp], #16` en `parse_done`).

En el panel Registers se comprueba el resultado del análisis léxico:

- `x0 = 0x3` y `x4 = 0x3`: Indica que `argc = 3` palabras fueron identificadas.

- `x1 = 0x4107f0`: Dirección base del arreglo `argv` en la sección `.bss`.

- `x8 = 0x3f`: Número de la syscall `read` (63 en decimal) ejecutada previamente.

Al inspeccionar la dirección de `x1` (`4107F0`) en StackScope, se observan los punteros de 64 bits construidos en `argv` apuntando a cada cadena dentro de `input_buffer`:

```text
argv[0] en 4107F0: F0 06 41 00 00 00 00 00 (0x4106f0 → "echo").
argv[1] en 4107F8: F5 06 41 00 00 00 00 00 (0x4106f5 → "hola").
argv[2] en 410800: FA 06 41 00 00 00 00 00 (0x4106fa → "mundo").
argv[3] en 410808: 00 00 00 00 00 00 00 00 (puntero NULL final requerido por execve y builtin_echo).
```

### Captura 3: Evaluación de Comandos Internos en `dispatch_builtin` (`src/builtins.s`)

![Captura 3: Evaluación de Comandos Internos en dispatch_builtin](images/3.png)

**Análisis de la captura:** Tras salir de `parse_line` (donde `ldp` restauró `sp` a `0x70b00597c4a0`), el programa entró al tercer breakpoint en `dispatch_builtin` y se detuvo en la línea 31 (`cbz x0, not_builtin`) tras ejecutar `stp x19, x30, [sp, #-16]!`, `mov x19, x0` y `ldr x0, [x19]`.

El registro `sp` volvió a bajar 16 bytes ubicándose en `sp = 0x70b00597c490` (demostrando que el stack se mantuvo balanceado entre llamadas consecutivas) y `x30` tomó el valor `0x40048c`.

En StackScope (`$sp` en `0x000070B00597C490`) se observa guardado el valor original de `x19` (`00 00 00 00 00 00 00 00`) junto con la nueva dirección de retorno `x30` en Little Endian (`8C 04 40 00 00 00 00 00 = 0x40048c`).

### Captura 4: Ejecución de Comando Externo (`ls -la`) en `execute_external` (`src/external.s`)

![Captura 4: Ejecución de Comando Externo ls -la en execute_external](images/4.png)

**Análisis de la captura:** En la terminal se observa que `echo hola mundo` imprimió correctamente `hola mundo` y luego se ingresó el comando externo `ls -la`. Como `dispatch_builtin` retornó 0, el flujo ingresó a `execute_external`, deteniéndose en la línea 76 (`mov x20, x0`) justo después de reservar el marco de pila de 32 bytes (`stp x29, x30, [sp, #-32]!` y `stp x19, x20, [sp, #16]`).

En el panel Registers, tanto `sp` como `x29` bajaron 32 bytes (`0x20`) desde `0x70b00597c4a0` hasta `0x70b00597c480`, mientras que `x30` contiene `0x400498`.

En StackScope (`$sp` en `0x000070B00597C480`) se visualiza el bloque completo de 32 bytes en la pila:

- En `0x000070B00597C480` (`[sp, #0]`): `x29` (`00 00 00 00 00 00 00 00`) y `x30` (`98 04 40 00 00 00 00 00 = 0x400498`).

- En `0x000070B00597C490` (`[sp, #16]`): los registros callee-saved `x19` y `x20` resguardados antes de ejecutar la syscall `clone` (`#220`), `build_path` y `execve` (`#221`).

## 5. Conclusiones

1. Se implementó exitosamente el intérprete MiniShell en ensamblador ARM-64 puro, cumpliendo el ciclo de lectura, tokenización in-situ, despacho de los 4 comandos internos (`help`, `clear`, `echo`, `exit`) y ejecución generalizada de comandos externos (`ls`, `pwd`, `date`, etc.).

2. La inspección de memoria mediante GDB y StackScope comprobó empíricamente que el puntero de pila (`sp`) se mantiene alineado a 16 bytes y se restaura de forma exacta al finalizar cada subrutina mediante las instrucciones `stp` y `ldp`.

## Video Demostrativo

Video de YouTube mostrando el funcionamiento del proyecto y la ejecución de sus comandos:

[Ver video demostrativo en YouTube](https://youtu.be/Vxu2-B0OMmc?si=l68mIx53Qn2bReAv)
