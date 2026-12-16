#!/usr/bin/env python3
"""Contrasta la publicación con las repeticiones originales mediante un producto directo."""
import json
import math
import statistics
from pathlib import Path
from PIL import Image, ImageStat
from indice import PRUEBAS, EXTRAS, cargar

raiz = Path(__file__).resolve().parents[1]
carpeta = raiz / "graficas"
_, datos = cargar(raiz / "resultados")
tabla = (raiz / "resultados/tabla-agregada.md").read_text().splitlines()
publicado = json.loads((carpeta / "valores-graficados.json").read_text())
base = datos[publicado["referencia"]]["tests"]
indices = {}
especiales = {}
for n, r in datos.items():
    razones = []
    for k in PRUEBAS:
        t = r["tests"].get(k, {})
        valores = publicado["pruebas"][k]["valores"]
        if t.get("status") != "ok" or not t.get("median") or t["median"] < 0:
            assert n not in valores, (n, k)
            continue
        v = statistics.median(t["reps"])
        d = statistics.stdev(t["reps"]) if len(t["reps"]) > 1 else None
        assert v == t["median"] and d == t["stdev"], (n, k)
        assert valores[n] == dict(median=v, stdev=d), (n, k)
        b = statistics.median(base[k]["reps"])
        razones.append(v/b if t["higher_is_better"] else b/v)
    s = r["summary"]
    assert s["n_pruebas"] == len(razones) and s["referencia"] == publicado["referencia"], n
    if n in EXTRAS or len(razones) != 15:
        assert s["media_geometrica"] is None, n
        especiales[n] = s
    else:
        indice = 100 * math.prod(razones)**(1/15)
        assert math.isclose(indice, s["media_geometrica"], rel_tol=1e-12), n
        indices[n] = s["media_geometrica"]
assert especiales == publicado["casos_especiales"]
assert indices == publicado["media_geometrica"]
assert sorted(indices, key=indices.get, reverse=True) == publicado["ranking"]
for i, n in enumerate(publicado["ranking"], 1):
    assert f"| {i} | {n} | {indices[n]:.4f} |" in tabla, n
for i, k in enumerate([*PRUEBAS, "media-geometrica"], 1):
    with Image.open(carpeta / f"{i:02}-{k}.png") as png:
        assert png.format == "PNG" and png.width >= 1200 and png.height >= 900, k
        gris = png.convert("L")
        assert ImageStat.Stat(gris).stddev[0] > 10, k
print(f"Se verificaron {len(indices)} índices, {len(especiales)} casos especiales y 16 gráficas.")
