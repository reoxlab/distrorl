#!/usr/bin/env bash
# DistroRL t-sys-boot.sh: tiempo de arranque (una observacion por boot).
# Imprime un fragmento JSON por prueba (kernel, userspace, graphical).
# Uso: t-sys-boot.sh  (imprime 3 lineas JSON, una por prueba)
if ! command -v systemd-analyze >/dev/null 2>&1; then
    for id in sys-boot-kernel sys-boot-userspace sys-boot-graphical; do
        echo "{\"id\": \"$id\", \"unit\": \"s\", \"higher_is_better\": false, \"value\": null, \"status\": \"missing\", \"detail\": {\"reason\": \"systemd-analyze no disponible\"}}"
    done
    exit 0
fi
OUT=$(systemd-analyze time 2>&1)
echo "$OUT" > /tmp/distrorl-boot.log
python3 -c "
import json, re, sys
text = open('/tmp/distrorl-boot.log').read()
def secs(s):
    if s.endswith('ms'): return round(float(s[:-2]) / 1000.0, 3)
    if s.endswith('s'): return round(float(s[:-1]), 3)
    return None
m = re.search(r'Startup finished in ([0-9.]+m?s) \(kernel\) \+ ([0-9.]+m?s) \(initrd\) \+ ([0-9.]+m?s) \(userspace\)', text)
kernel = secs(m.group(1)) if m else None
userspace = secs(m.group(3)) if m else None
for tid, v in (('sys-boot-kernel', kernel), ('sys-boot-userspace', userspace)):
    st = 'ok' if v is not None else 'invalid'
    print(json.dumps({'id': tid, 'unit': 's', 'higher_is_better': False,
          'value': v, 'status': st,
          'detail': {'note': 'una observacion por arranque', 'raw': text.strip()[:200]}}))
"
G=$(systemd-analyze critical-chain graphical.target 2>/dev/null | grep -m1 "graphical.target @")
GV=$(echo "$G" | grep -oE "graphical.target @[0-9.]+m?s" | grep -oE "[0-9.]+m?s$")
if [ -n "$GV" ]; then
    GVS=$(python3 -c "
s = '$GV'
print(round(float(s[:-2]) / 1000.0, 3) if s.endswith('ms') else round(float(s[:-1]), 3))
")
    echo "{\"id\": \"sys-boot-graphical\", \"unit\": \"s\", \"higher_is_better\": false, \"value\": $GVS, \"status\": \"ok\", \"detail\": {\"note\": \"una observacion por arranque\"}}"
else
    echo '{"id": "sys-boot-graphical", "unit": "s", "higher_is_better": false, "value": null, "status": "missing", "detail": {"reason": "graphical.target no alcanzado o sin systemd-analyze critical-chain"}}'
fi
