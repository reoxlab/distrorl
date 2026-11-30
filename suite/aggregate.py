#!/usr/bin/env python3
"""DistroRL aggregate.py: genera resultados/tabla-agregada.md desde los
JSON de corridas. Uso: python3 aggregate.py [DIR]  (por defecto, el dir
resultados/ junto a este script). Nunca editar la tabla a mano."""
import glob, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SDIR = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "resultados")
SDIR = os.path.normpath(SDIR)

ORDER = [
    ("cpu-7zip-1t", "7-zip 1 hilo"),
    ("cpu-7zip-mt", "7-zip multi"),
    ("cpu-build", "Compilación C"),
    ("cpu-openssl", "OpenSSL AES-256-GCM"),
    ("cpu-nbody", "N-cuerpos C"),
    ("mem-bandwidth", "Memoria BW"),
    ("mem-latency", "Memoria latencia"),
    ("disk-seq-read", "Disco seq lectura"),
    ("disk-seq-write", "Disco seq escritura"),
    ("disk-rand-read-4k", "Disco rand 4k lectura"),
    ("disk-rand-write-4k", "Disco rand 4k escritura"),
    ("db-sqlite", "SQLite"),
    ("sys-boot-kernel", "Arranque kernel"),
    ("sys-boot-userspace", "Arranque userspace"),
    ("sys-boot-graphical", "Arranque gráfico"),
]

files = sorted(glob.glob(os.path.join(SDIR, "*.json")))
runs = []
for f in files:
    try:
        runs.append(json.load(open(f)))
    except Exception as e:
        print(f"aviso: {f} ilegible ({e})", file=sys.stderr)
runs.sort(key=lambda r: (r.get("distro", {}).get("id", ""), r.get("date", "")))
if not runs:
    print("sin JSON de corridas en", SDIR)
    sys.exit(1)


def cell(t):
    """Formatea una celda de la tabla agregada para una prueba.
    Parametros: t (dict de la prueba en el JSON, o None si la prueba no
    existe en esa corrida).
    Devuelve: cadena con "mediana unidad" (p. ej. "6588.0 MIPS"), "ausente"
    si status es missing, "inválida" si es invalid, o "—" si no hay dato.
    Sin excepciones: un JSON incompleto no rompe la tabla."""
    if t is None:
        return "—"
    if t.get("status") == "missing":
        return "ausente"
    if t.get("status") == "invalid":
        return "inválida"
    v = t.get("median")
    if v is None:
        return "—"
    return f"{v} {t.get('unit', '')}".strip()


lines = ["# DistroRL — Tabla agregada (mediana de 3 repeticiones)",
         "",
         "Generada por `suite/aggregate.py` desde los JSON de `resultados/`.",
         "No editar a mano.",
         "",
         "«Menos es mejor» en segundos y ns; «más es mejor» en MIPS, MB/s, MiB/s e IOPS.",
         ""]
header = "| Prueba | " + " | ".join(
    r.get("distro", {}).get("pretty") or r.get("distro", {}).get("id", "?")
    for r in runs) + " |"
sep = "| --- | " + " | ".join("---:" for _ in runs) + " |"
lines += [header, sep]
for tid, label in ORDER:
    row = f"| {label} | " + " | ".join(
        cell(r.get("tests", {}).get(tid)) for r in runs) + " |"
    lines.append(row)
lines += ["", "## Entorno por corrida", ""]
for r in runs:
    d, e = r.get("distro", {}), r.get("env", {})
    lines.append(f"- **{d.get('pretty') or d.get('id')}** ({r.get('date')}): "
                 f"kernel {e.get('kernel')}, gcc {e.get('gcc')}, "
                 f"glibc {e.get('glibc')}, python {e.get('python3')}, "
                 f"OpenSSL {e.get('openssl')}, DE {e.get('desktop')}. "
                 f"Host: {r.get('host', {}).get('load_note', '')}")
lines += ["", "## Notas", ""]
for r in runs:
    for n in r.get("notes", []):
        lines.append(f"- {r.get('distro', {}).get('id')}: {n}")
if not any(r.get("notes") for r in runs):
    lines.append("- (sin notas)")
lines.append("")
out = os.path.join(SDIR, "tabla-agregada.md")
open(out, "w").write("\n".join(lines))
print(f"escrito {out} ({len(runs)} corridas)")
