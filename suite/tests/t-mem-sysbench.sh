#!/usr/bin/env bash
# DistroRL t-mem-sysbench.sh: ancho de banda de memoria con sysbench.
# Sustitucion de STREAM (no empaquetado); misma unidad (MiB/s). Ver SPEC 3.2.1.
# Imprime un fragmento JSON a stdout.
if ! command -v sysbench >/dev/null 2>&1; then
    echo '{"id": "mem-bandwidth", "unit": "MiB/s", "higher_is_better": true, "value": null, "status": "missing", "detail": {"reason": "sysbench no instalado"}}'
    exit 0
fi
OUT=$(sysbench memory --threads=1 --memory-block-size=1M --memory-total-size=10G --memory-access-mode=seq run 2>&1)
echo "$OUT" > /tmp/distrorl-sysbench.log
VAL=$(echo "$OUT" | grep -oE "MiB transferred \([0-9.]+ MiB/sec\)" | grep -oE "[0-9.]+ MiB/sec" | grep -oE "^[0-9.]+")
if [ -z "$VAL" ]; then
    echo '{"id": "mem-bandwidth", "unit": "MiB/s", "higher_is_better": true, "value": null, "status": "invalid", "detail": {"reason": "no se pudo parsear sysbench memory"}}'
    exit 0
fi
echo "{\"id\": \"mem-bandwidth\", \"unit\": \"MiB/s\", \"higher_is_better\": true, \"value\": $VAL, \"status\": \"ok\", \"detail\": {\"threads\": 1, \"block\": \"1M\", \"total\": \"10G\", \"mode\": \"seq\"}}"
