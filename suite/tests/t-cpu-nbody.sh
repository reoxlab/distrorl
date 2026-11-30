#!/usr/bin/env bash
# DistroRL t-cpu-nbody.sh: N-cuerpos en C reutilizado de comparativa-lenguajes.
# N=1024, pasos=1000, dt=0.001, eps=0.01, semilla 12345 (ic_n1024.txt).
# Compilado con gcc -O2 (sin -march=native; ver SPEC.md 3.1.2).
# Imprime un fragmento JSON a stdout. Exige rel_drift < 1e-4.
DIR="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$DIR/build/nbody"
if [ ! -x "$BIN" ]; then
    echo '{"id": "cpu-nbody", "unit": "s", "higher_is_better": false, "value": null, "status": "missing", "detail": {"reason": "binario nbody no compilado (run.sh lo compila)"}}'
    exit 0
fi
OUT=$("$BIN" "$DIR/workloads/nbody/ic_n1024.txt" 0.01 0.001 1000 1 2>/tmp/distrorl-nbody.err)
if [ $? -ne 0 ]; then
    echo '{"id": "cpu-nbody", "unit": "s", "higher_is_better": false, "value": null, "status": "invalid", "detail": {"reason": "nbody fallo"}}'
    exit 0
fi
echo "$OUT" | python3 -c "
import json, sys
d = json.load(sys.stdin)
t = d['times_s'][0]
ok = d['rel_drift'] < 1e-4
print(json.dumps({'id': 'cpu-nbody', 'unit': 's', 'higher_is_better': False,
      'value': round(t, 4) if ok else None,
      'status': 'ok' if ok else 'invalid',
      'detail': {'N': d['N'], 'steps': d['steps'], 'rel_drift': d['rel_drift'],
                 'checksum': d['checksum']}}))
"
