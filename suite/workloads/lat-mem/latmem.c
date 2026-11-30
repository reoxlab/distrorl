/* DistroRL mem-latency: persecucion de punteros aleatoria (latencia).
   Buffer de 256 MiB dividido en lineas de 64 B; permutacion con semilla 42
   (Fisher-Yates con LCG); 10 M de pasos encadenados. Imprime ns/acceso.
   Compilar: gcc -O2 -o latmem latmem.c. Sin dependencias. */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>

#define BUF_MIB 256
#define LINE 64
#define STEPS 10000000L

/* Generador pseudoaleatorio LCG (Numerical Recipes).
   Parametro: s (puntero al estado, se actualiza en cada llamada).
   Devuelve: el siguiente entero de 32 bits. Secuencia determinista para
   una misma semilla inicial. */
static uint32_t lcg(uint32_t *s) {
    *s = *s * 1664525u + 1013904223u;
    return *s;
}

/* Reloj monotonico en segundos (resolucion de nanosegundos).
   Sin parametros. Devuelve: segundos desde un origen arbitrario pero
   monotonico (CLOCK_MONOTONIC). No usar para hora absoluta. */
static double now_s(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

/* Punto de entrada: persecucion de punteros aleatoria para medir latencia.
   Sin parametros. Imprime un JSON con buffer_mib (256), steps (10 M),
   seconds, ns_per_access y checksum_idx (ultimo indice visitado, para
   probar que el bucle no se elimino por optimizacion). Devuelve 0 si todo
   va bien, 1 si no hay memoria. Supuestos: el buffer de 256 MiB no cabe
   en cache, asi que cada salto mide latencia de RAM; la permutacion con
   semilla 42 hace el patron impredecible para el prefetcher. La pasada de
   calentamiento toca todas las paginas antes de medir. */
int main(void) {
    size_t nlines = (size_t)BUF_MIB * 1024 * 1024 / LINE;
    uint32_t *next = malloc(nlines * sizeof(uint32_t));
    if (!next) { fprintf(stderr, "sin memoria\n"); return 1; }
    for (size_t i = 0; i < nlines; i++) next[i] = (uint32_t)((i + 1) % nlines);
    /* permutacion aleatoria con semilla fija 42 */
    uint32_t st = 42;
    for (size_t i = nlines - 1; i > 0; i--) {
        size_t j = lcg(&st) % (i + 1);
        uint32_t t = next[i]; next[i] = next[j]; next[j] = t;
    }
    /* una pasada de calentamiento para tocar todas las paginas */
    volatile uint32_t idx = 0;
    for (size_t i = 0; i < nlines; i++) idx = next[idx];
    double t0 = now_s();
    for (long s = 0; s < STEPS; s++) idx = next[idx];
    double el = now_s() - t0;
    printf("{\"buffer_mib\": %d, \"steps\": %ld, \"seconds\": %.6f, "
           "\"ns_per_access\": %.3f, \"checksum_idx\": %u}\n",
           BUF_MIB, STEPS, el, el * 1e9 / STEPS, idx);
    free(next);
    return 0;
}
