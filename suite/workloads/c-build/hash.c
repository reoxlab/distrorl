/* Tabla hash abierta: 10000 inserciones + 10000 busquedas. Determinista. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "hash.h"

#define HSIZE 16384
#define HN 10000

/* Generador pseudoaleatorio LCG (Numerical Recipes).
   Parametro: s (puntero al estado, se actualiza en cada llamada).
   Devuelve: el siguiente entero de 32 bits. La secuencia es determinista
   para una misma semilla inicial. */
static uint32_t lcg(uint32_t *s) {
    *s = *s * 1664525u + 1013904223u;
    return *s;
}

/* Tabla hash abierta: 10000 inserciones y 10000 busquedas de claves
   pseudoaleatorias (LCG, semilla 12345).
   Sin parametros. Devuelve: la suma de los valores encontrados (+1 por
   acierto), determinista. Caso limite: si la tabla se llenara, el sondeo
   lineal daria vueltas; con 10000 claves en 16384 huecos no ocurre. */
uint64_t hash_checksum(void) {
    static int keys[HSIZE];
    static int vals[HSIZE];
    memset(keys, 0, sizeof keys);
    memset(vals, 0, sizeof vals);
    uint32_t st = 12345;
    uint64_t acc = 0;
    for (int i = 0; i < HN; i++) {
        uint32_t k = (lcg(&st) % 100000) + 1;
        uint32_t h = (k * 2654435761u) & (HSIZE - 1);
        while (keys[h] != 0 && keys[h] != (int)k) h = (h + 1) & (HSIZE - 1);
        keys[h] = (int)k;
        vals[h] = i;
    }
    st = 12345;
    for (int i = 0; i < HN; i++) {
        uint32_t k = (lcg(&st) % 100000) + 1;
        uint32_t h = (k * 2654435761u) & (HSIZE - 1);
        while (keys[h] != 0 && keys[h] != (int)k) h = (h + 1) & (HSIZE - 1);
        if (keys[h] == (int)k) acc += (uint64_t)vals[h] + 1;
    }
    return acc;
}
