#!/usr/bin/env python3
"""DistroRL: cambia temporalmente una VM a direct kernel boot (para instalar
con preseed/kickstart/autoinstall) y restaura el XML original despues.
Uso: kernel-boot.py <vm> <kernel> <initrd> "<cmdline>"
     kernel-boot.py <vm> --restore
El XML original se guarda en /home/rixuko/distrorl-backup/<vm>.xml
(la primera vez)."""
import os
import subprocess
import sys
import xml.etree.ElementTree as ET

# Directorio donde se guarda el XML original de cada VM (la primera vez
# que se activa el arranque directo; despues ya no se sobrescribe).
BACKUP_DIR = "/home/rixuko/distrorl-backup"


def ruta_backup(vm):
    """Devuelve la ruta del fichero de respaldo del XML original de una VM.

    Parametros: vm (str): nombre de la VM en libvirt.
    Devuelve: str con la ruta absoluta del fichero de respaldo.
    """
    return os.path.join(BACKUP_DIR, f"{vm}.xml")


def leer_xml_actual(vm):
    """Lee el XML actual de una VM con `virsh dumpxml` y lo parsea.

    Parametros: vm (str): nombre de la VM en libvirt.
    Devuelve: xml.etree.ElementTree.Element raiz del dominio.
    """
    xml = subprocess.check_output(["virsh", "dumpxml", vm], text=True)
    return ET.fromstring(xml), xml


def guardar_backup_si_falta(vm, xml_texto):
    """Guarda el XML original de la VM como respaldo, solo si aun no existe.

    Parametros: vm (str): nombre de la VM; xml_texto (str): XML original
        tal como lo devuelve `virsh dumpxml`.
    Devuelve: None. Si el respaldo ya existe no lo toca, para que
        --restore devuelva siempre el XML previo al primer kernel boot
        y no un XML ya modificado.
    """
    backup = ruta_backup(vm)
    if not os.path.exists(backup):
        os.makedirs(BACKUP_DIR, exist_ok=True)
        with open(backup, "w") as f:
            f.write(xml_texto)
        print(f"{vm}: XML original guardado en {backup}")
    else:
        print(f"{vm}: respaldo ya existente en {backup}, no se sobrescribe")


def activar_kernel_boot(vm, kernel, initrd, cmdline):
    """Activa el arranque directo por kernel/initrd en una VM apagada.

    Parametros: vm (str): nombre de la VM; kernel (str): ruta del kernel
        en el host; initrd (str): ruta del initrd en el host;
        cmdline (str): linea de comandos del kernel.
    Devuelve: None. Guarda antes el respaldo del XML original (si falta)
        y redefine la VM con <kernel>, <initrd> y <cmdline> en <os>.
    Supuesto: la VM esta apagada; el CD de la ISO sigue adjunto como
        fuente de instalacion.
    """
    root, xml_texto = leer_xml_actual(vm)
    guardar_backup_si_falta(vm, xml_texto)
    os_el = root.find("os")
    for tag in ("kernel", "initrd", "cmdline"):
        old = os_el.find(tag)
        if old is not None:
            os_el.remove(old)
    for tag, val in (("kernel", kernel), ("initrd", initrd), ("cmdline", cmdline)):
        el = ET.SubElement(os_el, tag)
        el.text = val
    ET.indent(root)
    tmp = f"/tmp/{vm}-kernelboot.xml"
    with open(tmp, "w") as f:
        f.write(ET.tostring(root, encoding="unicode"))
    subprocess.run(["virsh", "define", tmp], check=True)
    print(f"{vm}: direct kernel boot activado")
    print(f"  kernel={kernel}")
    print(f"  initrd={initrd}")
    print(f"  cmdline={cmdline}")


def restaurar_xml(vm):
    """Restaura el XML original de una VM desde su respaldo y la redefine.

    Parametros: vm (str): nombre de la VM.
    Devuelve: None; aborta si no existe el respaldo.
    """
    backup = ruta_backup(vm)
    if not os.path.exists(backup):
        raise SystemExit(f"{vm}: no hay respaldo en {backup}; nada que restaurar")
    subprocess.run(["virsh", "define", backup], check=True)
    print(f"{vm}: XML original restaurado desde {backup}")


def main(argv):
    """Punto de entrada: activa el kernel boot o restaura segun los args.

    Parametros: argv (list[str]): argumentos tras el nombre del script.
    Devuelve: codigo de salida 0 si todo fue bien, 2 si el uso es invalido.
    """
    if len(argv) < 1:
        print("uso: kernel-boot.py <vm> <kernel> <initrd> \"<cmdline>\"")
        print("     kernel-boot.py <vm> --restore")
        return 2
    vm = argv[0]
    if len(argv) > 1 and argv[1] == "--restore":
        restaurar_xml(vm)
        return 0
    if len(argv) != 4:
        print("uso: kernel-boot.py <vm> <kernel> <initrd> \"<cmdline>\"")
        print("     kernel-boot.py <vm> --restore")
        return 2
    activar_kernel_boot(vm, argv[1], argv[2], argv[3])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
