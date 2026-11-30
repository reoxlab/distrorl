#!/usr/bin/env python3
"""DistroRL parse_7z.py: extrae MIPS de la salida de `7z b`.
Lee stdin, imprime JSON {"compress_mips":..,"decompress_mips":..,"mips":..}
donde mips = media de compresion y descompresion (linea Avr; si no hay Avr,
usa Tot). Si no se encuentra nada, sale con codigo 3."""
import json, re, sys

text = sys.stdin.read()
mips = None
for label in ("Avr:", "Tot:"):
    for line in text.splitlines():
        if label in line:
            parts = line.split("|")
            if len(parts) != 2:
                continue
            nums_l = re.findall(r"\d+", parts[0].replace(label, ""))
            nums_r = re.findall(r"\d+", parts[1])
            # columnas: Usage %, R/U MIPS, Rating MIPS (por lado)
            if len(nums_l) >= 3 and len(nums_r) >= 3:
                comp = int(nums_l[2])
                decomp = int(nums_r[2])
                mips = {"compress_mips": comp, "decompress_mips": decomp,
                        "mips": (comp + decomp) / 2.0, "line": label[:-1]}
                break
    if mips:
        break
if not mips:
    print("no se encontro linea Avr/Tot con MIPS en la salida de 7z", file=sys.stderr)
    sys.exit(3)
print(json.dumps(mips))
