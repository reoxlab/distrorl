# Lote 6 — Progreso (familia Debian, 9 distros)

Coordinador 2026-12-06 ~11:30 CST. Repo HAL /home/rixuko/distrorl, dev dc50071 (Lote 5 cerrado).
Lote 6: deepin, siduction, rhino, extix, anduinos, pikaos, endless, nitrux, vanillaos.
Push vía rsync HAL→Magi + push desde Magi (verificar el flujo antes de usarlo:
el clon de Magi está en db7c3c7, era Lote 3, muy por detrás de HAL).

El Lote 6 se define por familia, como los lotes 2 (Debian), 3 (derivadas
Debian/Ubuntu), 4 (Fedora/RHEL) y 5 (Arch). Restan 26 distros del catálogo
de 82 tras el Lote 5 (56/82); las 9 de este lote son las basadas en
Debian/Ubuntu que quedaban. pearos queda fuera: el pearOS actual
(NiceC0re) es Arch-based, así que va en un lote posterior; su lugar lo
ocupa rhino. Quedan para lotes posteriores 17: aerynos, alpine, bazzite,
chimera, gentoo, holoiso, nixos, pearos, porteus, puppy, sdesk, slackware,
slitaz, solus, tails, tinycore, void.

ISOs verificadas en Skynet el 2026-12-06 (/mnt/hdd1/distros/<distro>/).
Cada trabajador trae su ISO por LAN a /home/rixuko/distros/<distro>/
(rsync --checksum) y la borra tras medir. OJO extix: su SHA256SUMS lista
dos valores distintos; resolver calculando el sha256 tras la transferencia.

| Distro | ISO | sha256 |
|---|---|---|
| deepin | deepin-desktop-community-25.3.0-amd64.iso | `580b40c25ab5c437581db27dbd0fa3157499145e76dfcfefa0ec3c69ff3fe4ef` |
| siduction | siduction-2026.1.0-Big_Crime-kde-amd64-202610181233.iso | `787ed5878517cfc3a35b875aa5a99b60a6c5b20bf5fc0cd420e840c0343197bd` |
| rhino | Rhino-Linux-2026.1-amd64.iso | `787e6db05b531c2a7027617918076630c8ed4c74ff2ab19c3cc2e919115e5279` |
| extix | extix-26.8-64bit-lxqt-refractasnapshot-2800mb-260811.iso | `f7e12b9fdd277fb66658285dd567eb945ebe04f153ce81170ae720d79f2d8687` |
| anduinos | AnduinOS-2.0.6-amd64.iso | `14499814d4b45192b03c083df511a001690ff5d3d5c587f283f1516ff83747df` |
| pikaos | PikaOS-Nest-GNOME-4.0-amd64-v3-26.08.20-4.iso | `ce26e89ee468ae146e2c7cefc6fd3a022face03316ccfa58caadb3090019a1ea` |
| endless | eos-eos6.0-amd64-amd64.261116-131459.base.iso | `b5dffd5e6f8f3bf3c4aa0a1b0edb704282658897198c83f2497075652206b016` |
| nitrux | nitrux-contemporary-cachy-mesa-5dbf2755-amd64.iso | `7282e643a561bef45e7dcb0591ea2dd4ae4c566b7a6b783f85b2d6111c527665` |
| vanillaos | Vanilla-OS-3-stable-amd64.20261106.iso | `78e81fc55310edda40c6296b972da1508d76fed8f56ecaf889db311f6f20f70d` |

Notas por distro (instaladores: deepin trae su propio instalador;
siduction, rhino y extix usan Calamares; anduinos usa el instalador de
Ubuntu; pikaos usa pikainstall; endless, nitrux y vanillaos son
inmutables y necesitarán adaptación tipo blendOS en suite/install-deps.sh;
nitrux usa OpenRC sin systemd, así que sus 3 pruebas de arranque quedan
missing y su geomean es 12/15, no comparable con las n=15 — mismo caveat
que antiX/Devuan/MX/PCLinuxOS/artix):

- **deepin** (25.3.0): instalador propio; Debian 12 + DDE.
- **siduction** (2026.1.0 Big_Crime, KDE): Calamares; Debian Sid + KDE Plasma.
- **rhino** (2026.1): Calamares; Ubuntu devel + Xfce (Rhino Linux).
- **extix** (26.8, LXQt): Calamares; Debian/Ubuntu + LXQt.
- **anduinos** (2.0.6): instalador de Ubuntu; Ubuntu + GNOME.
- **pikaos** (Nest GNOME 4.0): pikainstall; Debian Sid + GNOME.
- **endless** (EOS 6.0): inmutable OSTree basada en Debian 12.5 + GNOME.
- **nitrux** (contemporary, Cachy Mesa): inmutable basada en Debian
  inestable, OpenRC sin systemd; geomean 12/15.
- **vanillaos** (OS 3): inmutable ABRoot basada en Debian Sid + GNOME.

