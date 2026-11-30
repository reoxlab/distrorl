#!/usr/bin/env python3
"""DistroRL graficas.py: genera las 16 graficas de barras de la Fase 3.

Lee las medianas de los JSON `-hal` de `resultados/` (6 distros, 15 pruebas
cada una, 3 repeticiones por prueba salvo arranque: 1 observación, mediana) y escribe 16 PNG de calidad publicacion
en `graficas/`: una grafica por metrica (15) mas la media geometrica
estilo Phoronix (1).

Uso: ~/.venvs/distrorl-charts/bin/python suite/graficas.py
Se ejecuta desde cualquier directorio; las rutas se resuelven respecto
a la raiz del repo (un nivel arriba de este script).

Colores de marca Reox Lab: vino #80001E, dorado #CCA757, carbon #131315.
La mejor distro de cada prueba va en dorado; las demas en vino. Fondo
claro, texto carbon. Las barras se ordenan por rendimiento (la mejor
arriba) y cada barra lleva su valor visible con su unidad en el eje.

Regla: ningun numero se inventa; todo valor graficado sale de la mediana
del JSON crudo. El script ademas escribe `graficas/valores-graficados.json`
con cada valor trazado, para que `verificar-graficas.py` lo contraste de
forma independiente contra los JSON.
"""
import glob
import json
import math
import os

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker

# --- Constantes de marca y de presentacion ---------------------------------

VINO = "#80001E"
DORADO = "#CCA757"
CARBON = "#131315"
GRIS = "#5A5A5E"
FONDO = "#FFFFFF"
DPI = 200
TAMANO_FIGURA = (10, 6)

# Orden canonico de pruebas (mismo que suite/aggregate.py) con su etiqueta
# en espanol y el nombre de archivo de salida.
ORDEN = [
    ("cpu-7zip-1t", "7-zip 1 hilo", "01-cpu-7zip-1t"),
    ("cpu-7zip-mt", "7-zip multi", "02-cpu-7zip-mt"),
    ("cpu-build", "Compilación C", "03-cpu-build"),
    ("cpu-openssl", "OpenSSL AES-256-GCM", "04-cpu-openssl"),
    ("cpu-nbody", "N-cuerpos C", "05-cpu-nbody"),
    ("mem-bandwidth", "Memoria BW", "06-mem-bandwidth"),
    ("mem-latency", "Memoria latencia", "07-mem-latency"),
    ("disk-seq-read", "Disco seq lectura", "08-disk-seq-read"),
    ("disk-seq-write", "Disco seq escritura", "09-disk-seq-write"),
    ("disk-rand-read-4k", "Disco rand 4k lectura", "10-disk-rand-read-4k"),
    ("disk-rand-write-4k", "Disco rand 4k escritura", "11-disk-rand-write-4k"),
    ("db-sqlite", "SQLite", "12-db-sqlite"),
    ("sys-boot-kernel", "Arranque kernel", "13-sys-boot-kernel"),
    ("sys-boot-userspace", "Arranque userspace", "14-sys-boot-userspace"),
    ("sys-boot-graphical", "Arranque gráfico", "15-sys-boot-graphical"),
]

# Nombres cortos para las etiquetas del eje Y, por id de distro.
NOMBRES_CORTOS = {
    "arch": "Arch Linux",
    "debian": "Debian 13",
    "fedora": "Fedora 45",
    "manjaro": "Manjaro",
    "opensuse-tumbleweed": "openSUSE",
    "ubuntu": "Ubuntu 26.04",
}

PIE = "Mediana de 3 repeticiones · Host HAL · 2026-11-30 · DistroRL Fase 2"
# Pie de las 3 graficas de arranque (n=1, no mediana de 3) y de la media
# geometrica (que incluye los 3 valores de arranque n=1).
PIE_ARRANQUE = "1 observación por arranque · Host HAL · 2026-11-30 · DistroRL Fase 2"
PIE_GEOMEAN = "Mediana de 3 repeticiones (arranque: 1 observación) · Host HAL · 2026-11-30 · DistroRL Fase 2"


