# DistroRL — Instalación de las VMs en HAL (fase 1, 2026-11-30)

Proceso repetible para instalar las distros del catálogo (82) en HAL y
dejarlas listas para medir. Lote 1 = las 6 base; después, por lotes hasta
las 82, con entrega incremental. El chart final es de las 82, no de las 6.

## Host: HAL (hal-9000)

- Dell G15 5511, Intel Core i5-11260H (6 núcleos / 12 hilos), 18 GiB RAM.
- Ubuntu 26.04, libvirt + QEMU/KVM. Usuario de trabajo: `rixuko`
  (en los grupos `libvirt` y `kvm`).
- Red NAT `default` activa: `192.168.122.1/24`, DHCP .2–.254.
- `/var/lib/libvirt/images/` es root-only: operar con `sudo -n`.
- **UFW activo con INPUT DROP**: los guests NO llegan al servidor HTTP de
  instalación sin esta regla (el bloqueo se descubrió porque el preseed de
  Debian no se descargaba):
  `sudo ufw allow in on virbr0 to any port 8000 proto tcp`
- Servidor de instalación: `python3 -m http.server 8000 --bind 192.168.122.1`
  sirviendo `driver/install/` (log en `/home/rixuko/http-install.log`).
  Mantenerlo vivo hasta terminar las instalaciones del lote y pararlo al
  final.
- Magi NO se toca: solo se lee de él (definiciones, discos, ISOs). Magi
  queda para la serie de vídeos.

## ISOs del lote 1 (verificadas por sha256 al transferir)

| Distro | ISO (Skynet `/mnt/hdd1/distros/<distro>/`) | Tamaño | sha256 |
|---|---|---|---|
| ubuntu | `ubuntu-26.04.1-desktop-amd64.iso` | 6.482.409.472 | `601e30fbf5d97759367c632e2c33630665039b7e2158fd068403da3ccf1bda1f` |
| fedora | `Fedora-Workstation-Live-45-1.4.x86_64.iso` | 2.925.092.864 | `68338c6bfe4f0d64151f2e47efe9f44a8855ad05b460e56b844fb3fa2c9a3beb` |
| debian | `debian-13.7.0-amd64-netinst.iso` | 792.723.456 | `a7ef94ac2fb9a7fec454552abd629b7cc9d5155c886165a45649f5ce6167e355` |
| manjaro | `manjaro-gnome-26.1.0-260812-linux71.iso` | 5.299.992.576 | `b4c94d45c0da1992dfa9c7f3fbfd1bd5ebbdebaaa61f994660e0304357eb029f` |
| arch | `archlinux-2026.11.01-x86_64.iso` | 1.317.568.512 | `01bcdcf01af2f7d58f2794899c834770d25c9bfc945bd092b32bb66672a4a216` |
| opensuse | `openSUSE-Tumbleweed-DVD-x86_64-Snapshot20261124-Media.iso` | 4.669.308.928 | `39d3ea329657a183891d5495fc7159d72daa39016dca9ef11b1171dde09d52e5` |

Las ISOs se bajan de Skynet a HAL por LAN (rsync) cuando se necesitan y se
pueden borrar tras el lote. **Excepción Fedora**: la ISO Live está en el
catálogo, pero el kickstart NO funciona con ella (ver abajo); la instalación
usa la ISO Everything netinst, descargada del espejo oficial de Fedora:
`Fedora-Everything-netinst-x86_64-45-1.4.iso` (1.261.156.352 bytes,
sha256 `42abc36792f91575b2f541db19110cc661864819031e57cd5f5c9ec764ebbddf`,
verificado contra el `Fedora-Everything-45-1.4-x86_64-CHECKSUM` oficial).
Es la única ISO fuera del catálogo de Skynet; si Francisco prefiere no
usarla, la alternativa es instalar Fedora a mano desde la GUI del Live.

## Definición de VM (idéntica para las 6, salvo el tipo de máquina)

| Parámetro | Valor |
|---|---|
| vCPU | 4, `host-passthrough` |
| RAM | 8 GiB (8388608 KiB; el guest ve ~7,2 GiB usables) |
| Disco | virtio, qcow2, 40 GiB, `/var/lib/libvirt/images/<vm>.qcow2` |
| Red | virtio, NAT `default` |
| Vídeo | virtio |
| Firmware | UEFI (OVMF, secure-boot) |
| Máquina | `pc-i440fx-resolute` (ubuntu, fedora, opensuse) y `pc-q35-10.2` (debian, manjaro, arch) — como en Magi |
| Credenciales guest | usuario `reox`, contraseña `reoxlab` |

