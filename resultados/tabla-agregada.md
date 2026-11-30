# DistroRL — Tabla agregada (mediana de 3 repeticiones)

Generada por `suite/aggregate.py` desde los JSON de `resultados/`.
No editar a mano.

«Menos es mejor» en segundos y ns; «más es mejor» en MIPS, MB/s, MiB/s e IOPS.

| Prueba | openSUSE Tumbleweed |
| --- | ---: |
| 7-zip 1 hilo | 6588.0 MIPS |
| 7-zip multi | 25814.5 MIPS |
| Compilación C | 0.115 s |
| OpenSSL AES-256-GCM | 3303.72 MB/s |
| N-cuerpos C | 4.3183 s |
| Memoria BW | 24088.54 MiB/s |
| Memoria latencia | 43.34 ns |
| Disco seq lectura | 5919.07 MiB/s |
| Disco seq escritura | 1070.01 MiB/s |
| Disco rand 4k lectura | 67302.7 IOPS |
| Disco rand 4k escritura | 22739.76 IOPS |
| SQLite | 0.131 s |
| Arranque kernel | 0.389 s |
| Arranque userspace | 4.77 s |
| Arranque gráfico | 4.77 s |

## Entorno por corrida

- **openSUSE Tumbleweed** (20261130): kernel 7.3.5-1-default, gcc 16.2.1, glibc 2.44, python 3.13.18, OpenSSL 3.5.3, DE plasmawayland. Host: carga moderada del host durante la corrida

## Notas

- opensuse-tumbleweed: cpu-7zip-1t y cpu-7zip-mt re-medidos 2026-11-30 10:26-10:30 con el parser corregido (Rating MIPS, no R/U); host en reposo relativo (load 1,8-3,0) durante la re-medicion, mas tranquilo que en la primera corrida.
- opensuse-tumbleweed: sys-boot-* corresponden al segundo arranque (10:26), no al de la primera corrida (10:19): kernel 0,389 s / userspace 4,77 s frente a 0,562 s / 7,157 s del primer arranque. El arranque varia entre boots; v1 publica una observacion por arranque.
- opensuse-tumbleweed: Disco: la primera repeticion fue mucho mas lenta en disk-seq-write (154,78 MiB/s) y disk-rand-read-4k (34182 IOPS) — primer acceso / reserva de clusters qcow2; la mediana de 3 lo absorbe.
- opensuse-tumbleweed: cpu-openssl con varianza alta entre reps (2738-4357 MB/s); el host tenia carga de neuro-engine durante la primera corrida (load 1min max 7,78).