def cargar_corridas(dir_resultados):
    """Carga los JSON `-hal` de corridas de un directorio.

    Parametros: dir_resultados (str): carpeta con los `*-hal.json`.
    Devuelve: lista de dicts con claves "id", "nombre" y "run" (el JSON
    completo), ordenada por id de distro para que el resultado sea
    determinista. Solo se aceptan corridas con las 15 pruebas en
    estado "ok"; si alguna falta o falla, se aborta con ValueError
    en lugar de graficar datos incompletos.
    """
    corridas = []
    for ruta in sorted(glob.glob(os.path.join(dir_resultados, "*-hal.json"))):
        with open(ruta, encoding="utf-8") as fh:
            run = json.load(fh)
        did = run["distro"]["id"]
        pruebas = run.get("tests", {})
        faltantes = [tid for tid, _, _ in ORDEN
                     if tid not in pruebas or pruebas[tid].get("status") != "ok"]
        if faltantes:
            raise ValueError(f"{ruta}: pruebas no validas: {faltantes}")
        corridas.append({
            "id": did,
            "nombre": NOMBRES_CORTOS.get(did, did),
            "run": run,
        })
    if not corridas:
        raise ValueError(f"sin JSON *-hal en {dir_resultados}")
    return corridas


def formatear_valor(valor):
    """Formatea un numero para la etiqueta de una barra.

    Parametros: valor (float): mediana a mostrar.
    Devuelve: str sin separador de miles y hasta 3 decimales,
    sin ceros finales innecesarios (p. ej. 7115.0 -> "7115";
    0.069 -> "0.069"; 2.8329 -> "2.833"). Sin separador de miles porque
    en español la coma es el separador decimal y "1,802.35" es ambiguo;
    el formato es el mismo que en el post ("1802.35"). Tres decimales porque con
    solo dos colisionan valores reales distintos (0.063 y 0.064 en
    compilacion C; 0.075 y 0.08 en SQLite) y la etiqueta mentiria.
    """
    texto = f"{valor:.3f}"
    if "." in texto:
        texto = texto.rstrip("0").rstrip(".")
    return texto


def ordenar_por_rendimiento(valores, mayor_es_mejor):
    """Ordena las distros de mejor a peor rendimiento en una prueba.

    Parametros: valores (lista de tuplas (nombre, valor)); mayor_es_mejor
    (bool): True si "mas es mejor" (MIPS, MB/s, MiB/s, IOPS), False si
    "menos es mejor" (segundos, ns).
    Devuelve: la misma lista ordenada con la mejor distro primero. El
    orden respeta la direccion de cada metrica: no se ordena nunca por
    valor bruto sin mirar `higher_is_better`.
    """
    return sorted(valores, key=lambda nv: nv[1], reverse=mayor_es_mejor)


def media_geometrica(run):
    """Re-calcula la media geometrica estilo Phoronix de una corrida.

    Parametros: run (dict del JSON de una corrida, con "tests").
    Devuelve: float redondeado a 2 decimales. Formula: puntaje por
    prueba en escala "mas es mejor" (la mediana tal cual si es
    higher_is_better, o (1/mediana)*100 si es "menos es mejor") y
    media geometrica exp(media(ln(puntaje))). Es la misma formula de
    suite/aggregate.py; se re-calcula aqui para verificar que el
    "summary" guardado en el JSON coincide antes de graficarlo.
    """
    puntajes = []
    for tid, _, _ in ORDEN:
        prueba = run["tests"][tid]
        mediana = prueba["median"]
        puntajes.append(mediana if prueba["higher_is_better"]
                        else (1.0 / mediana) * 100.0)
    return round(math.exp(sum(math.log(p) for p in puntajes) / len(puntajes)), 2)


