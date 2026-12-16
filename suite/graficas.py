#!/usr/bin/env python3
"""Genera las 16 gráficas de la campaña a partir de los JSON agregados."""
import json
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from indice import EXTRAS, PRUEBAS, cargar, clasificar

RAIZ = Path(__file__).resolve().parents[1]
SALIDA = RAIZ / "graficas"
VINO, ORO, GRIS = "#80001E", "#CCA757", "#505963"


def dibujar(titulo, subtitulo, filas, extras, archivo):
    """Guarda un PNG sin devolver datos. Recibe título, subtítulo, filas y extras con nombre, magnitud y etiqueta, y ruta de salida. Los extras carecen de barra."""
    alto = 2 + .245 * (len(filas) + len(extras))
    fig, ax = plt.subplots(figsize=(10, alto))
    fig.subplots_adjust(left=.20, right=.74, top=1-1/alto, bottom=.55/alto)
    fig.text(.04, 1-.37/alto, titulo, fontsize=17, weight="bold", color=VINO)
    fig.text(.04, 1-.68/alto, subtitulo, fontsize=10)
    ax.set_ylim(len(filas)+len(extras)+1, -.6)
    ax.set_xlim(0, max(v for _, v, _ in filas)*1.02)
    ax.set_axisbelow(True)
    ax.grid(axis="x", alpha=.18)
    ax.set_yticks([])
    ax.spines[:].set_visible(False)
    ax.barh(range(len(filas)), [v for _, v, _ in filas], height=.67,
            color=[ORO]+[VINO]*(len(filas)-1))
    trans = ax.get_yaxis_transform()
    for i, (n, _, etiqueta) in enumerate(filas):
        ax.text(-.02, i, n, transform=trans, ha="right", va="center", fontsize=9)
        ax.text(1.02, i, etiqueta, transform=trans, va="center", fontsize=9)
    if extras:
        ax.axhspan(len(filas)-.4, len(filas)+len(extras)+.8, color="#F0F2F4")
        ax.text(.02, len(filas)+.4, "Casos especiales · fuera de clasificación",
                transform=trans, va="center", weight="bold", color=GRIS)
        for i, (n, _, etiqueta) in enumerate(extras, len(filas)+1):
            ax.text(.02, i+.4, n, transform=trans, va="center", fontsize=9)
            ax.text(.45, i+.4, etiqueta, transform=trans, va="center", fontsize=9)
    fig.text(.04, .1/alto, "DistroRL   /   HAL    ·    Umbral de inicio ≤ 55 °C", color=GRIS, fontsize=9)
    fig.savefig(archivo, dpi=160)
    plt.close(fig)


def generar():
    """Sin parámetros ni retorno. Contrasta resúmenes, publica las medianas y la dispersión y conserva el orden del índice sin redondear."""
    SALIDA.mkdir(exist_ok=True)
    _, datos = cargar(RAIZ / "resultados")
    previos = {n: r["summary"] for n, r in datos.items()}
    ref = next(iter(previos.values()))["referencia"]
    ranking, extras = clasificar(datos, ref)
    if any(previos[n] != r["summary"] for n, r in datos.items()):
        raise ValueError("Se requiere regenerar la tabla con aggregate.py")
    salida = dict(referencia=ref, ranking=ranking, casos_especiales={n: previos[n] for n in extras},
                  media_geometrica={n: previos[n]["media_geometrica"] for n in ranking}, pruebas={})
    for i, (k, titulo) in enumerate(PRUEBAS.items(), 1):
        base = datos[ref]["tests"][k]
        mayor = base["higher_is_better"]
        valores = {}
        filas, aparte = [], []
        for n in ranking + extras:
            t = datos[n]["tests"].get(k, {})
            if k not in previos[n]["pruebas"]:
                aparte.append((n, None, "Sin dato válido"))
                continue
            v, d = t["median"], t["stdev"]
            valores[n] = dict(median=v, stdev=d)
            texto = "—" if d is None else f"{d:.4g}"
            (filas if n in ranking else aparte).append((n, v, f"{v}   ({texto})"))
        filas.sort(key=lambda fila: fila[1], reverse=mayor)
        sentido = "más" if mayor else "menos"
        detalle = f"Mediana (desviación estándar muestral) en {base['unit']}   ·   {sentido} es mejor   ·   — una observación"
        dibujar(titulo, detalle, filas, aparte, SALIDA / f"{i:02}-{k}.png")
        salida["pruebas"][k] = dict(unidad=base["unit"], mayor_es_mejor=mayor, valores=valores)
    filas = [(n, v, f"{v:.4f}") for n, v in salida["media_geometrica"].items()]
    aparte = [(n, None, f"{previos[n]['n_pruebas']}/15 · " + ("extra" if n in EXTRAS else "parcial")) for n in extras]
    dibujar("Rendimiento relativo · 15/15", f"Media geométrica   ·   {ref} = 100   ·   más es mejor   ·   {len(ranking)} distribuciones",
            filas, aparte, SALIDA / "16-media-geometrica.png")
    (SALIDA / "valores-graficados.json").write_text(json.dumps(salida, ensure_ascii=False, indent=2)+"\n")


if __name__ == "__main__":
    generar()
