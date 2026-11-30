/* Criba de Eratostenes hasta 5 000 000. Determinista. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "prime.h"

#define PN 5000000

/* Criba de Eratostenes hasta 5 000 000.
   Sin parametros. Devuelve: un hash acumulativo de los primos hallados
   (acumulador * 31 + primo) mezclado con el conteo en los 32 bits altos.
   Determinista. Memoria: ~5 MB para el array de marcas. */
uint64_t prime_checksum(void) {
    unsigned char *is = malloc(PN + 1);
    memset(is, 1, PN + 1);
    is[0] = is[1] = 0;
    for (int i = 2; (long)i * i <= PN; i++)
        if (is[i])
            for (int j = i * i; j <= PN; j += i) is[j] = 0;
    uint64_t cnt = 0, acc = 0;
    for (int i = 2; i <= PN; i++)
        if (is[i]) { cnt++; acc = acc * 31 + (uint64_t)i; }
    free(is);
    return acc ^ (cnt << 32);
}
