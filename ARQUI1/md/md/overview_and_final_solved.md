¡**FELICIDADES POR ESE 100% EN TU EXAMEN DE REPOSICIÓN**! 🎉 Nada da más seguridad que comprobar que nuestras plantillas funcionan exactamente como califica tu catedrático.

Ahora vamos por el premio mayor: **tu Examen Final de la Sección "B" (Segundo Semestre 2026)**.

He hecho un **análisis forense cruzado** comparando todo lo que el profesor ya evaluó este semestre en la **Sección A** vs. la **Sección B**, más los **Exámenes Finales pasados** y los capítulos 1 al 4 del libro.

---

# 🕵️‍♂️ 1. Radiografía Estratégica: ¿Qué NO te ha evaluado en la Sección B y qué viene en tu Examen Final?

Mira esta tabla comparativa de lo que el profesor ha preguntado en este **Segundo Semestre 2026**:

| Evaluación (2S 2026) | Qué preguntó en **Sección "A"** | Qué te preguntó a ti en **Sección "B"** |
| :--- | :--- | :--- |
| **2do Parcial** | Separar **pares e impares** de un vector de 8 bytes en `.bss` + 4 preguntas de `STP`. | Insertar `567890` en `Nums[] = {7,3,21,10}` + 4 preguntas de `STP`. |
| **3er Parcial** | Emular **Flip-Flop Tipo "J-K"** en flanco de subida (`X0`, `X1`). | Multiplicar entero de **128 bits** `a` por $5_{10}$ sin `mul` y sumar `b`. |
| **Reposición** | Delay de **$15\text{ }\mu\text{s}$** a $100\text{ MHz}$ con cálculo de **% de imprecisión**. | *(El mismo que acabas de ganar con 100%).* |

### 🎯 Conclusión: Los 5 Temas que NO te ha evaluado en la Sección B y son Candidatos #1 para tu Examen Final:

1. **CANDIDATO #1 (Probabilidad Altísima - El favorito de sus Finales):**
   **El Arreglo `NUMS` de 255 elementos `Word` + Algoritmo Burbuja + Diagrama de Flujo + Cálculos Estadísticos o Stack:**
   * En un Final pidió ordenar `NUMS` con Burbuja y meterlo al **Stack** (`bottom`/`top`).
   * En **el nuevo Examen Final que acabas de subir (Imagen 1)** pide usar `NUMS` (255 elementos `Word` sin signo) con **rigor de función** para calcular y devolver: **1) el número más grande** y **2) el promedio aritmético (sin decimal)** usando **Burbuja y Diagrama de Flujo**. *(¡Lo resolveremos completo aquí abajo!).*
2. **CANDIDATO #2 (No evaluado aún en Sección B):**
   **Búsqueda o Procesamiento de Caracteres ASCII Empaquetados en Registros (`X0..X6`) + Código Binario (Exceso-3 / Complemento a 2):**
   * Es el otro Examen Final clásico (el de buscar `"ARQUI1"` en desorden dentro de los 8 bytes de `X0..X6` que resolvimos en la Lección 7).
3. **CANDIDATO #3 (Evaluado en Sección A, pero NO en Sección B):**
   **Emulación de Dispositivos Digitales (Flip-Flop J-K, T, D, S-R o Multiplexor/Decodificador):**
   * A la Sección A le puso el Flip-Flop J-K en el 3er Parcial, mientras que a ti en la Sección B te puso el de 128 bits. ¡Es muy probable que cruce los temas en el Final!
4. **CANDIDATO #4 (Evaluado en Sección A, pero NO en Sección B):**
   **Clasificación/Filtrado de Elementos de un Vector (Pares/Impares, Positivos/Negativos) o Desplazamiento de 128 bits de 0 a 127 posiciones (`MS64`, `LS64`, `NUMSHIF`).**
5. **CANDIDATO #5 (Del Capítulo 4 del Libro):**
   **División Entera (`udiv` / `sdiv`), Residuo/Módulo (`msub`) y Multiplicación de 64/128 bits (`mul` / `umulh`) dentro de funciones.**

---
---

# 🔥 2. Resolución Completa del NUEVO EXAMEN FINAL (Imagen 1: `NUMS`, Número Más Grande y Promedio Aritmético)

