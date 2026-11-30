/* Quicksort de 200000 enteros pseudoaleatorios (LCG, semilla fija). */
#include <stdint.h>
#include <stdlib.h>
#include "sort.h"

#define SN 200000

/* Generador pseudoaleatorio LCG (Numerical Recipes).
   Parametro: s (puntero al estado, se actualiza en cada llamada).
   Devuelve: el siguiente entero de 32 bits. Secuencia determinista para
   una misma semilla inicial. */
static uint32_t lcg(uint32_t *s) {
    *s = *s * 1664525u + 1013904223u;
    return *s;
}

/* Quicksort iterativo con pivote central y recursion en la particion
   menor (la mayor se resuelve en bucle, para no desbordar la pila).
   Parametros: a (array), lo/hi (indices extremos, inclusivos).
   No devuelve nada; ordena el array in situ. Caso limite: array ya
   ordenado o con muchos duplicados; el pivote central lo mantiene
   en O(n log n) en la practica para estos datos. */
static void qs(int *a, int lo, int hi) {
    while (lo < hi) {
        int i = lo, j = hi, p = a[(lo + hi) / 2];
        while (i <= j) {
            while (a[i] < p) i++;
            while (a[j] > p) j--;
            if (i <= j) { int t = a[i]; a[i] = a[j]; a[j] = t; i++; j--; }
        }
        if (j - lo < hi - i) { qs(a, lo, j); lo = i; }
        else { qs(a, i, hi); hi = j; }
    }
}

/* Ordena 200000 enteros pseudoaleatorios (LCG, semilla 987654321) con
   quicksort y devuelve un checksum muestral (uno de cada 997 elementos).
   Sin parametros. Devuelve: un entero de 64 bits determinista. El
   muestreo evita que el checksum dependa de recorrer todo el array. */
uint64_t sort_checksum(void) {
    int *a = malloc(SN * sizeof(int));
    uint32_t st = 987654321u;
    for (int i = 0; i < SN; i++) a[i] = (int)(lcg(&st) % 1000000);
    qs(a, 0, SN - 1);
    uint64_t acc = 0;
    for (int i = 0; i < SN; i += 997) acc = acc * 31 + (uint64_t)(a[i] + 1);
    free(a);
    return acc;
}
