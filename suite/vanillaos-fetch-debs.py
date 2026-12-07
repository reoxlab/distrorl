#!/usr/bin/env python3
# vanillaos-fetch-deps.py — resuelve y extrae .deb de Debian Sid a un
# prefijo de usuario para Vanilla OS 3 (ABRoot).
#
# Por qué existe: Vanilla OS 3 es inmutable (la raíz es btrfs de solo
# lectura), /usr/local es un enlace a /var/usrlocal (de root) y el sistema
# NO trae sudo, ni apt, ni dpkg («sudo: command not found», verificado
# 2026-12-06 en HAL; abroot exige root y la cuenta root no tiene
# contraseña conocida). Sin root no se puede instalar nada en el sistema,
# así que las dependencias del bench se descargan como .deb de Debian Sid
# (la base de Vanilla OS 3) y se extraen con ar+tar a un prefijo dentro
# del home del usuario (que vive en /var/home y persiste entre reinicios),
# quitando el nivel usr/ para que el prefijo sea válido para gcc
# (bin/gcc, lib/gcc/.../cc1, include/, lib/x86_64-linux-gnu/).
#
# Uso: vanillaos-fetch-deps.py [--prefijo DIR] [--cache DIR]
#   --prefijo: donde extraer (por defecto ~/distrorl/deps).
#   --cache: donde guardar Packages.gz y los .deb (por defecto
#     ~/.cache/distrorl-debs; sobrevive entre corridas del driver).
# Escribe <prefijo>/../deps-env.sh con PATH, LD_LIBRARY_PATH,
# C_INCLUDE_PATH, CPLUS_INCLUDE_PATH y LIBRARY_PATH; suite/run.sh lo
# carga si existe. Devuelve 0 si gcc compila+enlaza y make/7z funcionan.
"""Resuelve el cierre de dependencias de Debian Sid y lo extrae a un
prefijo de usuario (sin root) para Vanilla OS 3."""
import argparse
import gzip
import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.request

# Espejo de Debian (mismo que usa install_apt_nitrux).
BASE = "https://deb.debian.org/debian"
# Índice de paquetes de Sid (la base de Vanilla OS 3 es Debian Sid).
INDICE_URL = BASE + "/dists/sid/main/binary-amd64/Packages.gz"
# Paquetes raíz: lo que la suite necesita y no trae la base de Vanilla OS.
# gcc (toolchain), libc6-dev (cabeceras), make, p7zip-full (7z),
# sysbench (su .deb de Sid es 1.0.20+ds, la misma versión que Debian 12 y
# Arch; el cierre trae libmysqlclient/libpq, que solo se cargan, no se
# usan: la suite solo corre «sysbench memory») y libaio-dev (cabeceras
# para compilar fio desde fuentes, como en nitrux).
PAQUETES_RAIZ = ["gcc", "libc6-dev", "make", "p7zip-full", "sysbench",
                 "libaio-dev"]
# Paquetes que NO se extraen aunque estén en el cierre: la base ya los
# trae en la misma generación de Sid y su sombra en el prefijo podría
# chocar con el cargador del sistema (libc6 con el ld.so de la base).
SIN_EXTRAER = {"libc6", "libgcc-s1", "libstdc++6"}


def descarga(url, destino):
    """Descarga una URL a un archivo, con 3 reintentos.

    Parámetros: url (str), destino (str, ruta del archivo).
    Devuelve: None. Lanza la última excepción si los 3 intentos fallan.
    """
    for intento in range(1, 4):
        try:
            print("  descarga %s" % url, flush=True)
            urllib.request.urlretrieve(url, destino)
            return
        except Exception as exc:  # noqa: BLE001 - reintento, se registra
            print("  intento %d falló: %s" % (intento, exc), flush=True)
            if intento == 3:
                raise
    return None


def lee_indice(ruta_gz):
    """Lee Packages.gz y devuelve el índice y el mapa de Provides.

    Parámetros: ruta_gz (str, ruta del Packages.gz descomprimido por gzip).
    Devuelve: (indice, proporciona) donde indice es {nombre: {version,
    depends, pre-depends, filename, size, sha256}} y proporciona es
    {nombre virtual: [paquetes reales que lo proveen]}.
    """
    indice = {}
    proporciona = {}
    actual = {}
    # Los campos largos (Depends) se parten en varias líneas; las
    # continuaciones empiezan por un espacio y se pegan al campo anterior.
    ultimo_campo = None
    with gzip.open(ruta_gz, "rt", errors="replace") as fichero:
        for linea in fichero:
            linea = linea.rstrip("\n")
            if not linea:
                if "Package" in actual:
                    nombre = actual["Package"]
                    indice[nombre] = actual
                    for prov in actual.get("Provides", "").split(", "):
                        prov = prov.strip()
                        if prov:
                            proporciona.setdefault(prov, []).append(nombre)
                actual = {}
                ultimo_campo = None
                continue
            if linea[0] == " " and ultimo_campo:
                actual[ultimo_campo] += linea
                continue
            if ": " in linea:
                clave, valor = linea.split(": ", 1)
                actual[clave] = valor
                ultimo_campo = clave
    if "Package" in actual:
        indice[actual["Package"]] = actual
    return indice, proporciona


