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
CDROM_SATA = {"ubuntu-26.04", "fedora-45",
              "edubuntu", "kubuntu", "lubuntu", "ubuntubudgie",
              "ubuntucinnamon", "ubuntukylin", "ubuntumate",
              "ubuntustudio", "ubuntuunity", "xubuntu"}

# Directorio con los dumpxml de Magi y salida de los XML adaptados.
REF_DIR = Path("/home/rixuko/distrorl-backup/magi-ref")
OUT_DIR = Path("/home/rixuko/distrorl-backup/hal")

# Sabores de Ubuntu del lote 1 de la campana (2026-11-30): VM -> ISO en HAL.
# Todas se instalan con autoinstall Subiquity como ubuntu-26.04 y llevan el
# CDROM en SATA (los kernels no traen ata_piix). Sin XML de referencia propio
# en Magi: se usa la plantilla ubuntu-26.04.xml (ver adaptar_sabor()).
DIR_ISOS = Path("/home/rixuko/isos")
SABORES_UBUNTU = {
    "edubuntu": "edubuntu-26.10-desktop-amd64.iso",
    "kubuntu": "kubuntu-26.04.1-desktop-amd64.iso",
    "lubuntu": "lubuntu-26.04.1-desktop-amd64.iso",
    "ubuntubudgie": "ubuntu-budgie-26.04.1-desktop-amd64.iso",
    "ubuntucinnamon": "ubuntucinnamon-26.04.1-desktop-amd64.iso",
    "ubuntukylin": "ubuntukylin-26.10-desktop-amd64.iso",
    "ubuntumate": "ubuntu-mate-26.10-desktop-amd64.iso",
    "ubuntustudio": "ubuntustudio-26.04.1-desktop-amd64.iso",
    "ubuntuunity": "ubuntu-unity-26.04-desktop-amd64.iso",
    "xubuntu": "xubuntu-26.04.1-desktop-amd64.iso",
}
# Plantilla de referencia para los sabores (definicion de ubuntu-26.04 en Magi).
PLANTILLA_SABOR = "ubuntu-26.04"

# Lote 2 de la campana (2026-12-01): 12 distros de la familia Debian.
# VM -> ISO en HAL (en DIR_ISOS, salvo spirallinux, cuya ISO ya estaba en
# /var/lib/libvirt/images/ y se verifica por sha256 contra Skynet).
# Todas se instalan desde el live con su propio instalador (Calamares,
# Ubiquity, MX, antiX, Q4OS, refracta, debian-installer) y llevan el CDROM
# en SATA, como los sabores de Ubuntu del lote 1. Se usa la misma plantilla
# (ubuntu-26.04, pc-i440fx-resolute) para que el hardware virtual sea
# identico al del lote 1; el disco es el DISCO_TRABAJO compartido.
LOTES_2 = {
    "antix": "antiX-26.1_x64-full.iso",
    "bodhi": "bodhi-7.0.0-64.iso",
    "bunsenlabs": "carbon-1-260211-amd64.hybrid.iso",
    "devuan": "devuan_excalibur_6.1.1_amd64_desktop-live.iso",
    "linuxlite": "linux-lite-8.2-64bit.iso",
    "lmde": "lmde-7-cinnamon-64bit.iso",
    "mxlinux": "MX-25.3_Xfce_x64.iso",
    "pureos": "pureos-11-gnome-live-20260612_amd64.iso",
    "q4os": "q4os-6.11-x64.r1.iso",
    "sparky": "sparkylinux-8.4-x86_64-xfce.iso",
    "spirallinux": "/var/lib/libvirt/images/SpiralLinux_XFCE_12.231120_x86-64.iso",
    "trisquel": "trisquel_12.0_amd64.iso",
}
# Lote 2 (familia Debian): mismo motivo que los sabores de Ubuntu.
CDROM_SATA |= set(LOTES_2)