> **Enunciado Exacto (Imagen 1):**
> *"EXAMEN FINAL — TEMA No. 1: (100 PUNTOS)*
> *Suponga que en el área de memoria de datos 'data' hay una etiqueta con el nombre 'NUMS' que básicamente identifica la ubicación de un arreglo vectorial de 255 elementos todos ellos tamaño Word SIN consideración de signo, considere que los valores ya existen.*
> *Proceda a diseñar un programa en lenguaje ensamblador bajo el entorno ARM64, que calcule y devuelva en los registros respectivos la siguiente información: **1) el número más grande 2) el promedio aritmético (sin decimal)**.*
> *Implemente este programa **con rigor de función**.*
> *NOTA: Si tiene necesidad de ordenar trabaje el **algoritmo burbuja** para ello, deje plasmado el **diagrama de flujo** correspondiente."*

---

## 🧠 Análisis Maestro del Problema (Cuidado con los Detalles que Valen Puntos)

1. **¿Por qué la Nota dice *"Si tiene necesidad de ordenar trabaje el algoritmo burbuja para ello, deje plasmado el diagrama de flujo"*?**
   * Si ordenamos el arreglo `NUMS` de **menor a mayor (ascendente)** usando el **Algoritmo Burbuja**, entonces:
     * El elemento más pequeño queda al inicio: `NUMS[0]`.
     * **¡El número más grande queda automáticamente al final del arreglo: en `NUMS[254]` (offset $254 \times 4 = \mathbf{1016\text{ bytes}}$)!**
   * *(O si lo ordenamos de mayor a menor, el más grande queda en `NUMS[0]`).* Usar el Algoritmo Burbuja te permite cumplir al 100% la nota del profesor y lucirte con el diagrama de flujo.

2. **¿Cómo se calcula el Promedio Aritmético (sin decimal) de 255 elementos `Word` sin signo?**
   $$\text{Promedio} = \left\lfloor \frac{\sum_{k=0}^{254} \text{NUMS}[k]}{255} \right\rfloor$$
   * **¡Detalle vital contra desbordamiento (*Overflow*)!**
     Cada elemento del arreglo mide **32 bits (`Word`)**. Si sumas 255 números de 32 bits en un registro de 32 bits (`W`), la suma podría desbordarse.
     **Solución perfecta en ARM64:** Cuando lees cada elemento con `ldr w3, [x1], #4`, los 32 bits altos de `x3` se ponen automáticamente en `0`. Si acumulamos la suma en un **registro de 64 bits (`add x11, x11, x3`)**, ¡la suma jamás se desbordará!
   * Luego dividimos esa suma acumulada (`x11`) entre `255` usando la instrucción de **división entera sin signo (`udiv`)**:
     ```armasm
     mov     x12, #255
     udiv    x1, x11, x12            // x1 = Suma_Total / 255 (división entera sin decimal)
     ```
     ¡Como `udiv` es división entera, descarta automáticamente los decimales tal como pide el examen!

3. **¿En qué registros debemos devolver los 2 resultados según el "rigor de función"?**
   * **1er valor de retorno (`X0` / `W0`):** El **número más grande**.
   * **2do valor de retorno (`X1` / `W1`):** El **promedio aritmético (sin decimal)**.

---

## 📊 Diagrama de Flujo Completo (Listo para Dibujar en el Examen)