def limpia_alternativa(texto):
    """Quita la restricción de versión y el calificador de arquitectura.

    Parámetros: texto (str, p. ej. «libfoo (>= 1.2) [amd64]»).
    Devuelve: el nombre del paquete (str).
    """
    texto = texto.strip()
    if "(" in texto:
        texto = texto[:texto.index("(")].strip()
    if "[" in texto:
        texto = texto[:texto.index("[")].strip()
    return texto


def resuelve(raices, indice, proporciona):
    """Resuelve el cierre transitivo de Depends y Pre-Depends.

    Parámetros: raices (lista de nombres), indice (del lee_indice),
    proporciona (mapa de Provides).
    Devuelve: lista ordenada por nombre con los diccionarios de paquetes
    del cierre (raíces incluidas). Las dependencias virtuales se
    resuelven con el primer proveedor del índice; las alternativas
    («a | b») se resuelven con la primera que exista.
    """
    vistos = set()
    cola = list(raices)
    cierre = []
    while cola:
        nombre = cola.pop(0)
        if nombre in vistos:
            continue
        vistos.add(nombre)
        if nombre not in indice:
            # Nombre virtual: primer proveedor del índice.
            if nombre in proporciona:
                nombre = proporciona[nombre][0]
            else:
                print("  AVISO: paquete sin candidato: %s" % nombre)
                continue
        paquete = indice[nombre]
        cierre.append(paquete)
        for campo in ("Depends", "Pre-Depends"):
            for grupo in paquete.get(campo, "").split(", "):
                grupo = grupo.strip()
                if not grupo:
                    continue
                for alternativa in grupo.split(" | "):
                    candidato = limpia_alternativa(alternativa)
                    if candidato in indice or candidato in proporciona:
                        cola.append(candidato)
                        break
                else:
                    print("  AVISO: dependencia sin candidato: %s" % grupo)
    return sorted(cierre, key=lambda p: p["Package"])


def extrae_deb(ruta_deb, prefijo):
    """Extrae un .deb al prefijo, quitando el nivel usr/.

    Parámetros: ruta_deb (str), prefijo (str, destino).
    Devuelve: None. Usa ar+tar (presentes en la base de Vanilla OS).
    Los archivos fuera de usr/ se omiten con un aviso (ninguno de los
    paquetes del cierre los trae, salvo la documentación de /usr/share).
    """
    temporal = tempfile.mkdtemp(prefix="distrorl-deb-")
    try:
        subprocess.run(["ar", "x", ruta_deb], cwd=temporal, check=True)
        datos = None
        for entrada in os.listdir(temporal):
            if entrada.startswith("data.tar"):
                datos = os.path.join(temporal, entrada)
        if datos is None:
            print("  AVISO: %s sin data.tar" % ruta_deb)
            return
        subprocess.run(["tar", "-xf", datos], cwd=temporal, check=True)
        # Copia con cp -a (no con shutil.copytree: con dirs_exist_ok no
        # sobrescribe los enlaces simbólicos ya existentes y la segunda
        # extracción del mismo paquete falla con «File exists»).
        origen_usr = os.path.join(temporal, "usr")
        if os.path.isdir(origen_usr):
            subprocess.run(["cp", "-a", origen_usr + "/.", prefijo],
                           check=True)
        for entrada in os.listdir(temporal):
            if entrada == "usr":
                continue
            if entrada.startswith("data.tar") or entrada in (
                    "debian-binary", "control.tar.zst", "control.tar.xz",
                    "control.tar.gz"):
                continue
            print("  AVISO: se omite %s fuera de usr/" % entrada)
    finally:
        shutil.rmtree(temporal, ignore_errors=True)


