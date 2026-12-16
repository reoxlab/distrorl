# DistroRL v1 — Spec

**Benchmark propio y ligero para probar distros Linux en igualdad de condiciones.**
Familia RL (Reox Lab). Versión 1.0.0 — 2026-11-30.

> Decisión de Francisco (2026-11-30 10:03): benchmark **propio y ligero**,
> frente a Phoronix Test Suite. Ajuste (10:03): las métricas **mapean a las de
> Phoronix** para ser comparables con el mundo, **SIN instalar ni usar PTS**
> como harness. Ninguna prueba de DistroRL ejecuta PTS.

## 1. Objetivo

Medir distros Linux en igualdad de condiciones, con resultados publicables en
Linuxtlan (fichas de distro) y en la serie de vídeos «Elige tu distro» de
Reox Lab. No existe un benchmark de distros propio: lo que hay son benchmarks
de lenguajes; DistroRL **reutiliza sus cargas donde sirven** (N-cuerpos en C)
en vez de reescribirlas desde cero.

## 2. Alcance v1

- CPU monohilo y multihilo, memoria (ancho de banda + latencia), disco
  (secuencial y aleatorio 4k), base de datos pequeña (SQLite), tiempo de
  arranque y huella del entorno por corrida.
- Salida: **un JSON por corrida** + **tabla agregada** (mediana de 3 repeticiones; arranque: 1 observación). El JSON está diseñado para que Linuxtlan pueda consumirlo
  después (ver §7); la integración en Linuxtlan **no** es parte de v1.

### Fuera de v1

- Tests de escritorio / responsividad GUI.
- Ranking de velocidad del gestor de paquetes.
- Comparación directa contra Phoronix (correr PTS y contrastar).
- Integración en Linuxtlan (solo se diseña el JSON para ello).

## 3. Cargas v1

### 3.1 CPU

| Prueba DistroRL | Qué mide | Comando | Unidad | PTS equivalente |
|---|---|---|---|---|
| `cpu-7zip-1t` | Compresión monohilo | `7z b -mmt1` | MIPS | compress-7zip (1 hilo) |
| `cpu-7zip-mt` | Compresión multihilo | `7z b` (todos los hilos) | MIPS | compress-7zip |
| `cpu-build` | Compilación proyecto C fijo, `-O2`, `make -j$(nproc)` | ver §3.1.1 | segundos (menos = mejor) | build-linux-kernel — **sustitución ligera** (§3.1.1) |
| `cpu-openssl` | Cifrado AES-256-GCM | `openssl speed -elapsed -evp aes-256-gcm` | MB/s (bloque 16 kB) | openssl |
| `cpu-nbody` | N-cuerpos en C, N=1024, 1000 pasos (carga propia) | ver §3.1.2 | segundos (menos = mejor) | — (carga propia, sin equivalente PTS) |

**Nota 7-zip (validación 2026-11-30 en openSUSE):** el valor es la media de
los **Rating MIPS** de compresión y descompresión de la línea `Avr:` de
`7z b` (la cifra que PTS publica). La primera versión del parser tomaba por
error la columna R/U; se corrigió antes de publicar la primera tabla.

#### 3.1.1 `cpu-build` — sustitución ligera de build-linux-kernel
**Cambio respecto a la propuesta:** NO se compila el kernel entero (pesado:
varios GB de fuentes, 10+ min por repetición en 4 vCPU). Se sustituye por un
**proyecto C fijo vendorizado** en `suite/workloads/c-build/`:

- 6 ficheros C + 5 cabeceras, 302 líneas, sin dependencias externas.
- Contenido determinista: trazador de rayos mínimo (esferas), tabla hash,
  ordenación, multiplicación de matrices, criba de primos.
- Compilación: `make clean && time make -j$(nproc)` con `gcc -O2`.
- Validez: el binario resultante se ejecuta y su salida debe coincidir con un
  checksum fijo (si el checksum falla, la repetición se marca inválida).
- La sustitución es deliberada y se anota como tal en cada resultado: mide
  compilador + sistema de ficheros + CPU, igual que build-linux-kernel, a
  escala ligera (~segundos, no minutos).