# Lote 3 de la campana (2026-12-01): 10 derivadas Debian/Ubuntu.
# VM -> ISO en HAL (en DIR_ISOS). Misma plantilla y mismo disco de
# trabajo compartido que el Lote 2; se van anadiendo segun se miden.
LOTES_3 = {
    "emmabuntus": "emmabuntus-de6-full-amd64-13.7-1.03.iso",
    "peppermint": "peppermint_debian-amd64.iso",
    "primtux": "PrimTux9-M22.3-64bit-2026-02-27.iso",
    "voyager": "Voyager-26.04.1-lts-amd64.iso",
    "linuxmint": "linuxmint-22.3-cinnamon-64bit.iso",
    "popos": "pop-os_24.04_amd64_generic_28.iso",
    "zorinos": "Zorin-OS-18.1-Core-64-bit.iso",
    "elementaryos": "elementaryos-8.1-stable-amd64.20260219.iso",
    "kdeneon": "neon-user-desk-20261025-1825.iso",
    "tuxedos": "TUXEDO-OS-202610191505.iso",
}
CDROM_SATA |= set(LOTES_3)

# Lote 4 de la campana (2026-12-02): 9 distros de la familia Fedora/RHEL.
# VM -> ISO. A diferencia de los lotes 2 y 3, cada ISO vive en la carpeta
# de trabajo de su distro en /home/rixuko/distros/<distro>/ (ahi quedan
# tambien los helpers type*.py/click*.sh de cada instalacion), por eso las
# rutas son absolutas (adaptar_sabor las acepta, como hizo con spirallinux
# en el lote 2). Nombres de ISO verificados en Skynet el 2026-12-02
# (/mnt/hdd1/distros/<distro>/); solo nobara esta ya en HAL, el resto lo
# trae cada trabajador por LAN antes de medir. Misma plantilla y mismo
# disco de trabajo compartido que los lotes 2 y 3.
LOTES_4 = {
    "nobara": "/home/rixuko/distros/nobara/Nobara-44-Official-2026-10-13.iso",
    "ultramarine": "/home/rixuko/distros/ultramarine/ultramarine-budgie-44-live-anaconda-x86_64.iso",
    "almalinux": "/home/rixuko/distros/almalinux/AlmaLinux-10.3-x86_64-dvd.iso",
    "rockylinux": "/home/rixuko/distros/rockylinux/Rocky-10.3-x86_64-dvd1.iso",
    "centosstream": "/home/rixuko/distros/centosstream/CentOS-Stream-10-20261124.0-x86_64-dvd1.iso",
    "openmandriva": "/home/rixuko/distros/openmandriva/openmandriva-6.0-plasma6-x11.x86_64.iso",
    "mageia": "/home/rixuko/distros/mageia/Mageia-10-x86_64.iso",
    "pclinuxos": "/home/rixuko/distros/pclinuxos/pclinuxos64-kde-2026.11.iso",
    "opensuseleap": "/home/rixuko/distros/opensuseleap/Leap-16.1-offline-installer-x86_64.install.iso",
}
# Lote 4 (familia Fedora/RHEL): mismo motivo que los lotes 2 y 3; nobara
# usa Anaconda como fedora-45, que ya necesitaba el CDROM en SATA.
CDROM_SATA |= set(LOTES_4)

