# DistroRL — instalación desatendida de las 5 VMs pendientes

Estado 2026-11-30: las 5 VMs existen en libvirt con discos qcow2 **vacíos**
(nunca se instalaron) y las ISOs ya están de nuevo en Magi
(`/home/reox/reoxlab/canal/distros/isos/`, recuperadas de Skynet por LAN).

## Método general

1. Servir este directorio por HTTP desde Magi en la IP de la red NAT
   (`192.168.122.1:8000`):
   `cd driver/install && python3 -m http.server 8000 --bind 192.168.122.1`
2. Extraer kernel + initrd de cada ISO (montaje loop con `sudo`) a
   `/home/rixuko/distrorl-boot/<distro>/`.
3. Arrancar la VM con **direct kernel boot** (editar el XML temporalmente:
   `<os><kernel>…</kernel><initrd>…</initrd><cmdline>…</cmdline></os>`,
   con el CD de la ISO seguir adjunto como fuente de instalación) y, para
   Arch/Manjaro, `console=ttyS0` + `virsh console` para interactuar.
4. Tras la instalación, restaurar el XML original (arranque desde disco) y
   correr `./driver/run-distro.sh <vm>`.

## Por distro

| VM | Método | Arranque directo (cmdline) |
|---|---|---|
| debian-13 | preseed | `auto=true priority=critical preseed/url=http://192.168.122.1:8000/debian-preseed.cfg` (kernel+initrd del netinst) |
| ubuntu-26.04 | autoinstall Subiquity | `autoinstall ds=nocloud-net;s=http://192.168.122.1:8000/ubuntu-autoinstall/ ip=dhcp ---` (kernel+initrd de casper; el seed son los ficheros `ubuntu-autoinstall/user-data` + `meta-data`). **Antes**: generar el hash de `reoxlab` y sustituir `PASSWORD_HASH_ABAJO` en `ubuntu-autoinstall/user-data`. |
| fedora-45 | kickstart | `inst.ks=http://192.168.122.1:8000/fedora.ks inst.stage2=hd:LABEL=Fedora-WS-Live-45` (kernel+initrd en `/boot/x86_64/loader/` del Live) |
| arch-linux | script por consola serie | kernel+initrd del ISO con `console=ttyS0 archisobasedir=arch archisolabel=ARCH_202611`; en el live: `curl http://192.168.122.1:8000/arch-install.sh \| bash` |
| manjaro-26 | script por consola serie | kernel+initrd del ISO con `console=ttyS0 3 misobasedir=manjaro misolabel=<etiqueta del ISO>` (verificar etiqueta en la grub.cfg del ISO); en el live: `curl http://192.168.122.1:8000/manjaro-install.sh \| sudo bash` |

## Notas

- Las etiquetas de volumen (`archisolabel`, `misolabel`, `LABEL` de Fedora)
  hay que verificarlas contra cada ISO antes de arrancar
  (`blkid` / `isoinfo -d -i <iso>`).
- Los scripts de Arch/Manjaro instalan por GPT + EFI (las VMs son UEFI/OVMF,
  no BIOS) y necesitan internet por NAT.
- Si un instalador falla, el disco qcow2 vacío se puede recrear sin riesgo
  (nada que perder: nunca hubo instalación). **No borrar nada sin preguntar
  a Francisco**: recrear = `qemu-img create -f qcow2 <disco> 40G` solo tras
  su visto bueno.