def arregla_envoltorios_7zip(prefijo):
    """Reescribe los envoltorios 7z/7za/7zr para que apunten al prefijo.

    Parámetros: prefijo (str).
    Devuelve: None. El paquete 7zip de Sid trae /usr/bin/7z (y 7za, 7zr)
    como guiones de shell con la ruta /usr/lib/7zip/<binario> cableada;
    en el prefijo esa ruta no existe (el binario real está en
    <prefijo>/lib/7zip/) y «7z i» falla (misma trampa que en
    install_pacman_blendos, donde se copian los binarios reales y se
    escriben envoltorios nuevos). Se reescribe la ruta en cada guion.
    """
    ruta_real = os.path.join(prefijo, "lib", "7zip")
    for nombre in ("7z", "7za", "7zr", "p7zip"):
        ruta = os.path.join(prefijo, "bin", nombre)
        if not os.path.isfile(ruta):
            continue
        try:
            with open(ruta, "r", errors="ignore") as fichero:
                contenido = fichero.read()
        except OSError:
            continue
        if "/usr/lib/7zip/" not in contenido:
            continue
        nuevo = contenido.replace("/usr/lib/7zip/", ruta_real + "/")
        with open(ruta, "w") as fichero:
            fichero.write(nuevo)
        print("  reescrito envoltorio %s" % ruta)


def reescribe_scripts_enlazador(prefijo):
    """Reescribe las rutas absolutas de los scripts .so de libc6-dev.

    Parámetros: prefijo (str).
    Devuelve: None. Los .so de libc6-dev son scripts del enlazador con
    rutas /usr/lib/x86_64-linux-gnu/...; las que solo existen en el
    prefijo (p. ej. libc_nonshared.a) se reescriben a su ruta en el
    prefijo, o el enlazador no las encuentra (misma trampa que en
    install_apt_endless).
    """
    ruta_lib = os.path.join(prefijo, "lib", "x86_64-linux-gnu")
    if not os.path.isdir(ruta_lib):
        return
    for nombre in os.listdir(ruta_lib):
        if not nombre.endswith(".so"):
            continue
        ruta = os.path.join(ruta_lib, nombre)
        if os.path.islink(ruta):
            continue
        try:
            with open(ruta, "r", errors="ignore") as fichero:
                contenido = fichero.read()
        except OSError:
            continue
        if "GROUP" not in contenido:
            continue
        nuevo = contenido
        for ref in set(part for part in contenido.split()
                       if part.startswith("/usr/lib/x86_64-linux-gnu/")):
            base = ref.rsplit("/", 1)[-1]
            if (not os.path.exists(ref)
                    and os.path.exists(os.path.join(ruta_lib, base))):
                nuevo = nuevo.replace(
                    ref, os.path.join(ruta_lib, base))
        if nuevo != contenido:
            with open(ruta, "w") as fichero:
                fichero.write(nuevo)
            print("  reescrito %s" % ruta)


def escribe_env(prefijo, ruta_env):
    """Escribe el archivo de entorno del prefijo (deps-env.sh).

    Parámetros: prefijo (str), ruta_env (str).
    Devuelve: None. PATH y LD_LIBRARY_PATH para los binarios y las
    bibliotecas extraídas; C_INCLUDE_PATH/CPLUS_INCLUDE_PATH y
    LIBRARY_PATH para que gcc encuentre las cabeceras y las bibliotecas
    del prefijo (gcc NO busca <prefijo>/include por defecto: su ruta de
    cabeceras del sistema es /usr/include, que aquí no se puede tocar).
    """
    lib = os.path.join(prefijo, "lib", "x86_64-linux-gnu")
    contenido = (
        "# Generado por vanillaos-fetch-deps.py: entorno del prefijo de\n"
        "# dependencias extraídas sin root (Vanilla OS 3). Lo carga\n"
        "# suite/run.sh si existe; install_apt_vanillaos lo usa para\n"
        "# compilar fio.\n"
        "export DISTRORL_DEPS=\"%s\"\n"
        "export PATH=\"%s/bin:$PATH\"\n"
        "export LD_LIBRARY_PATH=\"%s:%s${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\n"
        "export C_INCLUDE_PATH=\"%s/include${C_INCLUDE_PATH:+:$C_INCLUDE_PATH}\"\n"
        "export CPLUS_INCLUDE_PATH=\"%s/include${CPLUS_INCLUDE_PATH:+:$CPLUS_INCLUDE_PATH}\"\n"
        "export LIBRARY_PATH=\"%s:%s${LIBRARY_PATH:+:$LIBRARY_PATH}\"\n"
        % (prefijo, prefijo, lib, os.path.join(prefijo, "lib"),
           prefijo, prefijo, lib, os.path.join(prefijo, "lib")))
    with open(ruta_env, "w") as fichero:
        fichero.write(contenido)
    print("  entorno en %s" % ruta_env)