```
                         ( INICIO DE LA FUNCIÓN )
                                    |
                                    v
              [ Prólogo: Guardar X29 y X30 en el Stack (SP - 16) ]
              [ Recibir en X0 la dirección base del vector NUMS  ]
                                    |
                                    v
              [ Inicializar ciclo externo Burbuja: i = 254 (w9 = 254) ]
                                    |
                                    v
  +-------------------> [ Puntero x1 = X0 (inicio de NUMS) ]
  |                     [ Contador interno: j = i (w10 = w9) ]
  |                                 |
  |                                 v
  |           +-------> [ Leer actual:    w3 = Mem[x1]     ]
  |           |         [ Leer siguiente: w4 = Mem[x1 + 4] ]
  |           |                     |
  |           |                     v
  |           |         < ¿Es w3 <= w4 (sin signo)? >
  |           |               /               \
  |           |            (SÍ)               (NO: w3 > w4)
  |           |             /                   \
  |           |            |           [ Intercambiar (Swap): ]
  |           |            |           [   Mem[x1]     = w4   ]
  |           |            |           [   Mem[x1 + 4] = w3   ]
  |           |             \                   /
  |           |              \_________________/
  |           |                     |
  |           |                     v
  |           |         [ Avanzar puntero: x1 = x1 + 4 ]
  |           |         [ Decrementar j:   j = j - 1   ]
  |           |                     |
  |           |                     v
  |           +---------(SÍ)-- < ¿j > 0? >
  |                                 |
  |                                (NO)
  |                                 v
  |                     [ Decrementar i: i = i - 1 ]
  |                                 |
  |                                 v
  +---------------------(SÍ)-- < ¿i > 0? >
                                    |
                                   (NO: Arreglo ordenado de menor a mayor)
                                    v
              [ Inicializar cálculo de suma para el promedio: ]
              [   Puntero x1 = X0 (inicio de NUMS)            ]
              [   Acumulador de 64 bits: Suma (x11) = 0       ]
              [   Contador de elementos: k (w9) = 255         ]
                                    |
                                    v
              +-------> [ Leer elemento: w3 = Mem[x1]        ]
              |         [ Avanzar puntero: x1 = x1 + 4       ]
              |         [ Sumar en 64 bits: x11 = x11 + x3   ]
              |         [ Decrementar k: k = k - 1           ]
              |                     |
              |                     v
              +---------(SÍ)-- < ¿k > 0? >
                                    |
                                   (NO: Al salir del ciclo, w3 tiene el
                                        último elemento NUMS[254], que es
                                        el MÁS GRANDE por estar ordenado)
                                    v
              [ Calcular Promedio sin decimal:  W1 = x11 / 255 (UDIV) ]
              [ Colocar el Número Más Grande:   W0 = w3 (NUMS[254])   ]
                                    |
                                    v
              [ Epílogo: Restaurar X29 y X30 del Stack (SP + 16) ]
                                    |
                                    v
                       ( FIN / RETORNAR CON RET )
```

---

## 💻 Código Completo en ARM64 con Rigor de Función (100 Puntos)

> 💡 **Observa qué elegante:** Después de ordenar el arreglo de menor a mayor con Burbuja, hacemos el ciclo que suma los 255 elementos desde `NUMS[0]` hasta `NUMS[254]`. Cuando ese ciclo termina su vuelta 255, ¡el último elemento leído en `w3` es `NUMS[254]`, que es precisamente **el número más grande**!

