#!/usr/bin/env python3
"""DistroRL: genera las definiciones libvirt de HAL a partir de los XML de
referencia de Magi (copias en /home/rixuko/distrorl-backup/magi-ref/).

Replica la definicion de Magi EXACTAMENTE salvo estos cambios, todos
documentados en docs/instalacion-hal.md:
  - UUID nuevo (uuid4): cada host debe tener UUIDs distintos.
  - CDROM: la ruta de la ISO pasa a la copia verificada en HAL.
  - Se eliminan kernel/initrd/cmdline si la referencia los trae (caso
    debian-13.xml, capturado a mitad de instalacion en Magi); para Debian
    se usa el XML original previo (debian-13-original.xml).
  - Todo lo demas se conserva tal cual: 4 vCPU host-passthrough, 8 GiB,
    disco virtio qcow2 40 GiB, red virtio NAT, video virtio, UEFI/OVMF,
    tipo de maquina (pc-i440fx-resolute o pc-q35-10.2 segun la VM) y la
    MAC de Magi (las NAT de Magi y HAL son redes distintas, no hay
    conflicto; conservar la MAC mantiene la trazabilidad 1:1).

Uso:
    hal-define.py <vm> [<vm> ...] [--define]
    hal-define.py all [--define]
Sin --define solo escribe el XML adaptado en
/home/rixuko/distrorl-backup/hal/<vm>.xml; con --define ademas ejecuta
`virsh define` (la VM debe no existir aun en HAL).

Reutilizable para el resto del catalogo (82 distros): basta anadir la
entrada ISO_HAL y el XML de referencia de la distro.
"""
import subprocess
import sys
import uuid
import xml.etree.ElementTree as ET
from pathlib import Path

# Rutas de las ISOs en HAL, verificadas por sha256 contra Skynet.
# openSUSE vive en /var/lib/libvirt/images/ (ahi estaba ya y su hash
# coincide con el .sha256 de Skynet); el resto en /home/rixuko/isos/.
ISO_HAL = {
    "ubuntu-26.04": "/home/rixuko/isos/ubuntu-26.04.1-desktop-amd64.iso",
    "fedora-45": "/home/rixuko/isos/Fedora-Everything-netinst-x86_64-45-1.4.iso",
    "debian-13": "/home/rixuko/isos/debian-13.7.0-amd64-netinst.iso",
    "manjaro-26": "/home/rixuko/isos/manjaro-gnome-26.1.0-260812-linux71.iso",
    "arch-linux": "/home/rixuko/isos/archlinux-2026.11.01-x86_64.iso",
    "opensuse-tumbleweed": "/var/lib/libvirt/images/openSUSE-Tumbleweed-DVD-x86_64-Snapshot20261124-Media.iso",
}

# VMs cuyo instalador no ve un CDROM IDE: el kernel de Ubuntu 26.04 ya no
# trae ata_piix en el initrd, asi que casper no encuentra el medio vivo
# (el CD ni aparece en /dev). Para esas VMs el CDROM pasa a SATA con un
# controlador AHCI anadido (ahci.ko si esta en el initrd); el tipo de
# maquina y todo lo demas se conservan. Anadir aqui otras distros si les
# pasa lo mismo (fedora-45 se sumo tras el mismo fallo (Plymouth sin red).
CDROM_SATA = {"ubuntu-26.04", "fedora-45"}

# Directorio con los dumpxml de Magi y salida de los XML adaptados.
REF_DIR = Path("/home/rixuko/distrorl-backup/magi-ref")
OUT_DIR = Path("/home/rixuko/distrorl-backup/hal")


def xml_de_referencia(vm):
    """Devuelve la ruta del XML de referencia de Magi para una VM.

    Parametros: vm (str): nombre de la VM (p. ej. debian-13).
    Devuelve: Path del XML de referencia.
    Lo no obvio: Debian usa el XML original previo a su instalacion en
    Magi (debian-13-original.xml), no el dumpxml actual, que trae el
    cmdline del preseed porque la instalacion quedo a medias en Magi.
    """
    if vm == "debian-13":
        return REF_DIR / "debian-13-original.xml"
    return REF_DIR / f"{vm}.xml"


