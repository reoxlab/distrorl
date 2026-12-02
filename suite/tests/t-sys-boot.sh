#!/usr/bin/env bash
# DistroRL t-sys-boot.sh: tiempo de arranque (una observacion por boot).
# Imprime un fragmento JSON por prueba (kernel, userspace, graphical).
# Uso: t-sys-boot.sh  (imprime 3 lineas JSON, una por prueba)
# OJO (2026-12-02, almalinux): los dos bloques python3 -c "..." van entre
# comillas dobles del shell: NUNCA poner comillas dobles en sus comentarios
# (la correccion de ultramarine las puso y rompio el quoting: el primer
# bloque moria con IndentationError y el segundo dejaba "value": vacio,
# JSON invalido; las 3 pruebas de arranque quedaron missing).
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
    # Acepta 31.521s, 557ms y 6min 31.521s (systemd-analyze emite
    # minutos cuando el arranque supera 60 s; sin esto se perdian los
    # minutos y 6min 31.521s se leia como 31.521s).
    if 'min' in s:
        m, resto = s.split('min')
        return round(float(m.strip()) * 60.0 + float(resto.strip()[:-1]), 3)
    if s.endswith('ms'): return round(float(s[:-2]) / 1000.0, 3)
    if s.endswith('s'): return round(float(s[:-1]), 3)
    return None
 # Formato de systemd-analyze time: Startup finished in X (kernel) +
 # Y (initrd) + Z (userspace), pero no todas las distros emiten todos los
# segmentos (Debian 13 no emite (initrd)). Se leen los segmentos por
# etiqueta y se toman kernel y userspace, existan o no los demas.
parts = {label: value for value, label in re.findall(r'((?:[0-9.]+min )?[0-9.]+m?s) \((kernel|initrd|userspace|firmware|loader)\)', text)}
kernel = secs(parts['kernel']) if 'kernel' in parts else None
userspace = secs(parts['userspace']) if 'userspace' in parts else None
for tid, v in (('sys-boot-kernel', kernel), ('sys-boot-userspace', userspace)):
    st = 'ok' if v is not None else 'invalid'
    print(json.dumps({'id': tid, 'unit': 's', 'higher_is_better': False,
          'value': v, 'status': st,
          'detail': {'note': 'una observacion por arranque', 'raw': text.strip()[:200]}}))
"
G=$(systemd-analyze critical-chain graphical.target 2>/dev/null | grep -m1 "graphical.target @")
GV=$(echo "$G" | grep -oE "graphical.target @([0-9.]+min )?[0-9.]+m?s" | grep -oE "([0-9.]+min )?[0-9.]+m?s$")
if [ -n "$GV" ]; then
    GVS=$(python3 -c "
s = '$GV'
# Igual que secs(): acepta minutos (6min 31.521s).
if 'min' in s:
    m, r = s.split('min')
    print(round(float(m.strip()) * 60.0 + float(r.strip()[:-1]), 3))
else:
    print(round(float(s[:-2]) / 1000.0, 3) if s.endswith('ms') else round(float(s[:-1]), 3))
")
    echo "{\"id\": \"sys-boot-graphical\", \"unit\": \"s\", \"higher_is_better\": false, \"value\": $GVS, \"status\": \"ok\", \"detail\": {\"note\": \"una observacion por arranque\"}}"
else
    echo '{"id": "sys-boot-graphical", "unit": "s", "higher_is_better": false, "value": null, "status": "missing", "detail": {"reason": "graphical.target no alcanzado o sin systemd-analyze critical-chain"}}'
fi
