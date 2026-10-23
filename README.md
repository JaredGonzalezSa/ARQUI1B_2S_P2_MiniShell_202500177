# MiniShell - Intérprete de Comandos en ARM-64 Puro

Universidad de San Carlos de Guatemala (USAC)

Facultad de Ingeniería - Escuela de Ciencias y Sistemas

Curso: Arquitectura de Computadores y Ensambladores 1 (Segundo Semestre 2026)

Estudiante: Carlos Alfonzo Jared González Sagastume

Carné: 202500177

## Descripción del Proyecto

MiniShell es un intérprete de comandos interactivo (REPL) diseñado e implementado desde cero íntegramente en ensamblador ARM-64 (AArch64) puro utilizando el ensamblador GNU (GAS) para Linux. El proyecto prescinde por completo del lenguaje C y de bibliotecas estándar externas (libc), interactuando de forma directa con el kernel de Linux a través de llamadas al sistema (syscalls).

## Características Implementadas

- **Prompt personalizado y lectura de entrada:** Visualización del prompt `MiniShell>` mediante la syscall `write (64)` y captura desde entrada estándar (stdin) mediante la syscall `read (63)`.

- **Analizador léxico (Parser) propio y modular:** Tokenización in-situ del buffer de entrada ignorando espacios múltiples, tabulaciones (`\t`), saltos de línea (`\n`) y retornos de carro (`\r`), construyendo dinámicamente el arreglo de punteros `argv` terminado en `NULL` y calculando `argc` (hasta un máximo de 16 argumentos).

- **Comandos internos (Built-ins):** Implementación nativa de `help`, `clear`, `echo` y `exit`.

- **Ejecución generalizada de comandos externos:** Creación de procesos hijos mediante la syscall `clone (220)`, resolución automática de rutas en `/bin/` y `/usr/bin/` (permitiendo ejecutar comandos como `ls`, `pwd`, `date`, `uname`, `whoami`, `cat`, tanto por nombre corto como por ruta absoluta), reemplazo de imagen de proceso con `execve (221)` y sincronización en el proceso padre con `wait4 (260)`.

- **Manejo de errores:** Validación de entradas vacías (solo Enter o espacios), exceso de argumentos (`>16`), comandos inexistentes y errores de lectura o creación de procesos.

- **Gestión estricta del Stack (Convención AAPCS64):** Todas las subrutinas preservan y restauran el Frame Pointer (`x29`), el Link Register (`x30`) y los registros callee-saved (`x19-x20`) empleando instrucciones `stp` y `ldp` con alineación de 16 bytes.

## Estructura del Repositorio

- `src/main.s`: Punto de entrada (`_start`), ciclo principal REPL y coordinación de módulos.

- `src/io.s`: Subrutinas de entrada/salida (`print_z` y `read_line`).

- `src/parser.s`: Subrutinas de análisis de comandos y cadenas (`parse_line` y `string_equal`).

- `src/builtins.s`: Despachador de comandos internos (`dispatch_builtin`) e implementaciones de `builtin_help`, `builtin_clear`, `builtin_echo` y `builtin_exit`.

- `src/external.s`: Constructor generalizado de rutas (`build_path`) y gestor de procesos externos (`execute_external`).

- `Makefile`: Archivo de construcción principal para compilar con un solo comando `make`.

- `Makefile.qemu` y `Makefile.arm64`: Makefiles para entorno emulado con QEMU en Ubuntu x86_64 y ejecución nativa en ARM64 (Raspberry Pi OS 64 bits).

- `.vscode/`: Configuraciones de tareas, extensión StackScope y depuración automática con `gdb-multiarch`.

- `docs/`: Reporte técnico y bitácora de sesión de depuración (`gdb_session.log`).

## Requisitos del Sistema

Para compilar, ejecutar y depurar en Ubuntu Linux (x86_64 con QEMU):

```bash
sudo apt update
sudo apt install make binutils-aarch64-linux-gnu qemu-user gdb-multiarch
```

Para compilar y ejecutar en Linux ARM64 nativo (ej. Raspberry Pi OS de 64 bits):

```bash
sudo apt update
sudo apt install make binutils gdb
```

## Instrucciones de Compilación y Ejecución

1. **Compilar el proyecto completo con un solo comando** (genera el binario ELF en `build/src/main`):

   ```bash
   make
   ```

2. **Compilar y ejecutar interactivamente con QEMU:**

   ```bash
   make -f Makefile.qemu SRC=src/main.s run
   ```

   O ejecutando directamente el binario ya compilado:

   ```bash
   qemu-aarch64 ./build/src/main
   ```

3. **Compilar y ejecutar en entorno ARM64 nativo:**

   ```bash
   make -f Makefile.arm64 SRC=src/main.s run
   ```

4. **Limpiar archivos compilados:**

   ```bash
   make clean
   ```

## Instrucciones de Depuración (GDB y VS Code)

Desde Visual Studio Code (con StackScope): Abrir `src/main.s` y presionar F5 utilizando el perfil **Depurar ARM64 con QEMU**.

Desde terminal con `gdb-multiarch`: En la Terminal 1 iniciar el servidor GDB de QEMU en el puerto 1234:

```bash
make -f Makefile.qemu SRC=src/main.s gdb-vscode
```

En la Terminal 2 conectar `gdb-multiarch`:

```text
gdb-multiarch build/src/main
(gdb) target remote localhost:1234
```

## Video Demostrativo

Video de YouTube mostrando el funcionamiento del proyecto y la ejecución de sus comandos:

[Ver video demostrativo en YouTube](https://youtu.be/Vxu2-B0OMmc?si=l68mIx53Qn2bReAv)