def verifica(prefijo):
    """Comprueba que gcc compila+enlaza y que make y 7z funcionan.

    Parámetros: prefijo (str).
    Devuelve: True si las tres comprobaciones pasan, False si alguna
    falla. Ni «gcc --version» ni «command -v» bastan: el primero funciona
    aunque falte cc1 y el segundo aunque el enlazador no encuentre
    libc_nonshared.a (misma prueba que en endless/nitrux).
    """
    entorno = dict(os.environ)
    entorno["PATH"] = os.path.join(prefijo, "bin") + ":" + entorno["PATH"]
    lib = os.path.join(prefijo, "lib", "x86_64-linux-gnu")
    entorno["LD_LIBRARY_PATH"] = lib + ":" + os.path.join(prefijo, "lib")
    entorno["C_INCLUDE_PATH"] = os.path.join(prefijo, "include")
    entorno["LIBRARY_PATH"] = lib + ":" + os.path.join(prefijo, "lib")
    ok = True
    # Compilar+enlazar un programa trivial de verdad.
    prueba = subprocess.run(
        "echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check",
        shell=True, env=entorno, capture_output=True)
    print("  gcc compila+enlaza: %s" % ("OK" if prueba.returncode == 0
                                        else "FALLO"))
    ok = ok and prueba.returncode == 0
    for herramienta, args in (("make", ["--version"]),
                              ("7z", ["i"])):
        prueba = subprocess.run([os.path.join(prefijo, "bin", herramienta)]
                                + args, env=entorno, capture_output=True)
        print("  %s: %s" % (herramienta,
                            "OK" if prueba.returncode == 0 else "FALLO"))
        ok = ok and prueba.returncode == 0
    return ok


def main():
    """Punto de entrada: resuelve, descarga, extrae y verifica."""
    parser = argparse.ArgumentParser(
        description="Extrae .deb de Debian Sid a un prefijo de usuario.")
    parser.add_argument("--prefijo", default=os.path.expanduser(
        "~/distrorl/deps"), help="prefijo de extracción")
    parser.add_argument("--cache", default=os.path.expanduser(
        "~/.cache/distrorl-debs"),
        help="caché de Packages.gz y .deb")
    args = parser.parse_args()
    prefijo = os.path.abspath(args.prefijo)
    cache = os.path.abspath(args.cache)
    os.makedirs(cache, exist_ok=True)
    os.makedirs(prefijo, exist_ok=True)
    ruta_env = os.path.join(os.path.dirname(prefijo), "deps-env.sh")
    # Idempotencia: si el prefijo ya funciona, no se descarga nada.
    if os.path.exists(ruta_env) and verifica(prefijo):
        print("vanillaos: el prefijo %s ya funciona; sin descargar" % prefijo)
        return 0
    # Índice: se reutiliza si tiene menos de 1 día (la descarga es lenta).
    ruta_indice = os.path.join(cache, "Packages.gz")
    if not os.path.exists(ruta_indice):
        descarga(INDICE_URL, ruta_indice)
    elif os.path.getmtime(ruta_indice) < time.time() - 86400:
        print("  índice con más de 1 día; se descarga de nuevo")
        descarga(INDICE_URL, ruta_indice)
    else:
        print("  índice en caché: %s" % ruta_indice)
    indice, proporciona = lee_indice(ruta_indice)
    print("  índice: %d paquetes" % len(indice))
    cierre = resuelve(PAQUETES_RAIZ, indice, proporciona)
    print("  cierre: %d paquetes" % len(cierre))
    for paquete in cierre:
        print("    %s %s" % (paquete["Package"], paquete["Version"]))
    # Descarga los .deb (con verificación sha256 del índice).
    for paquete in cierre:
        nombre = paquete["Package"]
        ruta_deb = os.path.join(
            cache, os.path.basename(paquete["Filename"]))
        if (os.path.exists(ruta_deb)
                and hashlib.sha256(open(ruta_deb, "rb").read()).hexdigest()
                == paquete.get("SHA256", "")):
            print("  en caché: %s" % nombre)
            continue
        descarga(BASE + "/" + paquete["Filename"], ruta_deb)
        if paquete.get("SHA256"):
            suma = hashlib.sha256(open(ruta_deb, "rb").read()).hexdigest()
            if suma != paquete["SHA256"]:
                print("  ERROR: sha256 de %s no coincide" % nombre)
                return 1
    # Extrae (salvo los paquetes de SIN_EXTRAER, que ya trae la base).
    for paquete in cierre:
        nombre = paquete["Package"]
        if nombre in SIN_EXTRAER:
            print("  sin extraer (ya en la base): %s" % nombre)
            continue
        ruta_deb = os.path.join(
            cache, os.path.basename(paquete["Filename"]))
        print("  extrayendo %s" % nombre)
        extrae_deb(ruta_deb, prefijo)
    reescribe_scripts_enlazador(prefijo)
    arregla_envoltorios_7zip(prefijo)
    escribe_env(prefijo, ruta_env)
    if not verifica(prefijo):
        print("ERROR: la verificación del prefijo falló")
        return 1
    print("vanillaos: prefijo listo en %s" % prefijo)
    return 0


if __name__ == "__main__":
    sys.exit(main())
