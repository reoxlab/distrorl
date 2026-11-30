#!/usr/bin/env python3
"""DistroRL: teclea una cadena en la consola grafica de una VM (virsh send-key).

Uso: type-in-guest.py <vm> "<texto>" [--enter]
Sirve para interactuar con instaladores graficos (p. ej. abrir un
terminal con Ctrl+Alt+T y lanzar comandos) cuando no hay SSH al guest.
Cada caracter se envia como una pulsacion; los caracteres con mayuscula
o simbolos se envian con Shift. Con --enter se pulsa Enter al final.
"""
import subprocess
import sys
import time

# Mapa de caracteres a nombres de tecla evdev (virsh send-key).
# Los valores son tuplas (tecla, con_shift). Las comillas se ponen con
# chr() para que este fichero no contenga comillas simples.
MAPA = {}
for _c in "abcdefghijklmnopqrstuvwxyz":
    MAPA[_c] = ("KEY_" + _c.upper(), False)
    MAPA[_c.upper()] = ("KEY_" + _c.upper(), True)
for _c in "0123456789":
    MAPA[_c] = ("KEY_" + _c, False)
MAPA.update({
    " ": ("KEY_SPACE", False),
    ".": ("KEY_DOT", False),
    ",": ("KEY_COMMA", False),
    "-": ("KEY_MINUS", False),
    "_": ("KEY_MINUS", True),
    "/": ("KEY_SLASH", False),
    ":": ("KEY_SEMICOLON", True),
    ";": ("KEY_SEMICOLON", False),
    "=": ("KEY_EQUAL", False),
    "+": ("KEY_EQUAL", True),
    "*": ("KEY_8", True),
    "?": ("KEY_SLASH", True),
    "|": ("KEY_BACKSLASH", True),
    "\\": ("KEY_BACKSLASH", False),
    chr(39): ("KEY_APOSTROPHE", False),
    chr(34): ("KEY_APOSTROPHE", True),
    "(": ("KEY_9", True),
    ")": ("KEY_0", True),
    "[": ("KEY_LEFTBRACE", False),
    "]": ("KEY_RIGHTBRACE", False),
    "{": ("KEY_LEFTBRACE", True),
    "}": ("KEY_RIGHTBRACE", True),
    "<": ("KEY_COMMA", True),
    ">": ("KEY_DOT", True),
    "!": ("KEY_1", True),
    "@": ("KEY_2", True),
    "#": ("KEY_3", True),
    "$": ("KEY_4", True),
    "%": ("KEY_5", True),
    "^": ("KEY_6", True),
    "&": ("KEY_7", True),
    "~": ("KEY_GRAVE", True),
    "`": ("KEY_GRAVE", False),
})


def pulsar(vm, tecla, con_shift=False):
    """Pulsa una tecla (con Shift opcional) en la consola de la VM.

    Parametros: vm (str): nombre de la VM; tecla (str): nombre evdev
        (p. ej. KEY_ENTER); con_shift (bool): mantener Shift pulsado.
    Devuelve: None.
    """
    args = ["virsh", "send-key", vm]
    if con_shift:
        args.append("KEY_LEFTSHIFT")
    args.append(tecla)
    subprocess.run(args, check=True, stdout=subprocess.DEVNULL)


def teclear(vm, texto, enter=False):
    """Teclea un texto en la consola grafica de una VM.

    Parametros: vm (str): nombre de la VM; texto (str): texto a teclear;
        enter (bool): pulsar Enter al final.
    Devuelve: None. Los caracteres sin mapa se omiten con un aviso.
    """
    for ch in texto:
        if ch == "\n":
            pulsar(vm, "KEY_ENTER")
            time.sleep(0.15)
            continue
        if ch not in MAPA:
            print("aviso: caracter sin mapa, se omite: " + repr(ch), file=sys.stderr)
            continue
        tecla, shift = MAPA[ch]
        pulsar(vm, tecla, shift)
        time.sleep(0.05)
    if enter:
        pulsar(vm, "KEY_ENTER")


def main(argv):
    """Punto de entrada: teclea el texto dado en la VM indicada.

    Parametros: argv (list[str]): [<vm>, <texto>, --enter?].
    Devuelve: codigo de salida 0 si todo fue bien, 2 si el uso es invalido.
    """
    if len(argv) < 2:
        print("uso: type-in-guest.py <vm> \"<texto>\" [--enter]")
        return 2
    teclear(argv[0], argv[1], "--enter" in argv[2:])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