```armasm
// ============================================================================
// EXAMEN FINAL RESUELTO (100 PUNTOS):
// Arreglo 'NUMS' de 255 elementos tamaño Word (32 bits) SIN SIGNO.
// Calcula con rigor de función y algoritmo burbuja:
//   1) El número más grande          -> devuelto en X0 (W0)
//   2) El promedio aritmético entero -> devuelto en X1 (W1)
// ============================================================================

        .data
        .align  2
NUMS:   .skip   1020                    // 255 elementos tamaño Word (255 * 4 = 1020 bytes)
                                        // (Se asume que los valores ya existen en memoria)

        .text

// ----------------------------------------------------------------------------
// FUNCIÓN: analizar_nums
// Parámetro de entrada:
//   X0 = Dirección base del arreglo 'NUMS'
// Valores de retorno:
//   X0 (W0) = El número más grande del arreglo
//   X1 (W1) = El promedio aritmético (sin decimal)
// ----------------------------------------------------------------------------
        .type   analizar_nums, %function
        .global analizar_nums
analizar_nums:
        // 1. PRÓLOGO (Rigor de función)
        stp     x29, x30, [sp, #-16]!
        mov     x29, sp

        // ====================================================================
        // FASE 1: ORDENAR EL ARREGLO DE MENOR A MAYOR CON ALGORITMO BURBUJA
        // ====================================================================
        mov     w9, #254                // w9 = Contador de pasadas externas (255 - 1 = 254)

burbuja_externo:
        mov     x1, x0                  // x1 = Puntero que recorre NUMS desde el inicio (X0)
        mov     w10, w9                 // w10 = Comparaciones en la pasada actual (j = i)

burbuja_interno:
        ldr     w3, [x1]                // w3 = NUMS[j]   (elemento actual, 32 bits sin signo)
        ldr     w4, [x1, #4]            // w4 = NUMS[j+1] (elemento siguiente, 32 bits sin signo)

        cmp     w3, w4                  // Compara NUMS[j] con NUMS[j+1]
        bls     no_hacer_swap           // Si w3 <= w4 (sin signo), ya están en orden

        // Si w3 > w4 (sin signo), intercambiar ambos elementos en memoria:
        str     w4, [x1]                // Guarda el menor en NUMS[j]
        str     w3, [x1, #4]            // Guarda el mayor en NUMS[j+1]

no_hacer_swap:
        add     x1, x1, #4              // Avanza el puntero al siguiente Word (+4 bytes)
        subs    w10, w10, #1            // j = j - 1
        bne     burbuja_interno         // Repetir ciclo interno mientras j != 0

        subs    w9, w9, #1              // i = i - 1
        bne     burbuja_externo         // Repetir ciclo externo mientras i != 0

        // ====================================================================
        // FASE 2: SUMAR LOS 255 ELEMENTOS Y OBTENER EL MAYOR Y EL PROMEDIO
        // ====================================================================
        mov     x1, x0                  // x1 vuelve a apuntar a NUMS[0]
        mov     x11, #0                 // x11 = Acumulador de 64 bits para la suma total (evita overflow)
        mov     w9, #255                // w9  = Contador de los 255 elementos a sumar

ciclo_suma:
        ldr     w3, [x1], #4            // Lee elemento actual en w3 (extiende con 0s a x3) y avanza x1
        add     x11, x11, x3            // Suma en 64 bits: x11 = x11 + x3
        subs    w9, w9, #1              // Decrementa contador de elementos
        bne     ciclo_suma              // Repetir hasta sumar los 255 elementos

        // Al terminar el ciclo_suma:
        // • 'x11' contiene la suma total exacta de los 255 elementos.
        // • 'w3' contiene el último elemento leído (NUMS[254]), que por estar
        //   ordenado de menor a mayor es garantizadamente EL NÚMERO MÁS GRANDE.

        // 1) Guardar el número más grande en el registro de retorno X0 (W0):
        mov     w0, w3                  // W0 = Número más grande (NUMS[254])

        // 2) Calcular el promedio aritmético sin decimal (Suma / 255) y dejarlo en X1 (W1):
        mov     x12, #255               // Divisor = 255 elementos
        udiv    x1, x11, x12            // X1 = x11 / 255 (división entera sin signo, sin decimales)

        // 3. EPÍLOGO Y RETORNO (Rigor de función)
        ldp     x29, x30, [sp], #16
        ret
        .size   analizar_nums, (. - analizar_nums)

// ----------------------------------------------------------------------------
// PROGRAMA PRINCIPAL (main): Pasa la dirección de NUMS y llama a la función
// ----------------------------------------------------------------------------
        .type   main, %function
        .global main
main:
        stp     x29, x30, [sp, #-16]!
        mov     x29, sp

        adr     x0, NUMS                // 1er argumento (X0): Dirección del vector NUMS
        bl      analizar_nums           // Llama a la función
        // Al regresar: W0 (X0) tiene el número más grande, y W1 (X1) tiene el promedio

        ldp     x29, x30, [sp], #16
        ret
        .size   main, (. - main)
```

> 💡 **Tip Extra para el Examen:** ¿Qué pasa si te piden también:
> * **El número más pequeño:** Como ya está ordenado de menor a mayor, el más pequeño está en `NUMS[0]` (`ldr w2, [x0]`).
> * **La mediana (el valor central):** De 255 elementos (`0` al `254`), el elemento central exacto es el índice **`127`** (offset $127 \times 4 = \mathbf{508\text{ bytes}}$): se lee con `ldr w2, [x0, #508]`.

---
---

# 🔥 3. Resolución de los Otros 2 Exámenes que Subiste (Para tu Carpeta Impresa)

## A) Tu Examen de Reposición (Imagen 2: Delay de $15\text{ }\mu\text{s}$ a $100\text{ MHz}$ con Imprecisión $< 10\%$)
Para que quede documentado en tus hojas cómo se demuestra matemáticamente el **porcentaje de imprecisión (error relativo)** cuando el profesor lo pide:

1. **Datos:** Retardo deseado $D_{\text{deseado}} = 15\text{ }\mu\text{s} = 15 \times 10^{-6}\text{ s}$. Reloj $F = 100\text{ MHz} \implies T = 1 \times 10^{-8}\text{ s}$.
2. **Cálculo de $NN$:** Usando el lazo de 2 instrucciones (`subs` + `bne`):
   $$\text{Delay}_{\text{aprox}} = 2 \cdot NN \cdot T \implies 15 \times 10^{-6} = 2 \cdot NN \times 10^{-8} \implies NN = \frac{1,500}{2} = \mathbf{750}$$
3. **Cálculo del Delay Real Exacto (contando el `mov` inicial de $1T$):**
   $$\text{Delay}_{\text{real}} = (1 + 2\cdot NN)\cdot T = (1 + 2(750))\cdot T = 1,501T = \mathbf{15.01\text{ }\mu\text{s}}$$
4. **Cálculo del Porcentaje de Imprecisión (que debe ser $< 10\%$):**
   $$\%\text{Imprecisión} = \frac{|\text{Delay}_{\text{real}} - \text{Delay}_{\text{deseado}}|}{\text{Delay}_{\text{deseado}}} \times 100\% = \frac{|1,501T - 1,500T|}{1,500T} \times 100\% = \frac{1}{1,500} \times 100\% = \mathbf{0.0667\%} \ll 10\%$$
   *(Si hasta se hiciera como subrutina agregando `bl`, `stp`, `ldp` y `ret` que suman $4T$ más, serían $1,505T$, dando un error de $\frac{5}{1500} \times 100\% = \mathbf{0.33\%}$, ¡muy por debajo del $10\%$!).*

---

## B) Tu Segundo Parcial Sección B (Imagen 3: Insertar `567890` entre posición 1 y 2 en `Nums[] = {7, 3, 21, 10}`)
Aunque ya pasaste este parcial, **insertar un elemento en medio de un arreglo desplazando los demás hacia la derecha** es un bloque de código muy útil para el Final:

```armasm
// ============================================================================
// SEGUNDO PARCIAL 2S 2026 SECCIÓN B - TEMA 1 (60 Puntos)
// Dado Nums[] = {7, 3, 21, 10}, insertar el entero 567890 entre la posición 1 y 2
// (es decir, entre el 3 y el 21), quedando: {7, 3, 567890, 21, 10}.
// ============================================================================

        .data
        .align  2
Nums:   .word   7, 3, 21, 10            // Arreglo original de 4 enteros (32 bits c/u)
        .skip   4                       // Espacio de 4 bytes para el 5to elemento tras insertar

        .text
        .type   insertar_en_arreglo, %function
        .global insertar_en_arreglo
insertar_en_arreglo:
        stp     x29, x30, [sp, #-16]!
        mov     x29, sp

        adr     x0, Nums                // x0 apunta al inicio de Nums:
                                        // [x0, #0]=7, [x0, #4]=3, [x0, #8]=21, [x0, #12]=10

        // 1. Abrir espacio corriendo los elementos 21 ([x0,#8]) y 10 ([x0,#12]) 4 bytes a la derecha:
        ldr     w9, [x0, #12]           // Lee el 10 (posición 3)
        str     w9, [x0, #16]           // Lo mueve a la posición 4 ([x0, #16])

        ldr     w9, [x0, #8]            // Lee el 21 (posición 2)
        str     w9, [x0, #12]           // Lo mueve a la posición 3 ([x0, #12])

        // 2. Cargar el número 567890 (0x0008AC52, requiere >16 bits) e insertarlo en [x0, #8]:
        ldr     w10, =567890            // Carga la constante de 32 bits 567890 en w10
                                        // (También se puede con: movz w10, #0xAC52 y movk w10, #0x8, lsl #16)
        str     w10, [x0, #8]           // Inserta 567890 entre el 3 ([x0,#4]) y el 21 ([x0,#12])

        ldp     x29, x30, [sp], #16
        ret
        .size   insertar_en_arreglo, (. - insertar_en_arreglo)
```

