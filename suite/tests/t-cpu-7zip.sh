#!/usr/bin/env bash
# DistroRL t-cpu-7zip.sh: compresion 7-zip, modo benchmark de `7z b`.
# Uso: t-cpu-7zip.sh <1|mt>   (1 = monohilo -mmt1, mt = todos los hilos)
# Imprime un fragmento JSON a stdout.
MODE="${1:-mt}"
DIR="$(cd "$(dirname "$0")/.." && pwd)"
if ! command -v 7z >/dev/null 2>&1; then
    echo "{\"id\": \"cpu-7zip-$MODE\", \"unit\": \"MIPS\", \"higher_is_better\": true, \"value\": null, \"status\": \"missing\", \"detail\": {\"reason\": \"7z no instalado\"}}"
    exit 0
fi
if [ "$MODE" = "1" ]; then ARGS="-mmt1"; else ARGS=""; fi
OUT=$(7z b $ARGS 2>&1)
echo "$OUT" > "/tmp/distrorl-7z-$MODE.log"
PARSED=$(echo "$OUT" | python3 "$DIR/tests/parse_7z.py" 2>/tmp/distrorl-7z-$MODE.err)
if [ $? -ne 0 ]; then
    echo "{\"id\": \"cpu-7zip-$MODE\", \"unit\": \"MIPS\", \"higher_is_better\": true, \"value\": null, \"status\": \"invalid\", \"detail\": {\"reason\": \"no se pudo parsear la salida de 7z b\"}}"
    exit 0
fi
MIPS=$(echo "$PARSED" | python3 -c "import json,sys; print(json.load(sys.stdin)['mips'])")
COMP=$(echo "$PARSED" | python3 -c "import json,sys; print(json.load(sys.stdin)['compress_mips'])")
DECOMP=$(echo "$PARSED" | python3 -c "import json,sys; print(json.load(sys.stdin)['decompress_mips'])")
echo "{\"id\": \"cpu-7zip-$MODE\", \"unit\": \"MIPS\", \"higher_is_better\": true, \"value\": $MIPS, \"status\": \"ok\", \"detail\": {\"compress_mips\": $COMP, \"decompress_mips\": $DECOMP}}"
