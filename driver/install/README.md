# DistroRL — instalación desatendida de las VMs (HAL)

Estado 2026-11-30: las 6 VMs base están instaladas y verificadas en HAL
(`hal-9000`, host de medición; Magi queda solo para la serie de vídeos).
Las ISOs están en Skynet (`/mnt/hdd1/distros/<distro>/`) y se bajan a HAL
por LAN cuando se necesitan; no se duplican sin motivo. Ver
`docs/instalacion-hal.md` para el proceso completo y las desviaciones.

## Método general

1. Servir este directorio por HTTP desde HAL en la IP de la red NAT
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
| debian-13 | preseed | `auto=true priority=critical preseed/url=http://192.168.122.1:8000/debian-preseed.cfg console=ttyS0` (kernel+initrd del netinst) |
| ubuntu-26.04 | autoinstall Subiquity | `autoinstall ds=nocloud-net;s=http://192.168.122.1:8000/ubuntu-autoinstall/ ip=dhcp boot=casper console=ttyS0 ---` (kernel+initrd de casper; el seed son los ficheros `ubuntu-autoinstall/user-data` + `meta-data`). El hash de `reoxlab` ya está puesto en `user-data` (2026-11-30); para regenerarlo usar `openssl passwd -6` (el módulo `crypt` ya no existe en Python 3.13). OJO: `#cloud-config` debe ser la línea 1 de `user-data` o cloud-init lo ignora, y `password:` va indentado bajo `identity:`. |
| fedora-45 | kickstart (netinst) | **La ISO Live NO admite kickstart** (Anaconda: Kickstart is not supported on Live ISO installs). Usar la ISO Everything netinst (`Fedora-Everything-netinst-x86_64-45-1.4.iso`, sha256 verificado contra el CHECKSUM oficial) y arrancar por OVMF desde el CDROM: en el menú grub, pulsar `e`, bajar dos veces (hay una línea en blanco entre `setparams` y `linux`), `Fin`, añadir ` inst.ks=http://192.168.122.1:8000/fedora-netinst.ks` y `Ctrl+X`. Así Anaconda ve `/sys/firmware/efi` e instala grub EFI nativo; con direct kernel boot no hay EFI y caería a MBR. |
| opensuse-tumbleweed | plan B: disco transferido | El disco ya instalado se copió de Magi por LAN (rsync + `sudo cp --sparse`); la instalación desatendida con el DVD no se probó en HAL. |
| arch-linux | script por consola serie | kernel+initrd del ISO con `console=ttyS0 archisobasedir=arch archisolabel=ARCH_202611`; en el live: `curl http://192.168.122.1:8000/arch-install.sh \| bash` |
| manjaro-26 | script por consola serie | kernel+initrd del ISO con `console=ttyS0 3 misobasedir=manjaro misolabel=<etiqueta del ISO>` (verificar etiqueta en la grub.cfg del ISO); en el live: `curl http://192.168.122.1:8000/manjaro-install.sh \| sudo bash` |

## Notas

- Las etiquetas de volumen (`archisolabel`, `misolabel`, `LABEL` de Fedora)
  hay que verificarlas contra cada ISO antes de arrancar
  (`blkid` / `isoinfo -d -i <iso>`).
- Los scripts de Arch/Manjaro instalan por GPT + EFI (las VMs son UEFI/OVMF,
  no BIOS) y necesitan internet por NAT.
- UFW en HAL bloquea el puerto 8000 del servidor de instalación: hace falta
  `sudo ufw allow in on virbr0 to any port 8000 proto tcp` antes de instalar.
- El kernel/initrd de Ubuntu 26.04 y de Fedora no traen `ata_piix`: un CDROM
  IDE es invisible para el instalador. Ubuntu y Fedora llevan el CDROM en
  SATA (ver `hal-define.py`, conjunto `CDROM_SATA`).
- Manjaro: el espejo por defecto iba a ~100 KiB/s; el script ya incluye
  `pacman-mirrors --fasttrack 5`. Kernel `linux73` (el repo stable ya no
  trae el `linux71` de la ISO 26.1.0).
- Hostnames que no quedaron con el nombre de la VM (cosmético, sin renombrar):
  Debian arranca como `debian`, Fedora como `localhost-live` (el kickstart
  no fija hostname; la próxima vez, `network --hostname=<vm>`).
- Si un instalador falla, el disco qcow2 vacío se puede recrear sin riesgo
  (nada que perder: nunca hubo instalación). **No borrar nada sin preguntar
  a Francisco**: recrear = `qemu-img create -f qcow2 <disco> 40G` solo tras
  su visto bueno.