# Lote 5 de la campana (2026-12-03): 9 distros de la familia Arch.
# VM -> ISO. Como el Lote 4, cada ISO vive en la carpeta de trabajo de su
# distro en /home/rixuko/distros/<distro>/ (ahi quedan tambien los helpers
# shot.sh/key.sh/click.sh/type-es.py de cada instalacion), por eso las
# rutas son absolutas. Nombres de ISO verificados en Skynet el 2026-12-03
# (/mnt/hdd1/distros/<distro>/); cada trabajador trae su ISO por LAN antes
# de medir y la borra tras medir. Misma plantilla y mismo disco de trabajo
# compartido que los lotes 2, 3 y 4. Orden del lote: endeavouros,
# archcraft, cachyos, garuda, artix, rebornos, mabox, biglinux, blendos.
LOTES_5 = {
    "endeavouros": "/home/rixuko/distros/endeavouros/EndeavourOS_Titan-Nova-2026.08.15.iso",
    "archcraft": "/home/rixuko/distros/archcraft/archcraft-2026.08.01-x86_64.iso",
    "cachyos": "/home/rixuko/distros/cachyos/cachyos-desktop-linux-261122.iso",
    "garuda": "/home/rixuko/distros/garuda/garuda-dr460nized-linux-garuda-260819.iso",
    "artix": "/home/rixuko/distros/artix/artix-xfce-openrc-20261102-x86_64.iso",
    "rebornos": "/home/rixuko/distros/rebornos/rebornos_iso-2026.01.22-x86_64.iso",
    "mabox": "/home/rixuko/distros/mabox/mabox-linux-26.09-Istredd-260911-linux618.iso",
    "biglinux": "/home/rixuko/distros/biglinux/biglinux_2026-10-03_k612.iso",
    "blendos": "/home/rixuko/distros/blendos/blendOS-2026.10.01.iso",
}
# Lote 5 (familia Arch): kernels modernos sin ata_piix en el initrd, como
# los lotes 2, 3 y 4; el CDROM va en SATA.
CDROM_SATA |= set(LOTES_5)

# Lote 6 de la campana (2026-12-06): 9 distros de la familia Debian.
# VM -> ISO. Como el Lote 5, cada ISO vive en la carpeta de trabajo de su
# distro en /home/rixuko/distros/<distro>/ (ahi quedan tambien los helpers
# shot.sh/key.sh/click.sh/type-es.py de cada instalacion), por eso las
# rutas son absolutas. Nombres de ISO verificados en Skynet el 2026-12-06
# (/mnt/hdd1/distros/<distro>/); cada trabajador trae su ISO por LAN antes
# de medir y la borra tras medir. Misma plantilla y mismo disco de trabajo
# compartido que los lotes 2, 3, 4 y 5. Orden del lote: deepin,
# siduction, rhino, extix, anduinos, pikaos, endless, nitrux, vanillaos.
# pearos queda fuera: el pearOS actual (NiceC0re) es Arch-based.
LOTES_6 = {
    "deepin": "/home/rixuko/distros/deepin/deepin-desktop-community-25.3.0-amd64.iso",
    "siduction": "/home/rixuko/distros/siduction/siduction-2026.1.0-Big_Crime-kde-amd64-202610181233.iso",
    "rhino": "/home/rixuko/distros/rhino/Rhino-Linux-2026.1-amd64.iso",
    "extix": "/home/rixuko/distros/extix/extix-26.8-64bit-lxqt-refractasnapshot-2800mb-260811.iso",
    "anduinos": "/home/rixuko/distros/anduinos/AnduinOS-2.0.6-amd64.iso",
    "pikaos": "/home/rixuko/distros/pikaos/PikaOS-Nest-GNOME-4.0-amd64-v3-26.08.20-4.iso",
    "endless": "/home/rixuko/distros/endless/eos-eos6.0-amd64-amd64.261116-131459.base.iso",
    "nitrux": "/home/rixuko/distros/nitrux/nitrux-contemporary-cachy-mesa-5dbf2755-amd64.iso",
    "vanillaos": "/home/rixuko/distros/vanillaos/Vanilla-OS-3-stable-amd64.20261106.iso",
}
# Lote 6 (familia Debian): kernels modernos sin ata_piix en el initrd, como
# los lotes 2, 3, 4 y 5; el CDROM va en SATA.
CDROM_SATA |= set(LOTES_6)

