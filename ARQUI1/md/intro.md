¡Hola! Primero que nada: **respira tranquilo, estás en una excelente posición.** Tener 4 días completos, el libro oficial del curso, las capturas de clase del catedrático, **8 exámenes reales pasados** y, sobre todo, **la posibilidad de entrar con material impreso ilimitado (cheat sheets + problemas resueltos)** es una ventaja enorme. 

He analizado a fondo las 126 páginas del libro (*ARM 64-Bit Assembly Language* de Larry D. Pyeatt) y todos los exámenes y capturas que subiste. 

---

### 🔍 Radiografía del Examen (Lo que descubrí de tu catedrático)

Tu profesor no pregunta cosas al azar; **repite patrones muy específicos** basados directamente en los Capítulos 1 al 4 del libro y sus notas de clase. Todo su examen gira en torno a **6 temas clave**:

1. **"Rigor de Función" (Normas AAPCS64):** Casi todos los exámenes piden *"trabajar con rigor de función"* o *"cumplir normas de passing parameter"*. Esto significa usar directivas (`.type`, `.global`, `.size`), proteger registros en el Stack (`stp x29, x30, [sp, #-16]!`), recibir argumentos en `X0-X7`, devolver resultados en `X0` (o `X0:X1`) y cerrar con `ret`.
2. **Aritmética y Desplazamientos de 128 bits (Multi-precisión):** Es su tema favorito de parciales (aparece en 3 de tus archivos). Consiste en partir un número de 128 bits en dos registros de 64 bits (`X1` parte alta, `X0` parte baja) para desplazarlo de 0 a 127 bits, sumarlo con acarreo (`adds`/`adcs`) o multiplicarlo sin usar `mul` (usando desplazamientos `lsl` y sumas). *(Dato curioso: ¡el profesor saca estos problemas directamente de los ejercicios 4.8 y 4.9 de la página 111 del libro!).*
3. **Manipulación de Bits, Lógica Digital y ASCII:** Empaquetar/desempaquetar bytes dentro de un registro de 64 bits (como buscar la palabra `"ARQUI1"` dentro de `X0-X6`), emular circuitos digitales (Multiplexor 4x1) o contar negativos en Complemento a 2 usando solo instrucciones lógicas (`and`, `tst`, `lsr`, `ror`). Also incluye códigos binarios como **Exceso-3**.
4. **Vectores (Arreglos), Punteros y Memoria Stack:** Declarar datos en `.data` y `.bss` (`.byte`, `.word`, `.quad`, `.skip`), recorrer vectores con índices (`bytecopy`), ordenar arreglos con el **Algoritmo Burbuja** y depositar datos en el **Stack**.
5. **Cálculo de Retardos por Software (Delays):** Calcular cuánto tarda en ejecutarse un programa con ciclos simples o anidados según la frecuencia del reloj ($100\text{ MHz}$, $1\text{ GHz}$) usando **la ecuación exacta que él dio en clase** (`tej`, `bne(v)`, `bne(f)`).
6. **Ciclos Matemáticos (Factorial):** Uso de multiplicación (`mul` / `umulh`) y control de flujo (`cmp`, `b.eq`, `b.hi`, `b.ge`) junto con diagramas de flujo.

---

### 🗓️ Nuestro Plan de Ataque de 4 Días (De Cero a Experto)

Dividiremos el estudio en **8 Lecciones prácticas (2 por día)**. En cada lección veremos:
1. **Teoría desde cero** (explicada en español sencillo, sin tecnicismos confusos).
2. **Práctica guiada** resolviendo paso a paso los exámenes que compartiste.
3. **Ejercicios de entrenamiento** para que tú practiques conmigo y compruebes que entendiste.
4. **Construcción de tu "Cheat Sheet"** (al final de cada lección te daré el bloque exacto listo para copiar y pegar en tu documento de impresión).

---

