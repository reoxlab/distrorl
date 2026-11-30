#!/usr/bin/env python3
"""DistroRL merge-host.py: inyecta la carga del host (muestreada por el
driver) en el JSON de la corrida. Uso:
merge-host.py <resultado.json> <loadlog> <nombre-vm>
El loadlog tiene pares de lineas: epoch, y la linea de /proc/loadavg."""
import json, subprocess, sys

result_path, loadlog, vm = sys.argv[1], sys.argv[2], sys.argv[3]
samples = []
try:
    lines = open(loadlog).read().strip().splitlines()
    for i in range(0, len(lines) - 1, 2):
        try:
            parts = lines[i + 1].split()
            samples.append((int(lines[i]), float(parts[0]), float(parts[1]),
                            float(parts[2])))
        except Exception:
            pass
except OSError:
    pass

r = json.load(open(result_path))
host = r.get("host", {})
host["vm_name"] = vm
if samples:
    before = samples[0][1:]
    mx = [max(s[1] for s in samples), max(s[2] for s in samples),
          max(s[3] for s in samples)]
    host["loadavg_before"] = [round(x, 2) for x in before]
    host["loadavg_max_during"] = [round(x, 2) for x in mx]
    host["load_samples"] = len(samples)
    # HAL tiene 12 hilos: carga de 1 min >= 12 = host saturado.
    host["load_note"] = ("reposo" if mx[0] < 4 else
                         "carga moderada del host durante la corrida"
                         if mx[0] < 12 else
                         "HOST SATURADO durante la corrida (load 1min >= 12); "
                         "resultados con salvedad")
else:
    host["load_note"] = "sin muestras de carga del host"
# definicion real de la VM (virsh) para dejar constancia
try:
    xml = subprocess.check_output(["virsh", "dumpxml", vm], text=True)
    import re
    m = re.search(r"machine='([^']+)'", xml)
    if m:
        r["vm"]["machine"] = m.group(1)
    m = re.search(r"<cpu mode='([^']+)'", xml)
    if m:
        r["vm"]["cpu_mode"] = m.group(1)
except Exception:
    pass
r["host"] = host
json.dump(r, open(result_path, "w"), indent=2, ensure_ascii=False)
print(f"host mergeado en {result_path}: {len(samples)} muestras, "
      f"nota={host['load_note']!r}")
