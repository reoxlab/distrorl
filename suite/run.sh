#!/usr/bin/env bash
# DistroRL run.sh: corre toda la suite dentro del guest y escribe el JSON
# de la corrida. Uso: ./suite/run.sh [OUTDIR]  (por defecto ../resultados)
# Requiere: dependencias instaladas (suite/install-deps.sh).
# 3 repeticiones por prueba (salvo arranque: 1 observacion por boot), mediana.
set -u
SUITE_DIR="$(cd "$(dirname "$0")" && pwd)"
VERSION="1.0.0"
# Prefijo de dependencias sin root (Vanilla OS 3): si install-deps.sh
# dejo un archivo de entorno con PATH/LD_LIBRARY_PATH, se carga para
# que la suite encuentre gcc/fio/sysbench extraidos en el home del
# usuario (ver install_apt_vanillaos). En el resto de distros el archivo
# no existe y no se hace nada.
if [ -f "$SUITE_DIR/../deps-env.sh" ]; then
    # shellcheck disable=SC1090
    . "$SUITE_DIR/../deps-env.sh"
fi
REPS="${DISTRO_RL_REPS:-3}"
OUT="${1:-$SUITE_DIR/../resultados}"
WORK="$OUT/.work"
mkdir -p "$OUT" "$WORK/frag"
# Gentoo usa comillas simples en os-release: se quitan ambas (ver install-deps.sh).
DISTRO_ID=$(grep ^ID= /etc/os-release | cut -d= -f2 | tr -d "\"'" | head -1)
DATE=$(date +%Y%m%d)
echo "DistroRL v$VERSION — distro: $DISTRO_ID — fecha: $DATE — reps: $REPS"

# --- compilar cargas propias (no se mide el tiempo de compilacion) ---
mkdir -p "$SUITE_DIR/build"
if command -v gcc >/dev/null 2>&1; then
    gcc -O2 -o "$SUITE_DIR/build/nbody" "$SUITE_DIR/workloads/nbody/nbody.c" -lm \
        2>"$WORK/nbody-build.log" || echo "AVISO: no se pudo compilar nbody"
    gcc -O2 -o "$SUITE_DIR/build/latmem" "$SUITE_DIR/workloads/lat-mem/latmem.c" \
        2>"$WORK/latmem-build.log" || echo "AVISO: no se pudo compilar latmem"
else
    echo "AVISO: gcc ausente; cpu-nbody y mem-latency quedaran missing"
fi

# --- huella del entorno ---
python3 "$SUITE_DIR/env.py" > "$WORK/env.json" 2>"$WORK/env.err" \
    || echo '{"distro_id": "'"$DISTRO_ID"'"}' > "$WORK/env.json"

# --- arranque: 1 observacion por boot ---
echo "== sys-boot (1 observacion) =="
"$SUITE_DIR/tests/t-sys-boot.sh" > "$WORK/frag/sys-boot-all.jsonl" 2>/dev/null
python3 - "$WORK/frag/sys-boot-all.jsonl" "$WORK/frag" <<'PYEOF'
import json, sys, os
src, outdir = sys.argv[1], sys.argv[2]
for line in open(src):
    line = line.strip()
    if not line:
        continue
    d = json.loads(line)
    with open(os.path.join(outdir, d["id"] + "-rep1.json"), "w") as f:
        json.dump(d, f)
PYEOF

# Ejecuta una prueba N veces (DISTRO_RL_REPS, por defecto 3) y guarda un
# fragmento JSON por repeticion en $WORK/frag/<id>-rep<r>.json.
# Parametros: $1 = id de la prueba; resto = comando del test con sus args.
# Si el test devuelve error, se escribe un fragmento "invalid" para no
# romper el ensamblado. No devuelve nada util (el resultado esta en disco).
run_reps() {
    local id="$1"; shift
    echo "== $id (x$REPS) =="
    for r in $(seq 1 "$REPS"); do
        "$@" > "$WORK/frag/$id-rep$r.json" 2>"$WORK/frag/$id-rep$r.err" \
            || echo "{\"id\": \"$id\", \"unit\": \"?\", \"higher_is_better\": false, \"value\": null, \"status\": \"invalid\", \"detail\": {\"reason\": \"el test devolvio error\"}}" > "$WORK/frag/$id-rep$r.json"
    done
}
T="$SUITE_DIR/tests"
run_reps cpu-7zip-1t   "$T/t-cpu-7zip.sh" 1
run_reps cpu-7zip-mt   "$T/t-cpu-7zip.sh" mt
run_reps cpu-build     "$T/t-cpu-build.sh"
run_reps cpu-openssl   "$T/t-cpu-openssl.sh"
run_reps cpu-nbody     "$T/t-cpu-nbody.sh"
run_reps mem-bandwidth "$T/t-mem-sysbench.sh"
run_reps mem-latency   "$T/t-mem-latency.sh"
run_reps disk-seq-read  "$T/t-disk-fio.sh" seq-read
run_reps disk-seq-write "$T/t-disk-fio.sh" seq-write
run_reps disk-rand-read-4k  "$T/t-disk-fio.sh" rand-read
run_reps disk-rand-write-4k "$T/t-disk-fio.sh" rand-write
run_reps db-sqlite     "$T/t-db-sqlite.sh"

# --- ensamblar JSON final ---
python3 "$SUITE_DIR/assemble.py" --work "$WORK" --out "$OUT/$DISTRO_ID-$DATE.json" \
    --version "$VERSION" --date "$DATE"
echo "JSON: $OUT/$DISTRO_ID-$DATE.json"
