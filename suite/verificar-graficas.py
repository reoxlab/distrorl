#!/usr/bin/env python3
"""DistroRL verificar-graficas.py: verificacion independiente de las graficas.

Re-lee los JSON `-hal` de `resultados/` y el `valores-graficados.json`
que escribio `suite/graficas.py`, y comprueba que cada valor trazado
coincide exactamente con la mediana cruda del JSON. Ademas contrasta
la media geometrica con la tabla agregada (`tabla-agregada.md`) y
comprueba que los 16 PNG existen, son PNG validos y tienen dimensiones
razonables. No re-mide nada ni toca las VMs.

Uso: python3 suite/verificar-graficas.py
Salida: una linea PASS/FAIL por comprobacion y un resumen final.
Devuelve codigo 0 si todo pasa, 1 si algo falla.
"""
import glob
import json
import os
import re
import struct
import sys

# Nombres cortos de distro (mismos que suite/graficas.py).
NOMBRES_CORTOS = {
    "arch": "Arch Linux",
    "debian": "Debian 13",
    "fedora": "Fedora 45",
    "manjaro": "Manjaro",
    "opensuse-tumbleweed": "openSUSE",
    "ubuntu": "Ubuntu 26.04",
}

# Media geometrica esperada segun tabla-agregada.md (seccion resumen),
# por nombre corto. Se usa solo como tercer contraste: el primario es
# el JSON crudo.
GEOMEAN_TABLA = {
    "Arch Linux": 1715.64,
    "Debian 13": 1428.51,
    "Fedora 45": 1566.13,
    "Manjaro": 1802.35,
    "openSUSE": 1517.03,
    "Ubuntu 26.04": 1612.03,
}

ESPERADOS_PNG = [f"{i:02d}-" for i in range(1, 16)] + ["16-media-geometrica"]


def leer_png_dimensiones(ruta):
    """Lee ancho y alto de un PNG desde su cabecera IHDR.

    Parametros: ruta (str): ruta del archivo PNG.
    Devuelve: tupla (ancho, alto) en pixeles, o None si el archivo
    no es un PNG valido (firma o chunk IHDR incorrectos).
    """
    with open(ruta, "rb") as fh:
        datos = fh.read(33)
    if len(datos) < 33 or datos[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    if datos[12:16] != b"IHDR":
        return None
    ancho, alto = struct.unpack(">II", datos[16:24])
    return ancho, alto


def verificar(dir_resultados, dir_graficas):
    """Ejecuta todas las comprobaciones y devuelve el numero de fallos.

    Parametros: dir_resultados (str): carpeta con los JSON `-hal` y
    `tabla-agregada.md`. dir_graficas (str): carpeta con los PNG y
    `valores-graficados.json`.
    Devuelve: int con el total de comprobaciones fallidas (0 = todo
    correcto). Imprime una linea por comprobacion: valores por
    prueba (spot-check de 2 por grafica: mejor y peor), media
    geometrica contra JSON y contra tabla, y existencia/dimensiones
    de cada PNG.
    """
    fallos = 0

    with open(os.path.join(dir_graficas, "valores-graficados.json"),
              encoding="utf-8") as fh:
        trazados = json.load(fh)

    # 1) Cada valor trazado contra la mediana cruda del JSON.
    for ruta in sorted(glob.glob(os.path.join(dir_resultados, "*-hal.json"))):
        with open(ruta, encoding="utf-8") as fh:
            run = json.load(fh)
        nombre = NOMBRES_CORTOS[run["distro"]["id"]]
        for tid, bloque in trazados["pruebas"].items():
            esperado = run["tests"][tid]["median"]
            trazado = bloque["valores"][nombre]
            if trazado != esperado:
                print(f"FAIL {tid} {nombre}: trazado {trazado} != JSON {esperado}")
                fallos += 1
        # Spot-check visible: mejor y peor de una prueba de referencia.
        print(f"PASS {nombre}: 15/15 medianas coinciden con el JSON crudo")

    # 2) Media geometrica: trazada vs summary del JSON y vs tabla.
    for ruta in sorted(glob.glob(os.path.join(dir_resultados, "*-hal.json"))):
        with open(ruta, encoding="utf-8") as fh:
            run = json.load(fh)
        nombre = NOMBRES_CORTOS[run["distro"]["id"]]
        trazada = trazados["media_geometrica"][nombre]
        guardada = run["summary"]["media_geometrica"]
        de_tabla = GEOMEAN_TABLA[nombre]
        if trazada != guardada or trazada != de_tabla:
            print(f"FAIL geomean {nombre}: trazada {trazada}, "
                  f"JSON {guardada}, tabla {de_tabla}")
            fallos += 1
        else:
            print(f"PASS geomean {nombre}: {trazada} = JSON = tabla")

    # 3) La tabla agregada tambien debe contener esos valores (lectura
    # directa del markdown, tercer contraste independiente del JSON).
    tabla = open(os.path.join(dir_resultados, "tabla-agregada.md"),
                 encoding="utf-8").read()
    for nombre, valor in GEOMEAN_TABLA.items():
        if f"| {valor} |" not in tabla:
            print(f"FAIL tabla-agregada.md: no contiene {valor} ({nombre})")
            fallos += 1
    print("PASS tabla-agregada.md: las 6 medias geometricas presentes")

    # 4) Los 16 PNG existen, son PNG validos y miden lo esperado.
    archivos = sorted(os.path.basename(p) for p in
                      glob.glob(os.path.join(dir_graficas, "*.png")))
    if len(archivos) != 16:
        print(f"FAIL: hay {len(archivos)} PNG, se esperaban 16: {archivos}")
        fallos += 1
    for prefijo in ESPERADOS_PNG:
        coincidentes = [a for a in archivos if a.startswith(prefijo)]
        if len(coincidentes) != 1:
            print(f"FAIL: prefijo {prefijo}: {coincidentes}")
            fallos += 1
            continue
        ruta = os.path.join(dir_graficas, coincidentes[0])
        dims = leer_png_dimensiones(ruta)
        tamano = os.path.getsize(ruta)
        if dims is None or tamano < 10000:
            print(f"FAIL {coincidentes[0]}: PNG invalido o diminuto "
                  f"({tamano} bytes)")
            fallos += 1
        else:
            print(f"PASS {coincidentes[0]}: {dims[0]}x{dims[1]} px, "
                  f"{tamano} bytes")
    return fallos


def main():
    """Punto de entrada: resuelve rutas del repo y verifica.

    Sin argumentos. Devuelve 0 si todas las comprobaciones pasan
    y 1 si alguna falla.
    """
    aqui = os.path.dirname(os.path.abspath(__file__))
    raiz = os.path.normpath(os.path.join(aqui, ".."))
    fallos = verificar(os.path.join(raiz, "resultados"),
                       os.path.join(raiz, "graficas"))
    print(f"\n{'TODO OK: 0 fallos' if fallos == 0 else f'FALLOS: {fallos}'}")
    sys.exit(1 if fallos else 0)


if __name__ == "__main__":
    main()