# Lote 7 de la campana (2026-12-06): 9 distros independientes.
# VM -> ISO. Como los lotes 4, 5 y 6, cada ISO vive en la carpeta de
# trabajo de su distro en /home/rixuko/distros/<distro>/ (ahi quedan
# tambien los helpers de cada instalacion), por eso las rutas son
# absolutas. Nombres de ISO verificados en Skynet el 2026-12-06
# (/mnt/hdd1/distros/<distro>/); cada trabajador trae su ISO por LAN
# antes de medir y la borra tras medir. Misma plantilla y mismo disco
# de trabajo compartido que los lotes 2, 3, 4, 5 y 6. Orden del lote:
# gentoo, nixos, slackware, void, alpine, solus, chimera, bazzite,
# holoiso. Se van anadiendo segun se miden.
LOTES_7 = {
    "alpine": "/home/rixuko/distros/alpine/alpine-standard-3.24.4-x86_64.iso",
    "gentoo": "/home/rixuko/distros/gentoo/livegui-amd64-20260913T163055Z.iso",
    "nixos": "/home/rixuko/distros/nixos/nixos-25.11-graphical-x86_64-linux.iso",
    "slackware": "/home/rixuko/distros/slackware/slackware64-15.0-install-dvd.iso",
    "void": "/home/rixuko/distros/void/void-live-x86_64-20250202-xfce.iso",
    "solus": "/home/rixuko/distros/solus/Solus-Budgie-Release-2026-04-18.iso",
    "chimera": "/home/rixuko/distros/chimera/chimera-linux-x86_64-LIVE-20261103-gnome.iso",
    "bazzite": "/home/rixuko/distros/bazzite/bazzite-stable-live-amd64.iso",
    "holoiso": "/home/rixuko/distros/holoiso/holoiso_rel_snapshot20240603.0905.04-InstallerBuild-20240603104443-x86_64.iso",
}
# Lote 7 (independientes): kernels modernos sin ata_piix en el initrd,
# como los lotes 2, 3, 4, 5 y 6; el CDROM va en SATA.
CDROM_SATA |= set(LOTES_7)

# Lote 8 de la campana (2026-12-07): 8 distros ligeras y restantes.
# VM -> ISO. Como los lotes 4, 5, 6 y 7, cada ISO vive en la carpeta de
# trabajo de su distro en /home/rixuko/distros/<distro>/ (ahi quedan
# tambien los helpers de cada instalacion), por eso las rutas son
# absolutas. Nombres de ISO verificados en Skynet el 2026-12-06
# (/mnt/hdd1/distros/<distro>/); cada trabajador trae su ISO por LAN
# antes de medir y la borra tras medir. Misma plantilla y mismo disco
# de trabajo compartido que los lotes 2, 3, 4, 5, 6 y 7. Orden del lote:
# puppy, slitaz, tinycore, porteus, tails, aerynos, pearos, sdesk.
# Se van anadiendo segun se miden.
LOTES_8 = {
    "puppy": "/home/rixuko/distros/puppy/BookwormPup64_10.0.12.iso",
    "slitaz": "/home/rixuko/distros/slitaz/slitaz-core-x86_64-cooking.iso",
    "tinycore": "/home/rixuko/distros/tinycore/CorePlus-17.1.iso",
    "porteus": "/home/rixuko/distros/porteus/Porteus-XFCE-v5.01-x86_64.iso",
    # Tails 7.18 (live amnesico, Debian base, sin instalador a disco):
    # se mide en la sesion live; el qcow2 compartido queda sin tocar.
    "tails": "/home/rixuko/distros/tails/tails-amd64-7.18.iso",
    # Aerynos 2026.11 GNOME (sucesora de Serpent OS, gestora moss, base propia): ISO live con instalador propio; systemd.
    "aerynos": "/home/rixuko/distros/aerynos/aerynOS-2026.11-GNOME-live-x86_64.iso",
    # PearOS NiceC0re 2026.11 (base Debian, escritorio estilo macOS):
    # ISO live con instalador propio; systemd. sha256 verificado en HAL
    # tras rsync desde Skynet el 2026-12-07:
    # 9f3cab6015c99cf013d4a0d62a04312809c6a2d21999a00463ebbb6ea125452c
    "pearos": "/home/rixuko/distros/pearos/pearOS-NiceC0re-2026.11-x86_64.iso",
    # SDesk 2025.10.17 quartz (Arch + GNOME, instalador propio; systemd).
    # sha256 verificado en HAL tras rsync desde Skynet el 2026-12-07:
    # f61c0d09ee1948b575a74f75f3e002295a8093b10563638df8224ab3e0299e7c
    "sdesk": "/home/rixuko/distros/sdesk/sdesk-2025.10.17-quartz-x86_64.iso",
}
# Lote 8 (ligeras y restantes): kernels modernos sin ata_piix en el
# initrd, como los lotes 2, 3, 4, 5, 6 y 7; el CDROM va en SATA.
CDROM_SATA |= set(LOTES_8)
# slitaz (2026-12-07): el kernel 6.12.115-slitaz NO trae virtio_pci (ni
# como modulo ni compilado), asi que ni el disco virtio ni la red virtio
# aparecen aunque virtio_blk/virtio_net carguen. Tras definir la VM con
# este script, el XML se reescribio a mano (script /tmp/slitaz-sata.py):
# disco virtio vda -> SATA sda (unidad 0), CDROM SATA sda -> sdb
# (unidad 1), red virtio -> e1000 (modulo disponible en el live). Es el
# mismo desvio que puppy en este lote (disco a SATA por falta de
# virtio_blk en su initrd): el disco NO es comparable 1:1 con el resto
# de la campana. Si se regenera el XML, hay que repetir el cambio.