- **Limitación conocida (v1.0.0):** el proyecto es pequeño (~300 líneas) y la
  compilación con `make -j4` tarda ~0,07 s; la medida es válida para comparar
  distros (mismo proyecto en todas) pero ruidosa en términos absolutos.
  Pendiente para v1.1: ampliar el proyecto (más módulos, ~3000 líneas) para
  llevar la compilación a ~0,7 s.
- Checksum de referencia del binario (v1.0.0, gcc -O2, Magi):
  `cbuild-checksum: 10513079558688531099` (estable entre repeticiones; si
  difiere entre reps de una misma corrida, la prueba es inválida).

#### 3.1.2 `cpu-nbody` — carga reutilizada de comparativa-lenguajes

**Reutilización, no reescritura.** Código: `lenguajes/nbody/nbody.c` del repo
`fpena/comparativa-lenguajes` (público), copiado a
`suite/workloads/nbody/nbody.c` con su fichero de condiciones iniciales
`ic_n1024.txt` (N=1024, semilla 12345, generado con `gen_ic.py`).

- Parámetros fijos: `eps=0.01, dt=0.001, steps=1000, reps=1` por invocación.
- **Cambio respecto a comparativa-lenguajes:** allí se compilaba con
  `gcc -O3 -march=native`; aquí con **`gcc -O2` sin `-march=native`**.
  Motivo: DistroRL compara distros, no hosts. `-march=native` hornearía las
  extensiones de la CPU del host en el binario y ocultaría diferencias entre
  los toolchains de cada distro; `-O2` es el nivel por defecto de los
  paquetes de las distros y es el que PTS usa como referencia.
- Validez: se exige `rel_drift < 1e-4` (deriva energética relativa); si se
  supera, la repetición se marca inválida.
- Tiempo esperado: ~2,2 s por repetición en 4 vCPU (piloto HAL, N=1024).

### 3.2 Memoria

| Prueba DistroRL | Qué mide | Comando | Unidad | PTS equivalente |
|---|---|---|---|---|
| `mem-bandwidth` | Ancho de banda secuencial | `sysbench memory --threads=1 --memory-block-size=1M --memory-total-size=10G --memory-access-mode=seq run` | MiB/s | stream |
| `mem-latency` | Latencia de acceso aleatorio | `latmem` (programa propio, §3.2.1) | ns/acceso (menos = mejor) | — (sysbench/stream no miden latencia) |

#### 3.2.1 Por qué sysbench y no STREAM

**Decisión:** se fija **sysbench** como herramienta de ancho de banda.

- STREAM no está empaquetado en ninguna de las 6 distros: habría que
  compilarlo desde el fuente en cada guest (o peor, descargar un binario),
  y su Makefile depende de flags OpenMP que varían por distro.
- sysbench **sí está en los 6 gestores** (`sysbench` en apt/dnf/zypper/pacman)
  y su prueba `memory` es determinista y comparable.
- La unidad es la misma que STREAM (MiB/s), así que el número sigue siendo
  comparable con el mundo, aunque la herramienta difiera. Se anota como
  sustitución en la tabla.
- **Latencia:** ni sysbench ni STREAM la miden. Se añade un programa propio
  mínimo (`suite/workloads/lat-mem/latmem.c`, ~80 líneas): persecución de
  punteros aleatoria (permutación con semilla 42) sobre un buffer de 256 MiB,
  10 M de pasos, `gcc -O2`. Mide ns por acceso. Sin dependencias.

### 3.3 Disco

| Prueba DistroRL | Qué mide | Comando | Unidad | PTS equivalente |
|---|---|---|---|---|
| `disk-seq-read` | Lectura secuencial | fio, `bs=1M, size=1G, direct=1, iodepth=8` | MiB/s | fio |
| `disk-seq-write` | Escritura secuencial | fio, `bs=1M, size=1G, direct=1, iodepth=8` | MiB/s | fio |
| `disk-rand-read-4k` | Lectura aleatoria 4k | fio, `bs=4k, size=1G, direct=1, iodepth=32` | IOPS | fio |
| `disk-rand-write-4k` | Escritura aleatoria 4k | fio, `bs=4k, size=1G, direct=1, iodepth=32` | IOPS | fio |
| `db-sqlite` | Base de datos pequeña | python3 stdlib sqlite3 (§3.3.1) | segundos (menos = mejor) | sqlite |

Notas:

- **fio** se fija como herramienta (empaquetado en las 6 distros); iozone no se
  usa: su empaquetado es irregular (ausente en Fedora/Arch) y su salida es
  más difícil de parsear. Tamaño fijo 1 GiB por prueba, `direct=1` (sin
  caché de página), fichero de prueba en el directorio de trabajo y borrado
  al terminar cada prueba.
- El disco virtual es el mismo para las 6 distros (virtio, qcow2, 40 GiB),
  así que las diferencias miden sobre todo el sistema de ficheros por
  defecto, el planificador de E/S y la versión del kernel.

#### 3.3.1 `db-sqlite` — sin dependencias pesadas

**Decisión:** Python 3 de la stdlib (`sqlite3`), sin instalar nada.

- Carga fija: crear tabla de 50 000 filas en una transacción, 5 000 consultas
  puntuales por índice, 1 000 consultas de rango; semilla 12345.
- Validez: se comprueba el número de filas y la suma de una columna contra
  valores fijos.
- El CLI `sqlite3` no se exige: solo `python3`, presente en las 6 distros.

### 3.4 Sistema

| Prueba DistroRL | Qué mide | Comando | Unidad | PTS equivalente |
|---|---|---|---|---|
| `sys-boot-kernel` | Tiempo de kernel | `systemd-analyze time` | segundos | — (sin equivalente PTS directo) |
| `sys-boot-userspace` | Tiempo de userspace | `systemd-analyze time` | segundos | — |
| `sys-boot-graphical` | Tiempo hasta `graphical.target` | `systemd-analyze time` / `critical-chain` | segundos | — |
| `sys-env` | Huella del entorno | `suite/env.sh` | (registro, no ranking) | — |

- El arranque se mide **una vez por arranque** (no tiene sentido repetirlo
  dentro de la misma sesión: es una única observación por boot). El driver
  (`driver/run-distro.sh`) arranca la VM, mide, corre el resto de pruebas y
  apaga; si se quieren 3 observaciones de arranque, se hacen 3 arranques.
- La huella del entorno se registra en **cada corrida**: distro y versión
  (`os-release`), kernel, gcc, glibc (`ldd --version`), python3, openssl,
  7z, fio, sysbench, escritorio/DE, CPU, RAM, disco. Sin huella no hay
  resultado válido: un número sin su entorno no es comparable.

## 4. Tabla de equivalencias (resumen)

| DistroRL | PTS | Unidad | Relación |
|---|---|---|---|
| cpu-7zip-1t / cpu-7zip-mt | compress-7zip | MIPS | Misma herramienta (`7z b`), misma unidad |
| cpu-build | build-linux-kernel | s | **Sustitución ligera**: proyecto C fijo en vez del kernel |
| cpu-openssl | openssl | MB/s | Misma herramienta (`openssl speed`), misma unidad |
| cpu-nbody | — | s | Carga propia (reutilizada de comparativa-lenguajes) |
| mem-bandwidth | stream | MiB/s | **Sustitución**: sysbench en vez de STREAM (no empaquetado) |
| mem-latency | — | ns | Carga propia (sysbench/STREAM no miden latencia) |
| disk-seq-read/write | fio | MiB/s | Misma herramienta, mismos parámetros |
| disk-rand-read/write-4k | fio | IOPS | Misma herramienta, mismos parámetros |
| db-sqlite | sqlite | s | Misma carga lógica, stdlib python3 en vez de binario sqlite |
| sys-boot-* | — | s | Propia (`systemd-analyze`) |
| sys-env | — | — | Registro, no ranking |

**Regla:** si una métrica PTS exige una dependencia pesada, se sustituye por
la equivalente ligera y se anota en esta tabla. Ninguna sustitución se esconde.

## 5. Metodología (obligatoria)

1. **Misma VM para todas las distros** (definición libvirt idéntica):
   4 vCPU (`host-passthrough`), 8 GiB RAM, disco virtio qcow2 de 40 GiB,
   red virtio (NAT `default`), vídeo virtio. Ver `docs/metodologia-vm.md`
   para el XML de referencia y las specs del host (Magi).
