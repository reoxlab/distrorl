#!/usr/bin/env python3
"""DistroRL aggregate.py: genera resultados/tabla-agregada.md desde los
JSON de corridas. Uso: python3 aggregate.py [DIR]  (por defecto, el dir
resultados/ junto a este script). Nunca editar la tabla a mano.
Ademas calcula la media geometrica de cada corrida y la guarda en
"summary" de su JSON y en una seccion de la tabla."""
import glob, json, math, os, sys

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

FORMULA_GEOMEAN = ("media geometrica de los puntajes por prueba; "
                   "menos-es-mejor invertido con (1/x)*100; "
                   "solo pruebas con status ok y mediana > 0")


def media_geometrica(run):
    """Media geometrica (resumen general estilo Phoronix) de una corrida.
    Parametros: run (dict del JSON de una corrida, con "tests").
    Devuelve: dict con "media_geometrica" (float a 2 decimales o None si
    no hay pruebas validas), "n_pruebas", "pruebas" (ids incluidos) y
    "formula".
    Formula: para cada prueba con status "ok" y mediana > 0 se toma un
    puntaje en escala "mas es mejor": la mediana tal cual si la prueba es
    higher_is_better, o (1/mediana)*100 si es "menos es mejor" (segundos,
    ns). La media geometrica es exp(media(ln(puntaje))) sobre las pruebas
    incluidas. Las pruebas invalid/missing/ausentes se excluyen y se
    anota cuantas entraron en "n_pruebas".
    OJO: las pruebas tienen escalas muy distintas (MIPS, IOPS, segundos),
    asi que el numero es un indice resumen dentro de esta misma bateria
    de pruebas, no una magnitud fisica; solo sirve para ordenar las
    distros en esta serie y no sustituye a la tabla por prueba. Misma
    formula que media_geometrica_tests() en suite/assemble.py; mantener
    ambas sincronizadas."""
    puntajes, ids = [], []
    for tid, _etiqueta in ORDER:
        t = (run.get("tests") or {}).get(tid)
        if not t or t.get("status") != "ok":
            continue
        v = t.get("median")
        if v is None or v <= 0:
            continue
        puntajes.append(v if t.get("higher_is_better") else (1.0 / v) * 100.0)
        ids.append(tid)
    if not puntajes:
        return {"media_geometrica": None, "n_pruebas": 0, "pruebas": [],
                "formula": FORMULA_GEOMEAN}
    valor = math.exp(sum(math.log(p) for p in puntajes) / len(puntajes))
    return {"media_geometrica": round(valor, 2), "n_pruebas": len(puntajes),
            "pruebas": ids, "formula": FORMULA_GEOMEAN}

files = sorted(glob.glob(os.path.join(SDIR, "*.json")))
runs = []
for f in files:
    try:
        runs.append(json.load(open(f)))
    except Exception as e:
        print(f"aviso: {f} ilegible ({e})", file=sys.stderr)
# Se ordenan pares (ruta, corrida) juntos para que el backfill de la media
# geometrica escriba cada resumen en su JSON (antes se ordenaba solo runs
# y se perdia la correspondencia con files).
pares = sorted(zip(files, runs),
               key=lambda fr: (fr[1].get("distro", {}).get("id", ""),
                               fr[1].get("date", "")))
files = [f for f, _ in pares]
runs = [r for _, r in pares]
if not runs:
    print("sin JSON de corridas en", SDIR)
    sys.exit(1)

# Backfill de la media geometrica en cada JSON: solo se anade la clave
# "summary"; ningun numero por prueba cambia.
for _f, _r in zip(files, runs):
    _r["summary"] = media_geometrica(_r)
    with open(_f, "w") as _fh:
        json.dump(_r, _fh, indent=2, ensure_ascii=False)
        _fh.write("\n")


def etiqueta_base(run):
    """Nombre base de una corrida para la tabla (pretty de os-release).

    Parametros: run (dict del JSON de una corrida).
    Devuelve: el pretty de la distro, o el id si no hay pretty.
    """
    return run.get("distro", {}).get("pretty") or run.get("distro", {}).get("id", "?")


def etiqueta_corrida(run, es_duplicada):
    """Etiqueta visible de una corrida en la tabla agregada.

    Parametros: run (dict del JSON de una corrida); es_duplicada (bool):
        True si otra corrida comparte el mismo pretty.
    Devuelve: el pretty tal cual, o "pretty (vm)" si hay colision, con
    vm = host.vm_name (lo pone merge-host.py al traer el JSON).
    Lo no obvio: los sabores de Ubuntu 26.10 comparten pretty porque su
    os-release no distingue el sabor; la VM es la identidad real.
    """
    base = etiqueta_base(run)
    if not es_duplicada:
        return base
    vm = (run.get("host", {}) or {}).get("vm_name", "")
    return f"{base} ({vm})" if vm else base


# Desambiguacion de etiquetas: solo se anade la VM cuando el pretty
# colisiona (sabores de Ubuntu); sin colision la tabla no cambia.
from collections import Counter as _Counter
_conteo_pretty = _Counter(etiqueta_base(r) for r in runs)
etiquetas = [etiqueta_corrida(r, _conteo_pretty[etiqueta_base(r)] > 1)
             for r in runs]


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


lines = ["# DistroRL — Tabla agregada (mediana de 3 repeticiones; arranque: 1 observación)",
         "",
         "Generada por `suite/aggregate.py` desde los JSON de `resultados/`.",
         "No editar a mano.",
         "",
         "«Menos es mejor» en segundos y ns; «más es mejor» en MIPS, MB/s, MiB/s e IOPS.",
         ""]
header = "| Prueba | " + " | ".join(etiquetas) + " |"
sep = "| --- | " + " | ".join("---:" for _ in runs) + " |"
lines += [header, sep]
for tid, label in ORDER:
    row = f"| {label} | " + " | ".join(
        cell(r.get("tests", {}).get(tid)) for r in runs) + " |"
    lines.append(row)
# Seccion de media geometrica (resumen general, estilo Phoronix).
lines += ["", "## Media geométrica (resumen general)", "",
          "Número único por distro: media geométrica de los puntajes de "
          "todas las pruebas con resultado válido. Las pruebas «menos es "
          "mejor» (segundos, ns) se invierten a escala «más es mejor» con "
          "(1/x)*100; las «más es mejor» se toman tal cual. Solo se "
          "incluyen pruebas con estado ok y mediana > 0; las inválidas o "
          "ausentes se excluyen y se anota cuántas pruebas entraron. Como "
          "las pruebas tienen escalas muy distintas, el número es un "
          "índice resumen dentro de esta batería, no una magnitud física.",
          "",
          "| Distro | Media geométrica | Pruebas incluidas |",
          "| --- | ---: | ---: |"]
for _r, _nombre in zip(runs, etiquetas):
    _s = _r.get("summary", {}) or {}
    _valor = _s.get("media_geometrica")
    _texto = f"{_valor}" if _valor is not None else "—"
    lines.append(f"| {_nombre} | {_texto} | {_s.get('n_pruebas', 0)}/{len(ORDER)} |")
lines += ["", "## Entorno por corrida", ""]
for r, _nombre in zip(runs, etiquetas):
    d, e = r.get("distro", {}), r.get("env", {})
    lines.append(f"- **{_nombre}** ({r.get('date')}): "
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
