/* Multiplicacion de matrices 256x256, valores deterministas. */
#include <stdint.h>
#include <stdlib.h>
#include "matmul.h"

#define MN 256

/* Multiplica dos matrices 256x256 de valores deterministas (funcion de
   los indices, sin aleatoriedad) y devuelve un checksum muestral.
   Sin parametros. Devuelve: la suma de C[i] * 1e6 truncada a entero, para
   uno de cada 251 elementos. El orden de acumulacion es fijo (i, k, j),
   asi que el resultado no depende del compilador mientras no se active
   -ffast-math (no se usa). */
uint64_t matmul_checksum(void) {
    static double A[MN * MN], B[MN * MN], C[MN * MN];
    for (int i = 0; i < MN; i++)
        for (int j = 0; j < MN; j++) {
            A[i * MN + j] = ((i * 7 + j * 13) % 97) / 97.0;
            B[i * MN + j] = ((i * 11 + j * 5) % 89) / 89.0;
            C[i * MN + j] = 0.0;
        }
    for (int i = 0; i < MN; i++)
        for (int k = 0; k < MN; k++) {
            double aik = A[i * MN + k];
            for (int j = 0; j < MN; j++) C[i * MN + j] += aik * B[k * MN + j];
        }
    uint64_t acc = 0;
    for (int i = 0; i < MN * MN; i += 251) acc += (uint64_t)(C[i] * 1000000.0);
    return acc;
}
