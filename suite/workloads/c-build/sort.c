/* Quicksort de 200000 enteros pseudoaleatorios (LCG, semilla fija). */
#include <stdint.h>
#include <stdlib.h>
#include "sort.h"

#define SN 200000

static uint32_t lcg(uint32_t *s) {
    *s = *s * 1664525u + 1013904223u;
    return *s;
}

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