# Extras fuera de la campana de 82: distros medidas a peticion expresa de
# Francisco tras cerrar un lote, sin contar en el total de la campana.
# Omarchy 4.6.0 (Arch + Hyprland, DHH): extra 83, medida el 2026-12-06 por
# orden expresa de Francisco («Si, midela en DistroRL», 20:55 CST). ISO en
# la carpeta de trabajo de la distro, como los lotes 4, 5 y 6; misma
# plantilla ubuntu-26.04 y mismo disco de trabajo compartido.
EXTRAS = {
    "omarchy": "/home/rixuko/distros/omarchy/omarchy-4.6.0-x86.iso",
    # Clear Linux 43800 (extra 84, fuera de las 82; Intel la descontinuo
    # en 2025, build final 2025-07-21): ISO de archive.org
    # (clear-linux-iso-43800, clear-43800-live-desktop.iso, 4812079104 B;
    # md5 9e6f1e246448d8ac1de7755c45ad012c, sha1
    # 011f6ce8bc500e0b60780f06e941c79e03cced9c, verificados en HAL
    # 2026-12-07). Misma plantilla ubuntu-26.04 y mismo disco de trabajo
    # compartido que el resto de extras.
    "clearlinux": "/home/rixuko/distros/clear/clear-43800-live-desktop.iso",
}
# Extra Omarchy: kernel moderno sin ata_piix en el initrd; el CDROM va en SATA.
CDROM_SATA |= set(EXTRAS)
# Disco de trabajo COMPARTIDO por todo el lote: se recrea vacio antes de
# cada instalacion (qemu-img create -f qcow2 40G). Nunca apuntar aqui los
# discos de las 6 base.
DISCO_TRABAJO = "/var/lib/libvirt/images/distrorl-lote1.qcow2"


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


def mac_para_sabor(vm):
    """Genera una MAC determinista para un sabor de Ubuntu.

    Parametros: vm (str): nombre de la VM (p. ej. kubuntu).
    Devuelve: str con la MAC (prefijo QEMU 52:54:00 + 3 bytes del sha256
    del nombre). Determinista para que redefinir la VM no cambie la MAC
    (el DHCP de la NAT le daria otra IP y el driver perderia la pista).
    Lo no obvio: la plantilla trae la MAC de ubuntu-26.04 en Magi; si se
    conservara, dos VMs definidas en HAL compartirian MAC en la misma NAT.
    """
    import hashlib
    digest = hashlib.sha256(vm.encode()).digest()
    return "52:54:00:%02x:%02x:%02x" % (digest[0], digest[1], digest[2])


