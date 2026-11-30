#!/usr/bin/env python3
"""DistroRL: cambia temporalmente una VM a direct kernel boot (para instalar
con preseed/kickstart/autoinstall) y restaura el XML original despues.
Uso: kernel-boot.py <vm> <kernel> <initrd> "<cmdline>"
     kernel-boot.py <vm> --restore
El XML original se guarda en /home/rixuko/distrorl-backup/<vm>.xml
(la primera vez)."""
import sys, xml.etree.ElementTree as ET, subprocess

vm = sys.argv[1]
backup = f"/home/rixuko/distrorl-backup/{vm}.xml"
if len(sys.argv) > 2 and sys.argv[2] == "--restore":
    subprocess.run(["virsh", "define", backup], check=True)
    print(f"{vm}: XML original restaurado desde {backup}")
    sys.exit(0)
kernel, initrd, cmdline = sys.argv[2], sys.argv[3], sys.argv[4]
xml = subprocess.check_output(["virsh", "dumpxml", vm], text=True)
root = ET.fromstring(xml)
os_el = root.find("os")
for tag in ("kernel", "initrd", "cmdline"):
    old = os_el.find(tag)
    if old is not None:
        os_el.remove(old)
for tag, val in (("kernel", kernel), ("initrd", initrd), ("cmdline", cmdline)):
    el = ET.SubElement(os_el, tag)
    el.text = val
ET.indent(root)
open(f"/tmp/{vm}-kernelboot.xml", "w").write(ET.tostring(root, encoding="unicode"))
subprocess.run(["virsh", "define", f"/tmp/{vm}-kernelboot.xml"], check=True)
print(f"{vm}: direct kernel boot activado")
print(f"  kernel={kernel}")
print(f"  initrd={initrd}")
print(f"  cmdline={cmdline}")