#### 📅 DÍA 1 (LUNES): Las Bases de ARM64, Memoria y Primeros Programas
* **Lección 1: Arquitectura ARM64, Sistemas Numéricos y Registros (Cap. 1 y 3.1-3.2)**
  * *Teoría desde cero:* Cómo piensa el procesador. Binario, Hexadecimal, Complemento a 2, **Código Exceso-3** y tabla **ASCII**. Qué son los registros `X0-X30` (64 bits) vs `W0-W30` (32 bits), el registro cero (`XZR`/`WZR`), el puntero de pila (`SP`) y las banderas de estado `PSTATE` (`N, Z, C, V`).
  * *Práctica:* Conversiones rápidas de examen y cómo se ven 8 caracteres ASCII guardados dentro de un solo registro de 64 bits.
  * *Cheat Sheet #1:* Tabla de registros y su uso, tabla ASCII/Hex/Exceso-3 y tabla de banderas/condiciones (`eq`, `ne`, `hi`, `hs`, `lo`, `ls`, `gt`, `ge`, `lt`, `le`).
* **Lección 2: Estructura de un Programa, Directivas de Memoria y Carga/Almacenamiento (Cap. 2 y 3.3-3.4)**
  * *Teoría desde cero:* Secciones `.data`, `.bss` y `.text`. Cómo reservar memoria (`.byte`, `.hword`, `.word`, `.quad`, `.asciz`, `.skip`, `.align`). Cómo mover datos entre memoria y registros (`mov`, `adr`, `ldr`, `str`, `ldrb`/`strb`, `ldp`/`stp`) y todos los modos de direccionamiento (pre-indexado, post-indexado y por desplazamiento de registro).
  * *Práctica:* Traducción de arreglos y variables de C a ensamblador (Ejercicios 2.7, 2.9 y 3.7 del libro).
  * *Cheat Sheet #2:* Guía rápida de directivas de memoria, tamaños de datos (Byte=1B, Halfword=2B, Word=4B, Quad/Doubleword=8B) y catálogo de modos de `ldr`/`str`.

---

#### 📅 DÍA 2 (MARTES): Instrucciones Lógicas, Saltos, Ciclos y Retardos (Delays)
* **Lección 3: Operaciones Lógicas, Desplazamientos y Emulación Digital (Cap. 4.1-4.2)**
  * *Teoría desde cero:* Operaciones bit a bit (`and`, `orr`, `eor`, `bic`, `mvn`, `tst`), desplazamientos (`lsl`, `lsr`, `asr`, `ror`) y saltos condicionales (`b.<cond>`, `cbz`, `cbnz`, `tbz`, `tbnz`). Cómo usar "máscaras de bits" para aislar bits o bytes específicos.
  * *Exámenes Reales que resolveremos:*
    1. **Ejercicio de clase:** Emular un **Multiplexor 4x1** leyendo entradas y selectores desde `X0` y escribiendo la salida en `X1` en un lazo recurrente.
    2. **Ejercicio de clase:** Contar cuántos números son negativos en un vector de 6 `WORD` en `.bss` usando **solo instrucciones lógicas** y Complemento a 2.
  * *Cheat Sheet #3:* Trucos de máscaras de bits (cómo extraer un bit o un byte de cualquier posición) y soluciones comentadas de ambos problemas.
* **Lección 4: Ciclos (`for`/`while`) y Cálculo de Retardos por Software (Delays)**
  * *Teoría desde cero:* Cómo construir lazos en ensamblador. Análisis de tiempos de ejecución (`tej`), periodo de reloj ($T = 1/f$), retardos lineales (`nop`) y retardos aritméticos simples y anidados.
  * *Exámenes Reales que resolveremos:*
    3. **Ejercicio de clase:** Diseñar un delay de $20\text{ }\mu\text{s}$ con reloj de $1\text{ GHz}$.
    4. **3er Parcial (2S 2025, Tema 1 - 60 pts):** Calcular el retardo exacto en segundos del programa con `Loop3` y `Loop2` anidados a $100\text{ MHz}$, dejando constancia de la ecuación origen.
  * *Cheat Sheet #4:* Fórmulas universales de Delay (1 ciclo y 2 ciclos anidados) paso a paso para solo sustituir datos en el examen.

---