Definiciones en HAL con `driver/install/hal-define.py` (genera el XML desde
las referencias de Magi en `/home/rixuko/distrorl-backup/magi-ref/`, con
UUID nuevo y rutas de HAL). El CDROM va en SATA para Ubuntu y Fedora
(`CDROM_SATA` en el script) y en IDE/SATA según Magi para el resto.
Tras instalar: `driver/install/kernel-boot.py <vm> --restore` (si se usó
direct kernel boot) + `virsh detach-disk <vm> <sda|hda> --config` para que
la VM arranque desde disco y no vuelva al instalador.

## Método de instalación por distro

### Debian 13 — preseed (direct kernel boot)

Kernel+initrd del netinst (`install.amd/vmlinuz` + `initrd.gz`).
Cmdline: `auto=true priority=critical preseed/url=http://192.168.122.1:8000/debian-preseed.cfg console=ttyS0`.
El preseed instala solo, la VM se apaga al final (`on_reboot=destroy`).

### Ubuntu 26.04 — autoinstall Subiquity (direct kernel boot)

Kernel+initrd de casper (`casper/vmlinuz` + `initrd`).
Cmdline: `autoinstall ds=nocloud-net;s=http://192.168.122.1:8000/ubuntu-autoinstall/ ip=dhcp boot=casper console=ttyS0 ---`.
El seed es `ubuntu-autoinstall/user-data` + `meta-data` (hash SHA-512 de
`reoxlab` ya puesto; `#cloud-config` debe ser la línea 1). Los 404 de
`vendor-data` y `network-config` en el log HTTP son normales.

### Fedora 45 — kickstart con ISO Everything netinst (arranque OVMF)

**No usar direct kernel boot**: sin EFI, Anaconda instalaría grub MBR.
Pasos: definir la VM con la ISO netinst en el CDROM SATA, arrancar por
OVMF, en el menú grub pulsar `e`, bajar dos veces (hay una línea en blanco
entre `setparams` y `linux`), `Fin`, añadir
` inst.ks=http://192.168.122.1:8000/fedora-netinst.ks` y `Ctrl+X`.
El kickstart (`driver/install/fedora-netinst.ks`) instala el entorno
`@^workstation-product-environment` + `openssh-server`, con `autopart`.
La entrada por defecto del menú es la de probar el medio (tarda unos
minutos en verificar el ISO; es aceptable).

### Arch Linux — script por consola serie (direct kernel boot)

Kernel+initrd del ISO (`arch/boot/x86_64/vmlinuz-linux` +
`initramfs-linux.img`).
Cmdline: `console=ttyS0 archisobasedir=arch archisolabel=ARCH_202611`.
En el live (login `root`, sin contraseña):
`curl http://192.168.122.1:8000/arch-install.sh | bash`
(GPT+EFI, pacstrap base, reox/reoxlab, NetworkManager+sshd).

### Manjaro 26 — script por consola serie (direct kernel boot)

Kernel+initrd del ISO (`boot/vmlinuz-x86_64` + `initramfs-x86_64.img`).
Cmdline: `console=ttyS0 3 misobasedir=manjaro misolabel=MANJARO_GNOME_2610`.
En el live (usuario `manjaro`, contraseña `manjaro`):
`curl http://192.168.122.1:8000/manjaro-install.sh | sudo bash`
(basestrap base + GNOME + gdm). El script ya incluye
`pacman-mirrors --fasttrack 5` y usa el kernel `linux73`.

### openSUSE Tumbleweed — plan B, disco transferido de Magi

El disco ya instalado se copió de Magi por LAN: `sudo cp --sparse=always`
a staging (¡no en `/home` de Magi, que se llena!) y rsync Magi→HAL, con
su NVRAM (`opensuse-tumbleweed_VARS.fd`). Verificar sha256 en ambos lados.
La instalación desatendida con el DVD no se probó en HAL.

## Verificación del lote 1 (2026-11-30, las 6 APAGADAS al final)

