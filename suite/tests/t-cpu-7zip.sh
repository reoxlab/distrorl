#!/usr/bin/env bash
# DistroRL t-cpu-7zip.sh: compresion 7-zip, modo benchmark de `7z b`.
# Uso: t-cpu-7zip.sh <1|mt>   (1 = monohilo -mmt1, mt = todos los hilos)
# Imprime un fragmento JSON a stdout. El valor es la media de los Rating
# MIPS de compresion y descompresion (linea Avr de `7z b`).
MODE="${1:-mt}"
DIR="$(cd "$(dirname "$0")/.." && pwd)"
if [ "$MODE" = "1" ]; then ID="cpu-7zip-1t"; ARGS="-mmt1"; else ID="cpu-7zip-mt"; ARGS=""; fi
if ! command -v 7z >/dev/null 2>&1; then
    echo "{\"id\": \"$ID\", \"unit\": \"MIPS\", \"higher_is_better\": true, \"value\": null, \"status\": \"missing\", \"detail\": {\"reason\": \"7z no instalado\"}}"
    exit 0
fi
OUT=$(7z b $ARGS 2>&1)
echo "$OUT" > "/tmp/distrorl-7z-$MODE.log"
PARSED=$(echo "$OUT" | python3 "$DIR/tests/parse_7z.py" 2>/tmp/distrorl-7z-$MODE.err)
if [ $? -ne 0 ]; then
    echo "{\"id\": \"$ID\", \"unit\": \"MIPS\", \"higher_is_better\": true, \"value\": null, \"status\": \"invalid\", \"detail\": {\"reason\": \"no se pudo parsear la salida de 7z b\"}}"
    exit 0
fi
MIPS=$(echo "$PARSED" | python3 -c "import json,sys; print(json.load(sys.stdin)['mips'])")
COMP=$(echo "$PARSED" | python3 -c "import json,sys; print(json.load(sys.stdin)['compress_mips'])")
DECOMP=$(echo "$PARSED" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d['decompress_mips'] if d['decompress_mips'] is not None else 'null')")
echo "{\"id\": \"$ID\", \"unit\": \"MIPS\", \"higher_is_better\": true, \"value\": $MIPS, \"status\": \"ok\", \"detail\": {\"compress_mips\": $COMP, \"decompress_mips\": $DECOMP}}"
