/* DistroRL cpu-build: proyecto C fijo (sustituto ligero de build-linux-kernel).
   5 modulos deterministas sin dependencias externas. Uso: make -j$(nproc)
   El binario imprime un checksum FNV-1a; debe coincidir con CHECKSUM_FIJO
   (ver Makefile). Compilar con: gcc -O2 */
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include "ray.h"
#include "hash.h"
#include "sort.h"
#include "matmul.h"
#include "prime.h"

/* Mezcla un valor en un hash FNV-1a de 64 bits.
   Parametros: h (hash acumulado), v (valor a mezclar).
   Devuelve: el hash actualizado. Supuesto: el orden de mezcla es fijo,
   asi que el mismo flujo de valores da siempre el mismo hash. */
static uint64_t fnv(uint64_t h, uint64_t v) {
    h ^= v;
    h *= 1099511628211ULL;
    return h;
}

/* Punto de entrada: ejecuta los 5 modulos y combina sus checksums en uno
   solo con FNV-1a. Sin parametros. Imprime "cbuild-checksum: <n>" en
   stdout y devuelve 0. El checksum es determinista: mismo codigo y mismo
   compilador dan el mismo numero; si difiere entre repeticiones, la
   compilacion o la ejecucion no es determinista y la prueba es invalida. */
int main(void) {
    uint64_t h = 1469598103934665603ULL; /* FNV offset basis */
    h = fnv(h, ray_checksum());
    h = fnv(h, hash_checksum());
    h = fnv(h, sort_checksum());
    h = fnv(h, matmul_checksum());
    h = fnv(h, prime_checksum());
    printf("cbuild-checksum: %llu\n", (unsigned long long)h);
    return 0;
}