def adaptar_xml(vm):
    """Adapta el XML de referencia de Magi a HAL y devuelve la raiz XML.

    Parametros: vm (str): nombre de la VM.
    Devuelve: xml.etree.ElementTree.Element raiz del dominio adaptado.
    Cambios: UUID nuevo; CDROM apunta a la ISO en HAL; se quitan
    kernel/initrd/cmdline residuales de un arranque directo previo.
    Supuesto: el disco qcow2 vive en la misma ruta en ambos hosts
    (/var/lib/libvirt/images/<vm>.qcow2), asi que no se toca.
    """
    ref = xml_de_referencia(vm)
    if not ref.exists():
        raise SystemExit(f"sin XML de referencia: {ref}")
    root = ET.parse(ref).getroot()
    uuid_el = root.find("uuid")
    if uuid_el is not None:
        uuid_el.text = str(uuid.uuid4())
    os_el = root.find("os")
    for tag in ("kernel", "initrd", "cmdline"):
        old = os_el.find(tag)
        if old is not None:
            os_el.remove(old)
    iso = ISO_HAL[vm]
    if not Path(iso).exists():
        raise SystemExit(f"ISO no encontrada en HAL: {iso}")
    for disk in root.iter("disk"):
        if disk.get("device") == "cdrom":
            source = disk.find("source")
            if source is None:
                source = ET.SubElement(disk, "source")
            source.set("file", iso)
            if vm in CDROM_SATA:
                pasar_cdrom_a_sata(root, disk)
    return root


def pasar_cdrom_a_sata(root, disk):
    """Pasa el CDROM de una VM de bus IDE a bus SATA (controlador AHCI).

    Parametros: root: raiz XML del dominio; disk: elemento <disk> del CDROM.
    Devuelve: None. Cambia el target a dev sda/bus sata con direccion de
    unidad en el controlador SATA 0, y anade el controlador SATA si la
    definicion aun no tiene uno (libvirt le asigna la direccion PCI).
    Lo no obvio: en i440fx no hay SATA nativo; el controlador AHCI se
    anade como dispositivo PCI y QEMU lo acepta. Solo cambia el bus del
    CDROM: el disco de instalacion sigue siendo virtio y el resto de la
    definicion no se toca.
    """
    target = disk.find("target")
    target.set("dev", "sda")
    target.set("bus", "sata")
    address = disk.find("address")
    if address is not None:
        disk.remove(address)
    address = ET.SubElement(disk, "address")
    address.set("type", "drive")
    address.set("controller", "0")
    address.set("bus", "0")
    address.set("target", "0")
    address.set("unit", "0")
    devices = root.find("devices")
    for ctrl in devices.findall("controller"):
        if ctrl.get("type") == "sata":
            return
    sata = ET.SubElement(devices, "controller")
    sata.set("type", "sata")
    sata.set("index", "0")


def escribir_xml(vm, root):
    """Escribe el XML adaptado de una VM en el directorio de salida.

    Parametros: vm (str): nombre de la VM; root: raiz XML adaptada.
    Devuelve: Path del fichero escrito.
    """
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out = OUT_DIR / f"{vm}.xml"
    ET.indent(root)
    out.write_text(ET.tostring(root, encoding="unicode") + "\n")
    return out


def definir_vm(vm, xml_path):
    """Define una VM en libvirt de HAL a partir de su XML adaptado.

    Parametros: vm (str): nombre de la VM; xml_path (Path): XML a definir.
    Devuelve: None; aborta si `virsh define` falla.
    """
    subprocess.run(["virsh", "define", str(xml_path)], check=True)
    print(f"{vm}: definida en HAL")


def main(argv):
    """Punto de entrada: adapta (y opcionalmente define) las VMs pedidas.

    Parametros: argv (list[str]): nombres de VM o all, mas --define.
    Devuelve: codigo de salida 0 si todo fue bien, 2 si el uso es invalido.
    """
    definir = "--define" in argv
    vms = [a for a in argv if a != "--define"]
    if not vms:
        print("uso: hal-define.py <vm> [<vm> ...] [--define] | hal-define.py all [--define]")
        return 2
    if vms == ["all"]:
        vms = sorted(ISO_HAL)
    for vm in vms:
        if vm not in ISO_HAL:
            raise SystemExit(f"VM desconocida (falta en ISO_HAL): {vm}")
        out = escribir_xml(vm, adaptar_xml(vm))
        print(f"{vm}: XML HAL en {out}")
        if definir:
            definir_vm(vm, out)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