def dibujar_barras(nombres, valores, titulo, subtitulo, etiqueta_eje_x,
                   nombre_archivo, unidad_en_etiqueta=True, pie=PIE):
    """Dibuja una grafica de barras horizontales y la guarda como PNG.

    Parametros: nombres (lista de str): etiquetas del eje Y, ya en orden
    de mejor a peor (la mejor queda arriba). valores (lista de float):
    valores en el mismo orden. titulo (str): titulo principal en
    espanol. subtitulo (str): linea secundaria (direccion de la
    metrica y contexto). etiqueta_eje_x (str): rotulo del eje X con
    su unidad. nombre_archivo (str): ruta completa del PNG a escribir.
    unidad_en_etiqueta (bool): si es True, cada barra lleva su valor
    formateado al final. pie (str): texto del pie de la grafica (por
    defecto PIE; arranque y media geometrica usan su propio pie).
    Devuelve: None. La mejor barra (primera) va en dorado y las demas
    en vino; fondo claro, texto carbon, rejilla vertical tenue. El
    eje X arranca en 0 para no exagerar diferencias pequenas.
    """
    plt.rcParams.update({
        "font.size": 12,
        "axes.edgecolor": CARBON,
        "axes.labelcolor": CARBON,
        "xtick.color": CARBON,
        "ytick.color": CARBON,
        "text.color": CARBON,
        "figure.facecolor": FONDO,
        "axes.facecolor": FONDO,
        "savefig.facecolor": FONDO,
    })
    fig, ax = plt.subplots(figsize=TAMANO_FIGURA)
    # barh dibuja de abajo arriba: se invierte para que la mejor quede arriba.
    nombres_inv = nombres[::-1]
    valores_inv = valores[::-1]
    colores = [DORADO] + [VINO] * (len(valores) - 1)
    colores_inv = colores[::-1]
    barras = ax.barh(nombres_inv, valores_inv, color=colores_inv,
                     edgecolor=CARBON, linewidth=0.6, height=0.62)
    if unidad_en_etiqueta:
        etiquetas = [formatear_valor(v) for v in valores_inv]
        ax.bar_label(barras, labels=etiquetas, padding=5,
                     fontsize=11, color=CARBON)
    # Marcas del eje X sin separador de miles: el formateador por defecto
    # no usa comas, pero se fija explicito para que ningun valor >= 1000
    # se muestre como "1,802" (ambiguo en español).
    ax.xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f"{x:g}"))
    ax.set_xlabel(etiqueta_eje_x, fontsize=12)
    ax.set_xlim(0, max(valores) * 1.18)
    ax.xaxis.grid(True, linestyle="--", linewidth=0.7, alpha=0.4)
    ax.set_axisbelow(True)
    for costado in ("top", "right", "left"):
        ax.spines[costado].set_visible(False)
    ax.tick_params(axis="y", labelsize=12, length=0)
    ax.tick_params(axis="x", labelsize=11)
    fig.suptitle(titulo, x=0.055, ha="left", fontsize=15,
                 fontweight="bold", color=CARBON)
    ax.set_title(subtitulo, loc="left", fontsize=11, color=GRIS, pad=10)
    fig.text(0.055, 0.01, pie, fontsize=9, color=GRIS)
    fig.tight_layout(rect=[0, 0.03, 1, 0.96])
    fig.savefig(nombre_archivo, dpi=DPI)
    plt.close(fig)


