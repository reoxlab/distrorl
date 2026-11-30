#!/usr/bin/env python3
"""DistroRL assemble.py: combina fragmentos + env en el JSON de la corrida.
Uso: assemble.py --work <dir .work> --out <json> --version <v> --date <AAAAMMDD>
Reglas:
- mediana de las reps ok; si todas las reps son missing -> missing;
  si alguna es ok se usan solo las ok y se anota en notes.
- cpu-build: si los checksum de detail difieren entre reps -> invalid.
- sys-boot-*: una sola rep (una observacion por arranque)."""
import argparse, json, os, statistics, sys

ap = argparse.ArgumentParser()
ap.add_argument("--work", required=True)
ap.add_argument("--out", required=True)
ap.add_argument("--version", required=True)
ap.add_argument("--date", required=True)
a = ap.parse_args()

fragdir = os.path.join(a.work, "frag")
env = json.load(open(os.path.join(a.work, "env.json")))

# ids en orden fijo (el de run.sh)
ORDER = ["cpu-7zip-1t", "cpu-7zip-mt", "cpu-build", "cpu-openssl", "cpu-nbody",
         "mem-bandwidth", "mem-latency", "disk-seq-read", "disk-seq-write",
         "disk-rand-read-4k", "disk-rand-write-4k", "db-sqlite",
         "sys-boot-kernel", "sys-boot-userspace", "sys-boot-graphical"]

tests, notes = {}, []
for tid in ORDER:
    reps, details, unit, hib = [], [], None, None
    statuses = []
    i = 1
    while os.path.exists(os.path.join(fragdir, f"{tid}-rep{i}.json")):
        try:
            d = json.load(open(os.path.join(fragdir, f"{tid}-rep{i}.json")))
        except Exception as e:
            d = {"id": tid, "unit": "?", "higher_is_better": False,
                 "value": None, "status": "invalid",
                 "detail": {"reason": f"fragmento ilegible: {e}"}}
        statuses.append(d.get("status"))
        unit = d.get("unit", unit)
        hib = d.get("higher_is_better", hib)
        if d.get("status") == "ok" and d.get("value") is not None:
            reps.append(d["value"])
        details.append(d.get("detail", {}))
        i += 1
    if not statuses:
        tests[tid] = {"unit": unit or "?", "higher_is_better": bool(hib),
                      "reps": [], "median": None, "status": "missing",
                      "detail": {"reason": "sin fragmentos (test no ejecutado)"}}
        continue
    if tid == "cpu-build" and len({json.dumps(x.get("checksum")) for x in details}) > 1:
        tests[tid] = {"unit": unit, "higher_is_better": False, "reps": reps,
                      "median": statistics.median(reps) if reps else None,
                      "status": "invalid",
                      "detail": {"reason": "checksum del binario inestable entre reps",
                                 "checksums": [x.get("checksum") for x in details]}}
        notes.append("cpu-build: checksum inestable entre repeticiones")
        continue
    if reps:
        if len(reps) < len(statuses):
            notes.append(f"{tid}: {len(statuses) - len(reps)} de {len(statuses)} "
                         f"reps no validas; mediana de las {len(reps)} ok")
        tests[tid] = {"unit": unit, "higher_is_better": bool(hib),
                      "reps": reps, "median": statistics.median(reps),
                      "status": "ok", "detail": details[0] if details else {}}
    elif all(s == "missing" for s in statuses):
        reason = details[0].get("reason", "herramienta ausente") if details else "?"
        tests[tid] = {"unit": unit, "higher_is_better": bool(hib),
                      "reps": [], "median": None, "status": "missing",
                      "detail": {"reason": reason}}
    else:
        reason = details[0].get("reason", "fallo de ejecucion") if details else "?"
        tests[tid] = {"unit": unit, "higher_is_better": bool(hib),
                      "reps": [], "median": None, "status": "invalid",
                      "detail": {"reason": reason}}

# RAM de la VM en GiB (desde MemTotal del guest)
mem_gib = None
mt = env.get("mem_total", "")
if mt:
    try:
        mem_gib = round(int(mt.split()[0]) / 1024 / 1024, 1)
    except Exception:
        pass

result = {
    "distrorl_version": a.version,
    "distro": {"id": env.get("distro_id", ""),
               "name": env.get("distro_name", ""),
               "version": env.get("distro_version", ""),
               "pretty": env.get("distro_pretty", "")},
    "date": a.date,
    "vm": {"vcpu": env.get("cpu_count"),
           "ram_gib": mem_gib,
           "disk": "virtio qcow2 40G",
           "machine": "pc-i440fx-resolute (ver docs/metodologia-vm.md)",
           "cpu_mode": "host-passthrough"},
    # Host de medicion: HAL desde 2026-11-30 (decision de Francisco 12:31);
    # Magi quedo fuera de la serie. Sobre-escribible por entorno si alguna
    # vez se re-mide en otro host (entonces el JSON lo refleja).
    "host": {"name": os.environ.get("DISTRO_RL_HOST_NAME", "HAL"),
             "cpu": os.environ.get("DISTRO_RL_HOST_CPU",
                                   "11th Gen Intel(R) Core(TM) i5-11260H @ 2.60GHz"),
             "ram_gib": int(os.environ.get("DISTRO_RL_HOST_RAM_GIB", "18")),
             "os": "Ubuntu 26.04.1 LTS",
             "load_note": "sin datos del host (corrida manual dentro del "
                          "guest; el driver rellena este campo)"},
    "env": {k: env.get(k, "") for k in
            ("kernel", "gcc", "glibc", "python3", "openssl", "p7zip",
             "fio", "sysbench", "desktop", "cpu_model", "disk_root")},
    "tests": tests,
    "notes": notes,
}
with open(a.out, "w") as f:
    json.dump(result, f, indent=2, ensure_ascii=False)
    f.write("\n")
print(f"escrito {a.out} con {len(tests)} pruebas")