| VM | IP | Hostname | Disco | UEFI | SSH reox | Internet |
|---|---|---|---|---|---|---|
| ubuntu-26.04 | 192.168.122.16 | ubuntu-26.04 | 39G, 9,9G usados | sí (`\EFI\ubuntu\shimx64.efi`) | sí | sí |
| fedora-45 | 192.168.122.42 | localhost-live | 37G, 6,6G usados | sí (`\EFI\fedora\shimx64.efi`) | sí | sí |
| debian-13 | 192.168.122.199 | debian | 37G, 4,9G usados | sí (`\EFI\debian\shimx64.efi`) | sí | sí |
| manjaro-26 | 192.168.122.214 | manjaro-26 | 39G, 4,8G usados | sí | sí | sí |
| arch-linux | 192.168.122.49 | arch-linux | 39G, 2,1G usados | sí (`\EFI\GRUB\grubx64.efi`) | sí | sí |
| opensuse-tumbleweed | 192.168.122.117 | opensuse-tumbleweed | 37G, 6,9G usados | sí | sí | sí |

OJO: `virsh domifaddr` puede mostrar leases viejos del mismo MAC; la IP
viva se confirma por SSH. Los discos qcow2 en HAL (reales):
ubuntu 6,5G, fedora 11G, debian 6,9G, manjaro 5,1G, arch 2,2G,
opensuse 11G. Las 6 VMs quedan APAGADAS; el benchmark las levanta de una
en una.

## Plan por lotes (hasta las 82)

1. Por lote: bajar sus ISOs de Skynet a HAL por LAN (rsync), verificar
   sha256 contra el `.sha256` de Skynet, instalar con el método de su
   familia (preseed / autoinstall / kickstart / script de consola /
   Calamares según la distro), verificar SSH+red, medir, y borrar la ISO
   y el disco tras guardar el JSON fuera de la VM.
2. **Disco**: en la fase de instalación cada VM lleva su propio disco
   qcow2 de 40G (el trabajador de benchmarks necesita cada VM con su
   disco para medirla). Para fases posteriores, la alternativa autorizada
   es reutilizar EL MISMO disco qcow2 en todas las instalaciones (cada
   instalación reformatea; ~40G en vez de N×40G), midiendo y apagando cada
   VM —con su JSON ya guardado fuera— antes de reinstalar la siguiente
   encima. Evaluar por lote qué conviene; lo importante es que HAL no se
   quede sin espacio (285 GB libres al empezar el lote 1).
3. Si una ISO falta o un método no sirve para una distro, reportarlo
   antes de sustituirla; no dejar ninguna distro fuera sin avisar.
4. El tooling desatendido (`driver/install/`) debe servir para las 82, no
   solo para las 6; cada familia nueva suma su receta aquí.

## Desviaciones respecto a Magi / al README original

- **UFW**: regla de entrada para el puerto 8000 en `virbr0` (ver arriba).
- **CDROM SATA** en Ubuntu y Fedora: el kernel/initrd no trae `ata_piix`
  y el CD IDE es invisible (Ubuntu: casper no encuentra el medio;
  Fedora: Plymouth sin red ni kickstart).
- **Ubuntu**: cmdline con `boot=casper` añadido (sin él, mismo fallo del
  medio); `user-data` corregido (`#cloud-config` en línea 1, `password:`
  bajo `identity:`, hash con `openssl passwd -6`).
- **Fedora**: kickstart imposible con la ISO Live; método netinst con
  edición del grub (ver arriba). El kickstart original (`fedora.ks`)
  queda como registro; el válido es `fedora-netinst.ks`. En el grub, la
  línea en blanco entre `setparams` y `linux` obliga a bajar dos veces.
- **Debian**: hostname `debian` (el preseed de hostname no aplicó porque
  netcfg corrió antes de descargar el preseed). Cosmético, sin renombrar.
- **Fedora**: hostname `localhost-live` (el kickstart no fija hostname).
  Cosmético, sin renombrar; la próxima vez, `network --hostname=<vm>`.
- **Manjaro**: espejo por defecto a ~100 KiB/s (se añadió fasttrack) y
  kernel `linux73` (el repo stable ya no trae `linux71`).
- **openSUSE**: plan B, disco transferido (no instalación desatendida).
- **kernel-boot.py**: corregido (no guardaba el backup del XML original).
- **Debian**: arranque UEFI verificado al final (`\EFI\debian\shimx64.efi`).

## Enfriamiento entre mediciones

Ver `docs/metodologia-vm.md` (protocolo obligatorio): entre cada distro,
pausa con el host en reposo hasta `Package id 0 <= 55 C` (reposo en vacío
en HAL: 48-49 C). `driver/run-distro.sh` ya contempla la espera antes de
arrancar cada VM. El ritmo lento es por diseño, no un atraso.