def generar_todas(dir_resultados, dir_salida):
    """Genera las 16 graficas y el JSON de valores graficados.

    Parametros: dir_resultados (str): carpeta con los JSON `-hal`.
    dir_salida (str): carpeta donde se escriben los PNG (se crea
    si no existe).
    Devuelve: dict con las claves "graficas" (lista de rutas PNG
    generadas, en orden) y "valores" (dict con cada valor trazado:
    por prueba, nombre de distro -> mediana; mas la media
    geometrica por distro). Antes de graficar la media geometrica
    se comprueba que el valor re-calculado coincide con el
    "summary" guardado en cada JSON; si difiere, se aborta.
    """
    os.makedirs(dir_salida, exist_ok=True)
    corridas = cargar_corridas(dir_resultados)
    valores_trazados = {"pruebas": {}, "media_geometrica": {}}
    rutas = []

    for tid, etiqueta, slug in ORDEN:
        prueba_ejemplo = corridas[0]["run"]["tests"][tid]
        unidad = prueba_ejemplo["unit"]
        mayor_es_mejor = bool(prueba_ejemplo["higher_is_better"])
        pares = [(c["nombre"], c["run"]["tests"][tid]["median"])
                 for c in corridas]
        ordenados = ordenar_por_rendimiento(pares, mayor_es_mejor)
        direccion = "más es mejor" if mayor_es_mejor else "menos es mejor"
        titulo = f"DistroRL — {etiqueta}"
        # Arranque: 1 observacion (n=1), no mediana de 3; en "menos es
        # mejor" se aclara que gana la barra mas corta, porque la barra
        # mas larga es el peor valor bruto.
        if tid.startswith("sys-boot-"):
            subtitulo = (f"1 observación por arranque · {direccion} — "
                         f"gana la barra más corta · unidad: {unidad}")
            pie = PIE_ARRANQUE
        elif not mayor_es_mejor:
            subtitulo = (f"Mediana de 3 repeticiones · {direccion} — "
                         f"gana la barra más corta · unidad: {unidad}")
            pie = PIE
        else:
            subtitulo = (f"Mediana de 3 repeticiones · {direccion} · "
                         f"unidad: {unidad}")
            pie = PIE
        ruta = os.path.join(dir_salida, f"{slug}.png")
        dibujar_barras([n for n, _ in ordenados],
                       [v for _, v in ordenados],
                       titulo, subtitulo, unidad, ruta, pie=pie)
        rutas.append(ruta)
        valores_trazados["pruebas"][tid] = {
            "etiqueta": etiqueta,
            "unidad": unidad,
            "mayor_es_mejor": mayor_es_mejor,
            "valores": {n: v for n, v in pares},
        }
        print(f"OK {os.path.basename(ruta)}: mejor = "
              f"{ordenados[0][0]} ({formatear_valor(ordenados[0][1])} {unidad})")

    # Grafica 16: media geometrica (resumen general estilo Phoronix).
    pares_geo = []
    for c in corridas:
        recalculada = media_geometrica(c["run"])
        guardada = c["run"].get("summary", {}).get("media_geometrica")
        if guardada is None or abs(recalculada - guardada) > 0.005:
            raise ValueError(
                f"{c['id']}: media geometrica re-calculada {recalculada} "
                f"!= guardada en JSON {guardada}")
        pares_geo.append((c["nombre"], recalculada))
    ordenados_geo = ordenar_por_rendimiento(pares_geo, True)
    ruta_geo = os.path.join(dir_salida, "16-media-geometrica.png")
    dibujar_barras(
        [n for n, _ in ordenados_geo],
        [v for _, v in ordenados_geo],
        "DistroRL — Media geométrica (resumen general)",
        "Índice resumen de las 15 pruebas, estilo Phoronix · más es mejor · "
        "arranque: 1 observación",
        "índice (sin unidad física)",
        ruta_geo, pie=PIE_GEOMEAN)
    rutas.append(ruta_geo)
    valores_trazados["media_geometrica"] = {n: v for n, v in pares_geo}
    print(f"OK 16-media-geometrica.png: mejor = {ordenados_geo[0][0]} "
          f"({formatear_valor(ordenados_geo[0][1])})")

    ruta_valores = os.path.join(dir_salida, "valores-graficados.json")
    with open(ruta_valores, "w", encoding="utf-8") as fh:
        json.dump(valores_trazados, fh, indent=2, ensure_ascii=False)
        fh.write("\n")
    print(f"escrito {ruta_valores}")
    return {"graficas": rutas, "valores": valores_trazados}


def main():
    """Punto de entrada: resuelve rutas del repo y genera las graficas.

    Sin argumentos. Las rutas se calculan desde la ubicacion de este
    script (suite/): resultados en ../resultados, salida en
    ../graficas. Imprime una linea por grafica y aborta si algun
    dato no cuadra (prueba no valida o media geometrica distinta
    de la guardada en el JSON).
    """
    aqui = os.path.dirname(os.path.abspath(__file__))
    raiz = os.path.normpath(os.path.join(aqui, ".."))
    generar_todas(os.path.join(raiz, "resultados"),
                  os.path.join(raiz, "graficas"))


if __name__ == "__main__":
    main()