2. **Host en reposo**: Magi sin cargas de CPU durante las corridas. El driver
   registra `loadavg` del host antes y durante (cada 20 s; se guarda el máximo) de cada
   corrida en el JSON. Si no se consigue reposo, el resultado lleva la
   salvedad explícita (`host_load_note`); el dato no se esconde.
3. **3 repeticiones por prueba, mediana (salvo arranque: 1 observación por arranque).** El agregado es la mediana; se
   publican también las repeticiones crudas en el JSON.
4. **Semillas fijas**: N-cuerpos 12345, lat-mem 42, sqlite 12345. Nada de
   aleatoriedad sin semilla.
5. **Instalación solo vía gestor de paquetes del guest.** Si un guest no tiene
   red o falta una herramienta, la prueba se registra como **ausente**
   (`"status": "missing"`, con el motivo), nunca se inventa ni se instala a
   mano fuera del gestor.
6. **Nada de binarios en el repo.** Solo fuentes (bash, C, python) + datos
   (IC del N-cuerpos, JSON de resultados). Todo lo que se ejecuta se compila
   dentro del guest en cada corrida.
7. **Misma versión de la suite** en todas las distros de una misma tanda
   (se copia el mismo árbol `suite/` a cada guest).
8. **Orden fijo de pruebas** en cada corrida (CPU → memoria → disco → DB →
   sistema), para que el estado térmico/caché sea comparable.

## 6. Dependencias por guest (vía gestor, nunca a mano)

| Herramienta | Debian/Ubuntu | Fedora | openSUSE | Arch/Manjaro |
|---|---|---|---|---|
| `gcc`, `make` | `gcc make` | `gcc make` | `gcc make` | `gcc make` |
| `7z` | `p7zip-full` | `p7zip` | `p7zip` | `p7zip` |
| `fio` | `fio` | `fio` | `fio` | `fio` |
| `sysbench` | `sysbench` | `sysbench` | `sysbench` | `sysbench` |
| `openssl` | `openssl` | `openssl` | `openssl` | `openssl` |
| `python3` | preinstalado | preinstalado | preinstalado | `python` |
| `sqlite3` CLI | no exigido | no exigido | no exigido | no exigido |
| `git` | `git` | `git` | `git` | `git` |

El instalador es `suite/install-deps.sh` (detecta el gestor por `os-release`).
Si un paquete no existe en esa distro, la prueba correspondiente queda
`missing` con el motivo en el JSON.

## 7. Formato de resultados (JSON, para Linuxtlan)

Un JSON por corrida: `resultados/<distro>-<AAAAMMDD>.json`.

```json
{
  "distrorl_version": "1.0.0",
  "distro": { "id": "opensuse-tumbleweed", "name": "openSUSE Tumbleweed",
              "version": "20261124", "pretty": "openSUSE Tumbleweed" },
  "date": "2026-11-30",
  "vm": { "vcpu": 4, "ram_gib": 8, "disk": "virtio qcow2 40G",
          "machine": "pc-i440fx-resolute", "cpu_mode": "host-passthrough" },
  "host": { "name": "Magi", "cpu": "Intel(R) Core(TM) i7-7700 CPU @ 3.60GHz",
            "ram_gib": 30, "os": "Ubuntu 26.04.1 LTS", "kernel": "7.0.0-44-generic",
            "loadavg_before": [1.2, 1.1, 1.0], "loadavg_max_during": [3.9, 3.5, 2.8],
            "load_note": "host con carga de neuro-engine durante la corrida" },
  "env": { "kernel": "7.3.5-1-default", "gcc": "15.2.1", "glibc": "2.42",
           "python3": "3.13.18", "openssl": "3.5.3", "p7zip": "16.02",
           "fio": "3.40", "sysbench": "1.1.0", "desktop": "plasmawayland" },
  "tests": {
    "cpu-7zip-mt": { "unit": "MIPS", "higher_is_better": true,
                     "reps": [12345, 12400, 12380], "median": 12380,
                     "status": "ok" },
    "cpu-build":   { "unit": "s", "higher_is_better": false,
                     "reps": [4.21, 4.18, 4.25], "median": 4.21,
                     "status": "ok" }
  },
  "notes": []
}
```

Reglas del JSON:

- `tests.<id>.status`: `ok` | `missing` (herramienta ausente) | `invalid`
  (falló la validación, p. ej. checksum o deriva energética).
