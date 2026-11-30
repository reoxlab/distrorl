#!/usr/bin/env python3
"""DistroRL parse_7z.py: extrae MIPS de la salida de `7z b`.
Lee stdin, imprime JSON {"compress_mips":..,"decompress_mips":..,"mips":..}
donde mips = media de compresion y descompresion.
Columna que se usa: Rating (MIPS), NO R/U. Formato de `7z b` (p7zip 16.02):
  Avr:  <speed> <usage> <R/U> <Rating> | <speed> <usage> <R/U> <Rating>
  Tot:  <usage> <R/U> <Rating>        (sin columna de velocidad)
Se prefiere Avr; si no hay Avr, se usa Tot. Si no se encuentra nada, sale 3."""
import json, re, sys

text = sys.stdin.read()
mips = None
for label, rating_idx in (("Avr:", 3), ("Tot:", 2)):
    for line in text.splitlines():
        if label in line:
            parts = line.split("|")
            if label == "Tot:":
                # Tot solo cubre compresion; no hay lado de descompresion.
                nums = re.findall(r"\d+", parts[0].replace(label, ""))
                if len(nums) >= 3:
                    comp = int(nums[rating_idx])
                    mips = {"compress_mips": comp, "decompress_mips": None,
                            "mips": float(comp), "line": "Tot"}
                break
            if len(parts) != 2:
                continue
            nums_l = re.findall(r"\d+", parts[0].replace(label, ""))
            nums_r = re.findall(r"\d+", parts[1])
            if len(nums_l) >= 4 and len(nums_r) >= 4:
                comp = int(nums_l[rating_idx])
                decomp = int(nums_r[rating_idx])
                mips = {"compress_mips": comp, "decompress_mips": decomp,
                        "mips": (comp + decomp) / 2.0, "line": "Avr"}
                break
    if mips:
        break
if not mips:
    print("no se encontro linea Avr/Tot con MIPS en la salida de 7z", file=sys.stderr)
    sys.exit(3)
print(json.dumps(mips))