## Hechas y commiteadas (6/9)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| deepin 25.3.0 | 1373.02 | bcff999 | Instalador propio; Debian 12 (Crimson) + DDE (Treeland); ext4; CPU/memoria en el grupo normal (7zip-mt 28745 MIPS, mem-bw 29060 MiB/s); disco alto en lectura (seq-read 8325 MiB/s, rand-read 309k IOPS) y seq-write 4000 MiB/s; arranque userspace 7,29 s. Disco 64 GiB (el instalador exige >=45 GiB, no admite los 40 GiB estandar del lote). Sin ID_LIKE en os-release -> caso propio en install-deps.sh; sysbench 1.0.20 compilado desde fuentes (sin candidato en sus repos; la 1.a corrida aborto la transaccion apt y dejo 5 pruebas missing, no commiteada). 2.a corrida 15/15 pero seq-write 238 (bimodal, mismo artefacto visto en zorinos rep2=382) -> re-medida limpia en la 3.a corrida. Zona horaria Pekin por defecto (no se toco); el guest fecha la 2.a corrida 20261207, la campana fecha por host 20261206. |
| siduction 2026.1.0 | 1681.12 | d391f50 |
| rhino 2026.1 | 1543.79 | e2839a6 | Calamares; Ubuntu devel + Xfce; ext4; disco 40 GiB (Calamares lo acepta, sin el minimo de 45 GiB de deepin); CPU/memoria en el grupo normal (7zip-mt 29632 MIPS, mem-bw 29127 MiB/s); disco alto en lectura (seq-read 8393 MiB/s, rand-read 297215 IOPS) y seq-write 4129.03 MiB/s (reps bimodales 4129/208/7014, artefacto de cache del host visto en deepin, siduction y zorinos); arranque userspace 1,95 s. Incidencias: Calamares SI dio sudo a reox (a diferencia de siduction) y openssh-server se instalo desde los repos con host keys generadas solas (no hizo falta ssh-keygen -A); el boton «Done» SI respondio y el reinicio pidio retirar el medio (el detach en vivo del CDROM no esta soportado: se apago con Enter y se hizo detach-disk sda --config en apagado); el asistente de configuracion de Rhino (Package Manager: Flatpak/Snap/AppImage) aparecio durante la instalacion y al primer arranque y se cerro sin tocar nada; el live arranca a 1920x1080 (1280x800 era solo el framebuffer del arranque OVMF: helpers QMP corregidos a 1920x1080 y type-us.py nuevo para el teclado English (US) del live); os-release ID=rhinolinux con ID_LIKE="ubuntu debian" -> install_apt sin caso propio y sysbench 1.0.20 con candidato en los repos (sin compilacion); el JSON salio rhinolinux-20261206.json, renombrado a rhino-20261206.json con el bloque distro corregido y nota en el JSON. Geomean base 12 (sin arranque): 3655.36. |
 Calamares; Debian Sid (forky) + KDE Plasma 6.7.4; ext4; disco 40 GiB (Calamares lo acepta, sin el minimo de 45 GiB de deepin); CPU/memoria en el grupo normal (7zip-mt 29835 MIPS, mem-bw 29097 MiB/s); disco alto en lectura (seq-read 8752 MiB/s, rand-read 303759 IOPS) y seq-write 3271.57 MiB/s (reps bimodales 3908/200/3272, artefacto de cache del host visto en deepin y zorinos); arranque userspace 2,41 s. Incidencias: Calamares no da sudo a reox (arreglado con su - root + usermod -aG sudo) y openssh-server venia sin host keys (ssh-keygen -A + enable --now ssh); el boton «Hecho» de Calamares no responde (apagado con virsh destroy + detach del CDROM sda); el menu de arranque permite elegir idioma/zona/teclado (es_MX + America/Mexico_City + latam, que se ajustan solos al elegir es_MX); os-release es Debian puro (ID=debian, sin ID_LIKE ni marca siduction) -> la suite nombro el JSON debian-20261206.json, renombrado a siduction-20261206.json con el bloque distro corregido y nota en el JSON. Geomean base 12 (sin arranque): 3911.23. |
