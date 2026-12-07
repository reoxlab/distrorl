#!/usr/bin/env bash
# DistroRL t-cpu-build.sh: compila el proyecto C fijo con -O2 y make -j$(nproc).
# Sustitucion ligera de build-linux-kernel (ver SPEC.md 3.1.1).
# Imprime un fragmento JSON a stdout. El checksum del binario va en detail
# (la estabilidad entre repeticiones la comprueba run.sh).
DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$DIR/workloads/c-build"
if ! command -v gcc >/dev/null 2>&1 || ! command -v make >/dev/null 2>&1; then
    echo '{"id": "cpu-build", "unit": "s", "higher_is_better": false, "value": null, "status": "missing", "detail": {"reason": "gcc o make no instalado"}}'
    exit 0
fi
cd "$BUILD" || exit 1
make clean >/dev/null 2>&1
# Cronometro con python3, no con date +%s.%N: el date de
# BusyBox de SliTaz no admite %N (lo imprime literal) y el
# calculo moria con NameError dejando cpu-build invalid
# (1.a corrida slitaz 2026-12-07). python3 ya es dependencia
# dura de la suite, asi que vale para todas las distros.
T0=$(python3 -c 'import time; print(time.time())')
if ! make -j"$(nproc)" >/tmp/distrorl-cbuild.log 2>&1; then
    echo '{"id": "cpu-build", "unit": "s", "higher_is_better": false, "value": null, "status": "invalid", "detail": {"reason": "make fallo"}}'
    exit 0
fi
T1=$(python3 -c 'import time; print(time.time())')
EL=$(python3 -c "print(round($T1 - $T0, 3))")
SUM=$(./cbuild 2>/dev/null | sed 's/cbuild-checksum: //')
if [ -z "$SUM" ]; then
    echo "{\"id\": \"cpu-build\", \"unit\": \"s\", \"higher_is_better\": false, \"value\": null, \"status\": \"invalid\", \"detail\": {\"reason\": \"el binario no produjo checksum\"}}"
    exit 0
fi
echo "{\"id\": \"cpu-build\", \"unit\": \"s\", \"higher_is_better\": false, \"value\": $EL, \"status\": \"ok\", \"detail\": {\"checksum\": \"$SUM\", \"jobs\": $(nproc)}}"