- `higher_is_better`: `true` para MIPS/MB/s/MiB/s/IOPS, `false` para s/ns.
- `host.load_note` es obligatorio rellenarlo (aunque sea `"reposo"`).
- La tabla agregada (`resultados/tabla-agregada.md`) se genera con
  `suite/aggregate.py` a partir de los JSON; nunca se edita a mano.

## 8. Ejecución

Dentro del guest (o vía el driver):

```bash
sudo ./suite/install-deps.sh   # una vez por guest
./suite/run.sh                 # corre todo, escribe resultados/<distro>-<fecha>.json
```

Desde Magi (una distro):

```bash
./driver/run-distro.sh opensuse-tumbleweed
# arranca la VM, espera SSH, copia suite/, instala deps, corre, trae el JSON, apaga
```

## 9. Versionado

- Repo Gitea `fpena/distrorl`, público, rama `dev` (sin `main`).
- Tags `vX.Y.Z` por versión de la suite. Un cambio en cargas, parámetros o
  semillas sube la versión MINOR; un cambio de metodología, la MAJOR.
- Los resultados de una tanda llevan siempre la versión de la suite que los
  produjo (`distrorl_version` en el JSON).

## 10. Índice relativo de la campaña en HAL (2026-12-15)

Se conservan la versión de adquisición y las mediciones originales. Se leen
los archivos directamente bajo `resultados/`, con y sin el sufijo `-hal`.
Se identifica cada variante por el nombre anterior a la fecha, dado que
varios escritorios comparten el identificador de Ubuntu o Debian. Si hay
dos corridas de la misma variante, se detiene la agregación hasta seleccionar
una por variante en el directorio de entrada.

Se exige la intersección de las 15 pruebas de §3 con estado `ok`, mediana
finita positiva, unidad y sentido definidos. Se comprueba la compatibilidad
de unidades y sentidos con la referencia. Las pruebas adicionales no suplen
las faltantes. Clear Linux y Omarchy se registran como extras. En particular,
los 12.408 s de kernel de Omarchy incluyen la espera del desbloqueo manual
del disco. Se conservan sus mediciones sin asignarles puesto.

$$
I_d=100\exp\left[\frac{1}{15}\sum_{j=1}^{15}s_j\ln\left(\frac{m_{dj}}{m_{rj}}\right)\right],
$$

donde $I_d$ es el índice de la distribución $d$, $m_{dj}$ y $m_{rj}$ son
las medianas de la prueba $j$ para la distribución y la referencia $r$,
respectivamente. Se toma $s_j=1$ para tasas y $s_j=-1$ para tiempos y
latencias. Cada prueba tiene el mismo peso. El arranque aporta tres
términos, aun cuando provienen de un mismo encendido.

Se usa `ubuntu-20261130-hal.json` por ser una corrida completa de Ubuntu
en la tanda inicial y la distribución que la audiencia reconoce de inmediato. Con `--referencia` se admite cualquier integrante de la
clasificación. Al cambiar la referencia se multiplican todos los índices
por una constante positiva. Se ordena de mayor a menor antes de redondear
y se desempata por nombre de archivo. Se muestran cuatro decimales.

En cada prueba válida se añade `stdev`, la desviación estándar de las
repeticiones válidas respecto a su media, con divisor $n-1$, donde $n$ es
el número de repeticiones. Se expresa en la unidad de la mediana. Se guarda
`null` en pruebas inválidas, ausentes o con menos de dos observaciones.
Esta dispersión describe las repeticiones y no estima la incertidumbre
del índice. La corrida aislada deja `summary.media_geometrica` en `null`
hasta agregar la campaña. Al agregar se guardan la referencia, cobertura,
pruebas faltantes y motivo de exclusión. Los casos especiales conservan
el índice nulo. Los índices históricos anteriores al cambio usan otra escala.

En HAL se espera la primera lectura de `Package id 0` de hasta 55 °C sin
máquinas virtuales activas. El controlador compara la parte entera cada
60 s y continúa con aviso si falta el sensor o al agotar 15 minutos.
La temperatura inicial no se puede certificar a partir de los archivos
históricos. Se conserva el [procedimiento térmico](docs/metodologia-vm.md).
El [piloto externo](docs/piloto-pts.md) se reserva para la siguiente campaña.
