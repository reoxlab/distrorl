#!/usr/bin/env python3
"""Regenera los campos derivados y la tabla de la campaña."""
import argparse
import json
from pathlib import Path
from indice import PRUEBAS, REFERENCIA, cargar, clasificar

ap = argparse.ArgumentParser(description=__doc__)
ap.add_argument("carpeta", type=Path, nargs="?", default=Path(__file__).resolve().parents[1] / "resultados")
ap.add_argument("--referencia", default=REFERENCIA, help="Nombre de archivo sin fecha ni sufijo del host")
args = ap.parse_args()
rutas, datos = cargar(args.carpeta)
ranking, especiales = clasificar(datos, args.referencia)
lines = ["# DistroRL — Campaña en HAL", "", "## Clasificación principal (15/15)", "",
         f"Se asignan 100 puntos a {args.referencia}. Un índice mayor indica mayor rendimiento relativo.", "",
         "| Puesto | Distribución | Índice |", "|---:|---|---:|"]
for i, n in enumerate(ranking, 1):
    lines.append(f"| {i} | {n} | {datos[n]['summary']['media_geometrica']:.4f} |")
lines += ["", "## Casos especiales sin índice", "", "| Distribución | Pruebas | Motivo | Faltantes |",
          "|---|---:|---|---|"]
for n in especiales:
    s = datos[n]["summary"]
    lines.append(f"| {n} | {s['n_pruebas']}/15 | {s['motivo']} | {', '.join(s['faltantes']) or '—'} |")
lines += ["", "## Mediciones", "", "Se indica la mediana y, entre paréntesis, la desviación estándar muestral en la misma unidad. Con una observación se indica —.", ""]
for n, r in datos.items():
    e = r["env"]
    lines += [f"### [{n}]({rutas[n].name}) · {r['distro']['pretty']}", "",
              f"{r['date']} · kernel {e.get('kernel')} · gcc {e.get('gcc')} · glibc {e.get('glibc')} · Python {e.get('python3')} · OpenSSL {e.get('openssl')} · escritorio {e.get('desktop')}.",
              r["host"].get("load_note", ""), "", "| Prueba | Mediana (desviación) |", "|---|---:|"]
    for k, etiqueta in PRUEBAS.items():
        t = r["tests"].get(k, {})
        valor = "Ausente o inválida"
        if k in r["summary"]["pruebas"]:
            desv = "—" if t["stdev"] is None else format(t["stdev"], ".4g")
            valor = f"{t['median']} ({desv}) {t['unit']}"
        lines.append(f"| {etiqueta} | {valor} |")
    lines += [""] + [f"- {nota}" for nota in r.get("notes", [])] + [""]
for n, ruta in rutas.items():
    ruta.write_text(json.dumps(datos[n], ensure_ascii=False, indent=2) + "\n")
(args.carpeta / "tabla-agregada.md").write_text("\n".join(lines))
print(f"{len(ranking)} clasificadas y {len(especiales)} casos especiales")