| extix 26.8 | 1632.37 | 1c80219 | Calamares; Ubuntu 26.04 (Resolute) + LXQt; ext4; disco 40 GiB; CPU/memoria en el grupo normal (7zip-mt 29133 MIPS, mem-bw 29296 MiB/s); disco alto en lectura (seq-read 7938 MiB/s, rand-read 300969 IOPS) y seq-write 3471.19 MiB/s (reps bimodales 4047/631/3471, artefacto de cache del host visto en deepin, siduction, rhino y zorinos; la 1.a corrida dio mediana 673.24 -> re-medida); arranque userspace 2,46 s. Incidencias: el <<Borrar disco>> automatico de Calamares no creo particion raiz (solo EFI 300 MiB) y el desempaquetado lleno el tmpfs (rsync error 11); particionado manual con fdisk (vda2 ext4 39,7 GiB + vda1 /boot/efi) y el 2.o intento desempaqueto bien pero el gestor de arranque fallo (grub-mkconfig -o /boot/efi/EFI/fedora/grub.cfg, ruta fedora inexistente; efibootmgr sin variables en el chroot); reparado a mano en chroot (grub-install --target=x86_64-efi --bootloader-id=extix + grub-mkconfig -o /boot/grub/grub.cfg + copia a EFI/BOOT/BOOTX64.EFI) y GRUB reinstalado desde el sistema arrancado (entrada NVRAM <<ExTiX>> primera en BootOrder; arranque autonomo verificado); Calamares no da sudo a reox (arreglado con usermod -aG sudo en chroot) y openssh-server no venia instalado (apt install en chroot con DNS 8.8.8.8; su sshd_config no trae la linea Subsystem sftp, anadida a mano, y un master SSH multiplexado obsoleto en HAL rompio el scp del driver hasta matarlo); os-release ID=ubuntu con ID_LIKE="debian" -> la suite nombro el JSON ubuntu-20261206.json, renombrado a extix-20261206.json con el bloque distro corregido y nota en el JSON. Geomean base 12 (sin arranque): 3829.42. |
| anduinos 2.0.6 | 1578.76 | 6f43d46 | Instalador de Ubuntu (Flutter); Ubuntu 26.04 (Resolute) + GNOME; ext4; disco 40 GiB; CPU/memoria en el grupo normal (7zip-mt 28778 MIPS, mem-bw 29177 MiB/s); disco alto en lectura (seq-read 8258 MiB/s, rand-read 306960 IOPS) y seq-write 3908.40 MiB/s (reps bimodales 4923/161/3908, artefacto de cache del host visto en deepin, siduction, rhino y extix; mediana en la rama alta, sin re-medicion); arranque userspace 5,28 s (mas alto que rhino 1,95 / siduction 2,41 / extix 2,46). Incidencias: el instalador ofrece Btrfs recomendado y se eligio ext4 clasico para comparabilidad con el resto del lote; aviso de 25 GiB minimo / 50 GiB recomendados con 40 GiB (se continuo: raiz ext4 30 GiB, 6,0 GiB usados) y swap 9 GiB por defecto; el instalador instalo openssh-server 1:10.2p1 con host keys y linea Subsystem sftp, pero dejo ssh.service inactivo (activado con systemctl enable --now ssh); reox SI quedo en sudo (sin arreglo); el asistente de bienvenida AnduinOS Setup quedo abierto tras el primer arranque (sin tocar); el live arranca a 1280x800 con teclado English (US) (helpers de extix sin cambios de resolucion; type-us.py); os-release ID=anduinos con ID_LIKE="debian" -> install_apt sin caso propio y sysbench 1.0.20 con candidato en los repos (sin compilacion); el JSON salio ya como anduinos-20261206.json (sin renombrar). Geomean base 12 (sin arranque): 3789.77. |
| pikaos 4 | 1565.99 | 67315fc | pikainstall (Rust+GTK4/libadwaita); Debian Sid + GNOME; XFS; disco 40 GiB; CPU/memoria en el grupo normal (7zip-mt 29897 MIPS, mem-bw 29210 MiB/s); disco alto en lectura (seq-read 8605 MiB/s, rand-read 303407 IOPS) y seq-write 7816.79 MiB/s (reps bimodales 7817/266/8533, artefacto de cache del host visto en deepin, siduction, rhino, extix y anduinos; mediana en la rama alta, sin re-medicion); arranque userspace 4,15 s. Incidencias: el instalador NO acepta entrada QMP (se manejo por Spice Xvfb+spicy+xdotool + AT-SPI; el clic AT-SPI en Next ejecuta el handler pero no avanza el carrusel, solo el clic real del puntero); el 1.er intento se congelo (framebuffer identico 70 s, reloj parado) tras clics de pulsacion larga / ctrl+alt+f3 y se rearranco en limpio; la contrasena puesta al live rompio el sudo del instalador (<<A terminal is required to authenticate>>; se borro la contrasena, sudo sin contrasena en el live); Debian bloquea localectl por D-Bus (org.freedesktop.locale1.read-only.conf; se borro el fichero solo en la sesion live y se recargo dbus); el live arranca a 1280x800 con maximo 1680x1050 (no 1920x1080 como el piloto) y el instalado a 1280x800; instalacion muy rapida (~60 s), particionado automatico vda 42,95 GB XFS sin /home separado; el asistente inicial rechaza usuario==equipo con un mensaje enganoso (orden seguro: equipo primero, usuario el ultimo); actualizaciones/codecs/metapaquete Gaming saltados, Mesa estable por defecto; reox SI quedo en sudo y openssh-server instalado con host keys y ssh.service activo (sin arreglo); spicy muere en cada reinicio/apagado de la VM (hay que relanzarlo); os-release ID=pika con ID_LIKE=debian -> install_apt sin caso propio y sysbench 1.0.20 con candidato en los repos (sin compilacion); el JSON salio pika-20261206.json, renombrado a pikaos-20261206.json con el bloque distro corregido y nota en el JSON. Geomean base 12 (sin arranque): 3737.45. |

## En curso