def adaptar_sabor(vm):
    """Adapta la plantilla de ubuntu-26.04 a un sabor de Ubuntu del lote 1.

    Parametros: vm (str): nombre del sabor (p. ej. xubuntu).
    Devuelve: xml.etree.ElementTree.Element raiz del dominio adaptado.
    Cambios respecto a la plantilla: nombre, UUID nuevo, NVRAM propia,
    disco = DISCO_TRABAJO compartido del lote, CDROM = ISO del sabor en
    SATA, MAC determinista propia. Todo lo demas (4 vCPU host-passthrough,
    8 GiB, virtio, UEFI/OVMF, pc-i440fx-resolute) se conserva tal cual.
    Supuesto: la ISO ya esta en HAL en DIR_ISOS y el disco de trabajo ya
    fue recreado vacio antes de instalar.
    """
    _lotes = LOTES_2 | LOTES_3 | LOTES_4 | LOTES_5 | LOTES_6 | LOTES_7 | LOTES_8 | EXTRAS
    if vm in _lotes:
        # La entrada puede ser un nombre (en DIR_ISOS) o una ruta absoluta.
        _iso = _lotes[vm]
        iso = Path(_iso) if _iso.startswith("/") else DIR_ISOS / _iso
    elif vm in SABORES_UBUNTU:
        iso = DIR_ISOS / SABORES_UBUNTU[vm]
    else:
        raise SystemExit(f"sabor desconocido (falta en SABORES_UBUNTU, LOTES_2, LOTES_3, LOTES_4, LOTES_5, LOTES_6, LOTES_7, LOTES_8 y EXTRAS): {vm}")
    if not iso.exists():
        raise SystemExit(f"ISO no encontrada en HAL: {iso}")
    ref = REF_DIR / f"{PLANTILLA_SABOR}.xml"
    root = ET.parse(ref).getroot()
    nombre = root.find("name")
    if nombre is not None:
        nombre.text = vm
    uuid_el = root.find("uuid")
    if uuid_el is not None:
        uuid_el.text = str(uuid.uuid4())
    nvram = root.find("./os/nvram")
    if nvram is not None:
        nvram.text = f"/var/lib/libvirt/qemu/nvram/{vm}_VARS.fd"
    for disk in root.iter("disk"):
        if disk.get("device") == "disk":
            fuente = disk.find("source")
            if fuente is None:
                fuente = ET.SubElement(disk, "source")
            fuente.set("file", DISCO_TRABAJO)
        elif disk.get("device") == "cdrom":
            fuente = disk.find("source")
            if fuente is None:
                fuente = ET.SubElement(disk, "source")
            fuente.set("file", str(iso))
            pasar_cdrom_a_sata(root, disk)
    for interfaz in root.iter("interface"):
        mac = interfaz.find("mac")
        if mac is not None:
            mac.set("address", mac_para_sabor(vm))
    return root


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
    Si el dominio ya existe, se indefinie antes con --nvram (en UEFI el
    undefine sin --nvram falla con "cannot undefine domain with nvram").
    OJO: el undefine --nvram borra las entradas EFI del dominio; solo se
    usa aqui antes de una instalacion nueva, con el disco de trabajo ya
    recreado vacio, nunca sobre un dominio con un sistema ya instalado.
    """
    existe = subprocess.run(["virsh", "dominfo", vm],
                            capture_output=True).returncode == 0
    if existe:
        print(f"{vm}: el dominio ya existe; se indefinie con --nvram antes de redefinir")
        subprocess.run(["virsh", "undefine", vm, "--nvram"], check=True)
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
        if vm in SABORES_UBUNTU or vm in LOTES_2 or vm in LOTES_3 or vm in LOTES_4 or vm in LOTES_5 or vm in LOTES_6 or vm in LOTES_7 or vm in LOTES_8 or vm in EXTRAS:
            out = escribir_xml(vm, adaptar_sabor(vm))
        elif vm in ISO_HAL:
            out = escribir_xml(vm, adaptar_xml(vm))
        else:
            raise SystemExit(f"VM desconocida (falta en ISO_HAL, SABORES_UBUNTU, LOTES_2, LOTES_3, LOTES_4, LOTES_5, LOTES_6, LOTES_7, LOTES_8 y EXTRAS): {vm}")
        print(f"{vm}: XML HAL en {out}")
        if definir:
            definir_vm(vm, out)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