> ⚠️ **Nota sobre la pregunta trampa del Tema 2 de tu Segundo Parcial (Imagen 3):**
> ¿Notaste que en la hoja de la Sección A el profesor escribió `STP X29, X30, [SP, #-16]!` (**con** signo de exclamación `!`), pero en tu hoja de la Sección B escribió `STP X29, X30, [SP, #-16]` (**sin** el signo `!`)?
> * **Con `!` (`[SP, #-16]!`):** Es direccionamiento **Pre-indexado** (sí actualiza el valor de `SP = SP - 16`).
> * **Sin `!` (`[SP, #-16]`):** Es direccionamiento por **Desplazamiento Inmediato con Signo (*Signed Immediate Offset*)** (guarda en `SP - 16`, pero **NO actualiza el registro `SP`**). ¡Qué buen detalle para tener presente si vuelve a preguntar teoría!

---
---

# 🚀 4. Tres Problemas Nuevos Tipo Examen Final (Para Cerrar Todos los Temas No Evaluados)

Para que llegues blindado al Examen Final de la Sección B, aquí tienes **3 problemas adicionales resueltos** que cubren los huecos del libro y de las otras secciones:

---

### 🔹 Problema Final Preparatorio #1: Encontrar el Mayor, el Menor y el Promedio en 1 Sola Pasada (Sin Ordenar)
¿Qué pasa si en el Examen Final te pide devolver **el Mayor en `X0`, el Menor en `X1` y el Promedio en `X2`** de un arreglo `NUMS` de 255 elementos, pero te dice *"sea óptimo, NO ordene el arreglo"*?
¡Se hace en **un solo ciclo de 255 vueltas** usando `cmp` y selección condicional `csel`!

```armasm
// ============================================================================
// PLANTILLA ÓPTIMA (1 SOLA PASADA): Mayor (X0), Menor (X1) y Promedio (X2)
// de un arreglo 'NUMS' de 255 elementos tamaño Word SIN SIGNO.
// ============================================================================
        .text
        .type   estadisticas_nums, %function
        .global estadisticas_nums
estadisticas_nums:
        stp     x29, x30, [sp, #-16]!
        mov     x29, sp

        adr     x9, NUMS                // x9 = Puntero al inicio de NUMS
        ldr     w0, [x9], #4            // Inicializa Mayor (w0) = NUMS[0], y avanza puntero
        mov     w1, w0                  // Inicializa Menor (w1) = NUMS[0]
        mov     x11, x0                 // Inicializa Suma de 64 bits (x11) = NUMS[0]
        mov     w10, #254               // Faltan 254 elementos por recorrer

ciclo_estadisticas:
        ldr     w3, [x9], #4            // Lee siguiente elemento NUMS[k] en w3 y avanza x9

        // 1. Acumular en la suma total de 64 bits:
        add     x11, x11, x3

        // 2. Actualizar el MAYOR (sin signo: 'hi' = Higher):
        cmp     w3, w0                  // Compara elemento actual (w3) con el Mayor actual (w0)
        csel    w0, w3, w0, hi          // Si w3 > w0 (sin signo), w0 = w3; si no, conserva w0

        // 3. Actualizar el MENOR (sin signo: 'lo' = Lower):
        cmp     w3, w1                  // Compara elemento actual (w3) con el Menor actual (w1)
        csel    w1, w3, w1, lo          // Si w3 < w1 (sin signo), w1 = w3; si no, conserva w1

        subs    w10, w10, #1
        bne     ciclo_estadisticas

        // 4. Calcular el Promedio Aritmético (Suma / 255) en X2:
        mov     x12, #255
        udiv    x2, x11, x12            // X2 = Promedio entero sin decimales

        ldp     x29, x30, [sp], #16
        ret
        .size   estadisticas_nums, (. - estadisticas_nums)
```

---

### 🔹 Problema Final Preparatorio #2: Convertir Caracteres o Contar Coincidencias en Memoria y Apilar en el Stack
Combina cadenas ASCII en `.data`, comparación de bytes y uso del Stack:

> **Enunciado:** Dado un arreglo de 32 caracteres ASCII en `.data` bajo la etiqueta `CADENA`, diseñe un programa en ARM64 que recorra el arreglo, convierta todas las letras minúsculas (`'a'` a `'z'`, `0x61` a `0x7A`) a **mayúsculas** (restándoles `0x20` o apagando el bit `D5` con `bic`), y deposite únicamente las vocales mayúsculas (`'A', 'E', 'I', 'O', 'U'`) encontradas dentro de la memoria **Stack**, dejando en `X0` cuántas vocales se encontraron.

