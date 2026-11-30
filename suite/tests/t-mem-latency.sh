#!/usr/bin/env bash
# DistroRL t-mem-latency.sh: latencia de acceso aleatorio (pointer chase).
# Programa propio latmem.c (256 MiB, semilla 42). Imprime fragmento JSON.
DIR="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$DIR/build/latmem"
if [ ! -x "$BIN" ]; then
    echo '{"id": "mem-latency", "unit": "ns", "higher_is_better": false, "value": null, "status": "missing", "detail": {"reason": "binario latmem no compilado (run.sh lo compila)"}}'
    exit 0
fi
OUT=$("$BIN" 2>/tmp/distrorl-latmem.err)
if [ $? -ne 0 ]; then
    echo '{"id": "mem-latency", "unit": "ns", "higher_is_better": false, "value": null, "status": "invalid", "detail": {"reason": "latmem fallo"}}'
    exit 0
fi
echo "$OUT" | python3 -c "
import json, sys
d = json.load(sys.stdin)
print(json.dumps({'id': 'mem-latency', 'unit': 'ns', 'higher_is_better': False,
      'value': round(d['ns_per_access'], 2), 'status': 'ok',
      'detail': {'buffer_mib': d['buffer_mib'], 'steps': d['steps']}}))
"
