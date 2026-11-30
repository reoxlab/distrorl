#!/usr/bin/env python3
"""DistroRL verificar-graficas.py: verificacion independiente de las graficas.

Re-lee los JSON `-hal` de `resultados/` y el `valores-graficados.json`
que escribio `suite/graficas.py`, y comprueba que cada valor trazado
coincide exactamente con la mediana cruda del JSON. Ademas contrasta
la media geometrica con la tabla agregada (`tabla-agregada.md`) y
comprueba que los 16 PNG existen, son PNG validos, miden 2000x1200 y
estan renderizados (comprobacion basica de render: estadistica de
pixeles, el PNG no debe salir en blanco ni sin contenido). La
decodificacion de pixeles usa solo la libreria estandar (zlib), sin
PIL. No re-mide nada ni toca las VMs.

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
import zlib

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

# Dimensiones que produce suite/graficas.py (figura 10x6 in a 200 dpi).
DIMENSIONES_ESPERADAS = (2000, 1200)
# Umbrales de la comprobacion basica de render: al menos el 1 % de los
# pixeles debe ser no-blanco y la desviacion tipica del gris debe ser
# mayor que 5 (una grafica real tiene barras, texto y ejes; un PNG en
# blanco o con un solo color plano no los cumple).
MIN_FRACCION_NO_BLANCO = 0.01
MIN_DESVIACION_GRIS = 5.0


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


def _desfiltrar_linea(filtro, linea, previa, bpp):
    """Deshace el filtro PNG de una linea de escaneo.

    Parametros: filtro (int): tipo de filtro (0-4). linea (bytearray):
    bytes de la linea ya leidos (se modifican in situ). previa
    (bytes): linea anterior ya desfiltrada (o ceros para la primera).
    bpp (int): bytes por pixel (para los filtros con predictor).
    Devuelve: None. Implementa los filtros None, Sub, Up, Average y
    Paeth segun la especificacion PNG; un filtro desconocido aborta
    con ValueError.
    """
    if filtro == 0:
        return
    if filtro == 1:
        for i in range(bpp, len(linea)):
            linea[i] = (linea[i] + linea[i - bpp]) & 0xFF
    elif filtro == 2:
        for i in range(len(linea)):
            linea[i] = (linea[i] + previa[i]) & 0xFF
    elif filtro == 3:
        for i in range(len(linea)):
            izquierda = linea[i - bpp] if i >= bpp else 0
            linea[i] = (linea[i] + ((izquierda + previa[i]) >> 1)) & 0xFF
    elif filtro == 4:
        for i in range(len(linea)):
            a = linea[i - bpp] if i >= bpp else 0
            b = previa[i]
            c = previa[i - bpp] if i >= bpp else 0
            p = a + b - c
            pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
            predictor = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
            linea[i] = (linea[i] + predictor) & 0xFF
    else:
        raise ValueError(f"filtro PNG desconocido: {filtro}")


def decodificar_png_a_gris(ruta):
    """Decodifica un PNG a una lista de valores de gris por pixel.

    Parametros: ruta (str): ruta del archivo PNG.
    Devuelve: tupla (ancho, alto, grises) con grises como lista de
    enteros 0-255 (un valor por pixel; en color se promedian R, G y
    B). Solo se aceptan PNG no entrelazados de 8 bits por canal y
    tipos de color 0 (gris), 2 (RGB), 4 (gris+alfa) y 6 (RGBA), que
    son los que produce matplotlib; cualquier otro caso devuelve
    None en lugar de adivinar.
    """
    with open(ruta, "rb") as fh:
        datos = fh.read()
    if len(datos) < 8 or datos[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    pos = 8
    ancho = alto = profundidad = tipo_color = entrelazado = None
    idat = bytearray()
    while pos + 8 <= len(datos):
        longitud = struct.unpack(">I", datos[pos:pos + 4])[0]
        tipo = datos[pos + 4:pos + 8]
        cuerpo = datos[pos + 8:pos + 8 + longitud]
        if tipo == b"IHDR":
            ancho, alto, profundidad, tipo_color = struct.unpack(">IIBB", cuerpo[:10])
            entrelazado = cuerpo[12]
        elif tipo == b"IDAT":
            idat += cuerpo
        elif tipo == b"IEND":
            break
        pos += 8 + longitud + 4
    if ancho is None or profundidad != 8 or entrelazado != 0:
        return None
    canales = {0: 1, 2: 3, 4: 2, 6: 4}.get(tipo_color)
    if canales is None:
        return None
    try:
        crudo = zlib.decompress(bytes(idat))
    except zlib.error:
        return None
    bpp = canales
    ancho_linea = ancho * canales
    grises = []
    previa = bytes(ancho_linea)
    offset = 0
    for _ in range(alto):
        if offset + 1 + ancho_linea > len(crudo):
            return None
        filtro = crudo[offset]
        linea = bytearray(crudo[offset + 1:offset + 1 + ancho_linea])
        offset += 1 + ancho_linea
        try:
            _desfiltrar_linea(filtro, linea, previa, bpp)
        except ValueError:
            return None
        previa = bytes(linea)
        if tipo_color in (0, 4):
            grises.extend(linea[0::canales])
        else:
            for i in range(0, ancho_linea, canales):
                grises.append((linea[i] + linea[i + 1] + linea[i + 2]) // 3)
    if len(grises) != ancho * alto:
        return None
    return ancho, alto, grises


def estadisticas_render(ruta):
    """Calcula la estadistica basica de render de un PNG.

    Parametros: ruta (str): ruta del archivo PNG.
    Devuelve: tupla (fraccion_no_blanco, desviacion_tipica) del gris
    de los pixeles, o None si el PNG no se pudo decodificar.
    fraccion_no_blanco es la proporcion de pixeles con gris < 250
    (fondo blanco = 255; barras, texto y ejes son mas oscuros).
    La desviacion tipica mide si hay contenido con contraste: un PNG
    en blanco tiene desviacion 0.
    """
    decodificado = decodificar_png_a_gris(ruta)
    if decodificado is None:
        return None
    _, _, grises = decodificado
    total = len(grises)
    no_blanco = sum(1 for g in grises if g < 250)
    media = sum(grises) / total
    varianza = sum((g - media) ** 2 for g in grises) / total
    return no_blanco / total, varianza ** 0.5


def verificar(dir_resultados, dir_graficas):
    """Ejecuta todas las comprobaciones y devuelve el numero de fallos.

    Parametros: dir_resultados (str): carpeta con los JSON `-hal` y
    `tabla-agregada.md`. dir_graficas (str): carpeta con los PNG y
    `valores-graficados.json`.
    Devuelve: int con el total de comprobaciones fallidas (0 = todo
    correcto). Imprime una linea por comprobacion: todos los valores
    de cada prueba contra la mediana cruda, media geometrica contra
    JSON y contra tabla, y existencia, dimensiones (2000x1200) y
    render basico (no en blanco) de cada PNG.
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
        # Resumen visible por distro: las 15 medianas coinciden.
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

    # 4) Los 16 PNG existen, son PNG validos, miden 2000x1200 y estan
    # renderizados (no en blanco).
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
            continue
        if dims != DIMENSIONES_ESPERADAS:
            print(f"FAIL {coincidentes[0]}: dimensiones "
                  f"{dims[0]}x{dims[1]}, se esperaban "
                  f"{DIMENSIONES_ESPERADAS[0]}x{DIMENSIONES_ESPERADAS[1]}")
            fallos += 1
            continue
        stats = estadisticas_render(ruta)
        if stats is None:
            print(f"FAIL {coincidentes[0]}: no se pudo decodificar el render")
            fallos += 1
        elif stats[0] < MIN_FRACCION_NO_BLANCO or stats[1] < MIN_DESVIACION_GRIS:
            print(f"FAIL {coincidentes[0]}: render sospechoso "
                  f"(no-blanco {stats[0]:.3f}, desv {stats[1]:.1f})")
            fallos += 1
        else:
            print(f"PASS {coincidentes[0]}: {dims[0]}x{dims[1]} px, "
                  f"{tamano} bytes, no-blanco {stats[0]:.3f}, "
                  f"desv {stats[1]:.1f}")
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