#### 📅 DÍA 3 (MIÉRCOLES): "Rigor de Función", Subrutinas y Aritmética de 128 Bits
* **Lección 5: Subrutinas con "Rigor de Función" y Paso de Parámetros (Cap. 2.3.5, 3.5, 4.2.5)**
  * *Teoría desde cero:* Qué exige exactamente tu profesor cuando pide **"rigor de función"**: prólogo y epílogo con el Stack (`sp`), registros volátiles vs no volátiles, paso de parámetros por registros, llamadas con `bl` y retorno con `ret`. Multiplicación (`mul`, `umull`, `umulh`).
  * *Exámenes Reales que resolveremos:*
    5. **Examen `bytecopy` (100 pts):** Pasar la subrutina en C `void bytecopy(char dest[], char src[], int count)` a ARM64 cumpliendo normas de paso de parámetros.
    6. **Examen Primera Retrada (1S 2026 - 100 pts):** Calcular el **Factorial** de `variable` ($\le 25$) con rigor de función (veremos la versión estándar de 64 bits y cómo manejar el desbordamiento a 128 bits por si el profesor busca ese detalle).
  * *Cheat Sheet #5:* La **"Plantilla Maestra de Función"** (esqueleto listo para copiar en cualquier problema que diga *"con rigor de función"*) + ambos exámenes resueltos.
* **Lección 6: Aritmética de 128 bits y Desplazamientos Multi-registro (Cap. 4 - Ej. 4.8 y 4.9)**
  * *Teoría desde cero:* Cómo manejar números gigantes de 128 bits usando dos registros de 64 bits (`X1:X0`). Sumas y restas con acarreo (`adds` + `adcs`, `subs` + `sbcs`). Cómo desplazar 128 bits a la izquierda sin perder los bits que "saltan" del registro bajo (`X0`) al registro alto (`X1`), tanto cuando el desplazamiento es $< 64$ como cuando es $\ge 64$.
  * *Exámenes Reales que resolveremos:*
    7. **3er Parcial (2S 2025, Tema 2) y 3er Parcial (1S 2026, Secc. A - 100 pts):** Función que desplaza un número de 128 bits entre 0 y 127 posiciones (recibiendo argumentos por registros y desde memoria `.data`: `MS64`, `LS64`, `NUMSHIF`).
    8. **3er Parcial (2S 2026, Secc. B - 100 pts):** Multiplicar un entero de 128 bits `a` por $5_{10}$ **sin usar instrucciones de multiplicación** y sumarle otro entero de 128 bits `b`, manejando el desbordamiento superior a 128 bits.
  * *Cheat Sheet #6:* Recetario de operaciones de 128 bits (suma, resta, comparación, desplazamiento de 0 a 127 bits y multiplicación por constantes con shifts) + los 3 parciales resueltos.

---

#### 📅 DÍA 4 (JUEVES): Problemas Nivel Examen Final, Stack, Ordenamiento y Cheat Sheet Definitiva
* **Lección 7: Algoritmos Avanzados: Búsqueda en Registros y Ordenamiento Burbuja con Stack**
  * *Teoría desde cero:* Cómo funcionan los ciclos anidados para ordenar arreglos (Bubble Sort), cómo empujar/apilar elementos dinámicamente en el `Stack` cuidando el `bottom` y el `top`, y cómo inspeccionar bytes desordenados dentro de registros.
  * *Exámenes Reales que resolveremos:*
    9. **Examen Final (1S 2026, Secc. A - 100 pts):** Ordenar un arreglo de 255 elementos `Word` sin signo (`NUMS`) con el **Algoritmo Burbuja** y depositarlos en el **Stack** (el más pequeño cerca del *bottom* y el más grande cerca del *top*), incluyendo su **Diagrama de Flujo**.
    10. **Examen Final (`"ARQUI1"` - 100 pts):** Función óptima que investiga de `X0` a `X6` buscando los caracteres ASCII de `"ARQUI1"` (en orden o desorden) y devuelve en `X0` el número del registro en **código binario Exceso-3**.
  * *Cheat Sheet #7:* Cómo dibujar diagramas de flujo para ensamblador + ambos exámenes finales resueltos y explicados línea por línea.
* **Lección 8: Simulacro General y Compilación del Material Imprimible Final**
  * Te pondré **2 problemas inéditos estilo examen final** (combinando lo que suele preguntar tu profesor) para que los resuelvas usando tus hojas de apoyo.
  * Te entregaré el **Documento Maestro Unificado (Cheat Sheet + Recetario de Código + Solucionario Completo)** perfectamente organizado y formateado para que solo tengas que imprimirlo el jueves por la noche.

---

### 🚀 ¿Cómo empezamos?

Si te parece bien este plan de ataque, **confirmame con un *"¡Empecemos con la Lección 1!"*** y arrancamos de inmediato explicando desde cero cómo funcionan los datos, el binario/hexadecimal, el código Exceso-3, el ASCII y los registros de ARM64, junto con tu primer bloque para imprimir.