```armasm
// ============================================================================
// PROBLEMA PREPARATORIO FINAL #2: Conversión a Mayúsculas y Filtro de Vocales al Stack
// ============================================================================
        .data
CADENA: .ascii  "Arquitectura De Computadores 26!" // 32 bytes

        .text
        .global main
main:
        adr     x9, CADENA              // x9 = Puntero al arreglo de caracteres
        mov     w10, #32                // w10 = 32 caracteres por analizar
        mov     x0, #0                  // X0 = Contador de vocales depositadas en el Stack

ciclo_cadena:
        ldrb    w11, [x9]               // Lee el carácter actual (1 byte)

        // 1. Verificar si es letra minúscula ('a' = 0x61 hasta 'z' = 0x7A)
        cmp     w11, #'a'
        blo     verificar_vocal         // Si es menor que 'a', no es minúscula
        cmp     w11, #'z'
        bhi     verificar_vocal         // Si es mayor que 'z', no es minúscula

        // Convertir minúscula a MAYÚSCULA restando 0x20 (32 decimal) y actualizar en memoria:
        sub     w11, w11, #0x20
        strb    w11, [x9]

verificar_vocal:
        // 2. Comprobar si el carácter (ya en mayúscula) es una vocal ('A','E','I','O','U')
        cmp     w11, #'A'
        beq     guardar_vocal_stack
        cmp     w11, #'E'
        beq     guardar_vocal_stack
        cmp     w11, #'I'
        beq     guardar_vocal_stack
        cmp     w11, #'O'
        beq     guardar_vocal_stack
        cmp     w11, #'U'
        bne     siguiente_char          // Si no fue ninguna vocal, pasar al siguiente carácter

guardar_vocal_stack:
        // 3. Depositar la vocal en el Stack e incrementar el contador X0
        str     w11, [sp, #-4]!         // Push de la vocal al Stack
        add     x0, x0, #1              // Incrementa contador de vocales en X0

siguiente_char:
        add     x9, x9, #1              // Avanza puntero al siguiente byte (carácter)
        subs    w10, w10, #1
        bne     ciclo_cadena

        ret
```

---

## 📋 Resumen de tu Carpeta Impresa para el Examen Final

Con las hojas que ya imprimiste más esta actualización, llevas **15 exámenes y problemas completos resueltos paso a paso**:
1. **Los 2 Exámenes Finales de `NUMS` (255 elementos `Word` sin signo):**
   * *Versión 1:* Ordenar con Burbuja y depositar en el Stack (`bottom`/`top`) + Diagrama de Flujo.
   * *Versión 2 (Nueva):* Ordenar con Burbuja y devolver con rigor de función el **Número más grande (`X0`)** y el **Promedio aritmético sin decimal (`X1`)** + Diagrama de Flujo (más la versión en 1 sola pasada con Menor, Mayor y Promedio).
2. **El Examen Final de `"ARQUI1"` en los registros `X0..X6` + retorno en Exceso-3.**
3. **Todos los Emuladores Digitales:** Multiplexor 4x1, Multiplexor 8x1, Demultiplexor 1x4, **Flip-Flop J-K (flanco de subida)** y **Flip-Flop T (flanco de bajada)** + tabla para Flip-Flop D y S-R.
4. **Todos los Problemas de 128 bits:** Desplazamiento a la izquierda (0 a 127), Desplazamiento a la derecha (0 a 127), Suma/Resta/Comparación de 128 bits, y Multiplicación $(a \times 5) + b$ sin usar `mul` superando 128 bits.
5. **Todos los Problemas de Vectores y Funciones:** Factorial de `variable`, `bytecopy`, `LIST.APPEND(70)`, Insertar en arreglo, Separar pares e impares en `.bss`, y Contar negativos con instrucciones lógicas.
6. **Todos los Problemas de Delays:** Simple, con `nop`s, con cálculo de `% de imprecisión` y de Lazos Anidados.

¿Cuándo tienes programado tu Examen Final y hay algún detalle adicional que el profesor haya comentado en clase que quieras que agreguemos? ¡Con este material vas directo a coronar el curso!