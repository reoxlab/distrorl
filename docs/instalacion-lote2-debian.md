# Instalación de las distros Debian — Lote 2 DistroRL (campaña de 82)

Nota de trabajo del Lote 2 (2026-12-01). Cubre las 12 distros de la
familia Debian: antix, bodhi, bunsenlabs, devuan, linuxlite, lmde,
mxlinux, pureos, q4os, sparky, spirallinux, trisquel.

## 0. Infraestructura del lote (novedades respecto al Lote 1)

- **Push a Gitea NO funciona desde HAL**: la clave de rixuko en HAL
  (`SHA256:Cop9BXD...`) NO está registrada en Gitea; las registradas son
  la de rixuko en Magi (`SHA256:xOfoQKF7...`) y otra (`8GgUs33y...`).
  Flujo de push: commit en HAL → rsync HAL→Magi por LAN
  (`rixuko@192.168.1.11:/home/reox/reoxlab/proyectos/distrorl/`, la llave
  ed25519 de Magi `SHA256:yTGmJeY8...` verificada y agregada al
  known_hosts de HAL) → `git push origin dev` desde Magi como rixuko →
  verificar con `git ls-remote origin dev`.
- **`hal-define.py`**: tabla nueva `LOTES_2` (12 VMs, plantilla
  ubuntu-26.04 = pc-i440fx-resolute, CDROM en SATA, disco de trabajo
  compartido `distrorl-lote1.qcow2`) y `definir_vm()` indefinie con
  `--nvram` si el dominio ya existe (lección lubuntu del Lote 1).
- **Arranque desde CDROM por OVMF** (sin direct kernel boot): las 12
  ISOs son live; la VM arranca del CDROM, se instala con el instalador
  propio de cada distro y luego se desanexa el CDROM
  (`virsh detach-disk <vm> sda --config`) antes de reiniciar.
- **ISOs verificadas por sha256** (11 en `/home/rixuko/isos/`;
  SpiralLinux ya estaba en `/var/lib/libvirt/images/`):

| Distro | ISO | sha256 (HAL) |
|---|---|---|
| antix | antiX-26.1_x64-full.iso | `293381af0b7c48399abe015da8f67d41fd34372b73c4aafcf53747fbaed22371` (sin suma en Skynet; tamaño exacto) |
| bodhi | bodhi-7.0.0-64.iso | `0ddfc1d917b496fade58f141ef1b07ab798b41cc2d23c8e1b5ad9b288f27c538` ✓ |
| bunsenlabs | carbon-1-260211-amd64.hybrid.iso | `cb9c64554b0c5ac00ce2a81c1c502954621309cac320345590066c1fa4ed1fd7` ✓ |
| devuan | devuan_excalibur_6.1.1_amd64_desktop-live.iso | `d0d5fc8d8e0b980ff4ccc9f2653a5d549f3ee227ac4e01f3d194d0ca2fe85886` (sin suma en Skynet; tamaño exacto) |
| linuxlite | linux-lite-8.2-64bit.iso | `c0967038ec23522648285d306021829bf4602327a137ecb1bdc3d4be4026e9b0` ✓ |
| lmde | lmde-7-cinnamon-64bit.iso | `520b9de3e06871d69292f0e82a5979b62088ad83fdf4dce1d19100118a7033e4` ✓ |
| mxlinux | MX-25.3_Xfce_x64.iso | `25b5ce20caeee1b0e50507291df5ac8a8211b1b9999d8dd7416da9b66ed9fbf9` ✓ |
| pureos | pureos-11-gnome-live-20260612_amd64.iso | `77dbfe69af6b9724c1af7da38e4c089407c9cbd37837ef5ca4ba8c4326f8f1ca` (sin suma en Skynet; tamaño exacto) |
| q4os | q4os-6.11-x64.r1.iso | `e29032193ac73f97184e520935ce6af24dbb2cd3bbf813fe25d4c33b89775463` (sin suma en Skynet; tamaño exacto) |
| sparky | sparkylinux-8.4-x86_64-xfce.iso | `7103af4d18741842202fca3cbe838855c51724d66563931c24522c0437796537` ✓ |
| spirallinux | SpiralLinux_XFCE_12.231120_x86-64.iso | `b49d436da2d885dcdc0a1681b1db5ce01e565475715224bfeea12b6e859c7f8d` ✓ |
| trisquel | trisquel_12.0_amd64.iso | `ff5a24ef41101868c01389fc215dad72de9874c50e3049e666cd4202f8232235` (sin suma en Skynet; tamaño exacto) |

## 1. Familias de instalador

| Distro | Instalador | Procedimiento |
|---|---|---|
| sparky, lmde, pureos, q4os, spirallinux | Calamares | §2 (teclado; lanzar como root desde terminal) |
| bodhi, linuxlite, trisquel | Ubiquity (español) | §3 |
| mxlinux, antix | Gazelle (MX/antix installer) | §4 |
| bunsenlabs | debian-installer (newt, gráfico) | §5 |
| devuan | refractainstaller | §6 |

Regla común: usuario `reox`, contraseña de instalación `reoxlab1`
(Calamares/Ubiquity exigen ≥8 caracteres), sin autologin; tras el
primer arranque, `apt-get install -y openssh-server`,
`systemctl enable --now ssh` y `chpasswd` a `reoxlab` (§7).
Zona horaria America/Mexico_City en todas.

## 2. Procedimiento Calamares (sparky, lmde, pureos, q4os, spirallinux)

Arranque desde el CDROM (OVMF, menú del live → sesión live).
La pantalla del live es 1280x800; los scripts `click-*.sh` del
26 nov asumen 1024x768 y NO valen. Nuevo helper
`/home/rixuko/distros/lote2-click.sh <vm> <x> <y>` (ratón QMP,
coordenadas 1280x800). Alt+N NO funciona en el Calamares de LMDE;
el botón Next se pulsa con el ratón (abajo a la derecha, ≈995,707
en la ventana 804x743; la geometría exacta se saca con
`xwininfo -root -tree` en el live).

1. `Ctrl+Alt+T` (terminal en la sesión live).
2. `sudo nohup calamares >/tmp/calamares.log 2>&1 &` (sudo sin
   contraseña en el live; como root Calamares sí ve el disco).
   En LMDE el lanzador es `live-installer` (ver §2.2).
3. Welcome: idioma American English (o español en LMDE/Q4OS).
4. Location: Region America / Zone Mexico City (lo detecta solo por
   GeoIP); en LMDE hay que elegirla a mano (§2.2).
5. Keyboard: English (US) / Default.
6. Partitions: «Erase disk» (EFI 300 MiB + resto ext4, sin swap).
7. Users: nombre `Reox` (el login se autorrellena a `reox`),
   Computer Name = nombre de la VM (`sparky`, `lmde`, …),
   contraseña `reoxlab1` en ambos campos; desmarcar «Log in
   automatically». OJO: en los campos de texto, **Enter NO avanza
   de campo** (todo el texto se concatena en el campo activo);
   moverse con **Tab**.
8. Summary: verificar (zona, teclado, erase /dev/vda). Install.
9. Al terminar («All done», «Restart now» marcado): ANTES de pulsar
   Done, `virsh detach-disk <vm> sda --config` (el CDROM es sda SATA).
   Luego Done.

### 2.1 Sparky 8.4 — instalada y verificada 2026-12-01

- Instalación Calamares completa en <4 min; al pulsar Done la VM
  quedó en `shut off` (sin el cuelgue de reinicio del Lote 1);
  `virsh start` arrancó del disco a la pantalla de login.
- Verificación: hostname `sparky`, `/dev/vda2 39G 5.9G 16% /`,
  `/boot/efi/EFI/` con `boot` y `sparky`, `BootCurrent 0005`,
  zona `America/Mexico_City (CST, -0600)`, kernel
  `6.12.101+deb13-amd64`, `PRETTY_NAME="SparkyLinux 8.4
  (Seven-Sisters)"`, ssh active, SSH reox/reoxlab OK desde HAL.
- Medición: **media geométrica 1243.08**, 15/15 pruebas, host en
  reposo; nbody 2.2399 s — como Debian base, más rápido que los
  sabores Ubuntu ~2.84 s; arranque userspace 12.247 s; escritura
  secuencial con alta varianza entre reps como en el Lote 1.

### 2.2 LMDE 7 — procedimiento propio (live-installer)

LMDE NO usa `calamares` directo: el icono «Install Linux Mint»
ejecuta `sudo /usr/bin/live-installer`, un frontal propio sobre
Calamares. Orden de páginas distinto: Welcome («Let's go!») →
Language → Timezone → Keyboard → **User account → Installation
Type → Advanced options → Summary** (Usuario ANTES de particiones).

- Live: usuario `mint`, sudo sin contraseña. Lanzar con
  `sudo nohup live-installer >/tmp/installer.log 2>&1 &`.
- Language: English/United States (esta vez; el 26 nov venía
  Spanish/Mexico — depende del arranque). Alt+N no responde;
  Next con el ratón QMP (ventana 804x743+238+10).
- Timezone: GeoIP pone America/New York; hay que elegir
  Mexico City a mano: clic en el campo Zone → se abre el
  desplegable (lista larga) → **PageDown ×2** hasta la sección M
  → clic en la fila «Mexico City». La búsqueda por teclado NO
  funciona en ese desplegable.
- Keyboard: English (US) / Generic 105-key PC por defecto.
- User account: Reox / lmde / reox / reoxlab1 ×2;
  «Require my password to log in» ya marcado (sin autologin).
  Moverse con Tab (Enter no cambia de campo).
- Installation Type: «Automated Installation» (Erase a disk)
  seleccionado; el desplegable Disk aparece vacío: clic en él,
  luego **Enter** para confirmar «vda (42 GB) (/dev/vda)»
  (sin el Enter, Next queda deshabilitado y un clic fuera
  cierra el desplegable sin seleccionar).
- Dos confirmaciones seguidas: «This will delete all the data on
  vda…» (Yes con ratón) y «No partition table was found…»
  (el clic en Yes NO la cierra; **Tab** hasta Yes — el foco pasa
  de No a Yes — y **Enter**).
- Advanced options: «Install the GRUB boot menu on: /dev/vda»
  marcado.
- Summary verificado: en_US, America/Mexico_City, Generic 105-key
  PC - English (US), Reox/reox, autologin disabled, lmde,
  bootloader en /dev/vda, Automated installation on vda (42 GB),
  LVM y cifrado disabled.
- Instalación completa en ~5 min (Copying files + slideshow);
  diálogo «Installation finished» → desanexar sda ANTES de Yes
  (el clic en Yes NO funciona en ese diálogo: Tab + Enter);
  la VM queda en `shut off` tras el reinicio (igual que Sparky);
  `virsh start` arranca del disco.
- Verificación post-instalación: hostname `lmde`, `PRETTY_NAME="LMDE
  7 (gigi)"`, kernel `6.12.48+deb13-amd64`, `/dev/vda3 31G 7.5G 26%
  /` (el layout automático crea vda1 EFI + vda2 swap + vda3 root),
  `/boot/efi/EFI/` con `debian`, zona `America/Mexico_City (CST,
  -0600)`, ssh active, SSH reox/reoxlab OK desde HAL.
- Medición: **media geométrica 1325.26**, 15/15 pruebas, host en
  reposo; nbody 2.243 s; arranque userspace 10.675 s.

### 2.3 SpiralLinux 12.231120 XFCE — Calamares clásico

- Live XFCE: usuario `linux`, sudo sin contraseña. **Ctrl+Alt+T NO
  abre terminal** en este XFCE: Menú (Super) → Favorites →
  «Terminal Emulator».
- Lanzador: `install-debian` (`install-debian.desktop` en el
  escritorio); `sudo nohup install-debian >/tmp/installer.log
  2>&1 &`. Es Calamares clásico (Welcome → Location → Keyboard →
  Partitions → Users → Summary → Install → Finish) y **Alt+N sí
  funciona** aquí (como en Sparky, a diferencia de LMDE).
- Location: GeoIP pone New York; clic en el campo Zone, teclear
  «Mexico City», Enter (el combo clásico sí acepta el texto).
- Keyboard: English (US) / Default, Generic 105-key PC.
- Partitions: disco «vda - 39.99 GiB (/dev/vda)» ya seleccionado.
  El clic en el radio «Erase disk» NO lo selecciona; usar
  **Tab×3 + Espacio** (procedimiento Lote 1). Al elegirlo aparecen
  los desplegables «No Swap» y «btrfs» (la raíz es **btrfs** por
  defecto en SpiralLinux, no ext4) y el preview «After: EFI system
  300.00 MiB FAT32 + Debian (SpiralLinux XFCE) 39.70 GiB Btrfs».
- Users: Reox / reox / spirallinux / reoxlab1 ×2; «Log in
  automatically» desmarcado. Moverse con Tab.
- Summary: America/Mexico_City, English (US), Generic 105-key PC,
  Erase disk /dev/vda, GPT + fat32 300MiB /boot/efi (boot) +
  btrfs 40652MiB root.
- Instalación completa en ~5 min («All done», «Restart now»
  desmarcado): desanexar sda ANTES de Done (Alt+D); Done solo
  cierra el instalador y la sesión live sigue — apagar con
  `virsh shutdown` (abre el diálogo de logout de XFCE; pulsar
  «Shut Down») y luego `virsh start`.
- Verificación post-instalación: hostname `spirallinux`,
  `PRETTY_NAME="Debian GNU/Linux 12 (bookworm)"` (os-release NO
  dice SpiralLinux — la distinción viene de `host.vm_name` y del
  nombre del JSON), kernel `6.5.0-0.deb12.1-amd64`, `/dev/vda2
  40G 5.7G 15% /` (btrfs), `/boot/efi/EFI/` con `boot` y `debian`,
  zona `America/Mexico_City (CST, -0600)`, ssh active, SSH
  reox/reoxlab OK desde HAL.
- **INCIDENCIA (medición 1, DESCARTADA):** el suite escribió
  `debian-20261201.json` con geomean 2750.23 sobre 12 pruebas:
  `cpu-nbody` y `mem-latency` missing y `cpu-build` invalid —
  `stdio.h: No such file or directory`: en Debian 12 el
  metapaquete `gcc` NO instaló `libc6-dev`. Además las pruebas
  de CPU salieron ~20–45 % más lentas que en Sparky/LMDE
  (7zip 1t 5619, openssl 6106) sin carga externa en el host
  (load máx 2.71, nota reposo) — posible throttling térmico del
  portátil tras tres mediciones seguidas, sin evidencia
  registrada (el driver solo muestrea loadavg, no temperatura;
  pendiente del Lote 1). Se instaló `libc6-dev` en el guest,
  se añadió explícito a `suite/install-deps.sh` y se re-midió
  desde cero; la corrida 1 queda documentada aquí y NO entra
  en la tabla.
- **Medición 2 (VÁLIDA): media geométrica 1395.32**, 15/15
  pruebas, host en reposo (49 °C al inicio, load máx 2.44). Los
  valores «lentos» de la corrida 1 se REPRODUCEN (7zip 1t 5635,
  openssl 6093, nbody 2.5406, rand-read-4k 130096): NO era
  throttling térmico — son diferencias reales del stack de
  SpiralLinux/Debian 12: openssl 3.0.22 (vs 3.5.9 en trixie),
  gcc 12.2.0 (vs 14.2.0), fio 3.33, p7zip 26.02 y raíz **btrfs**
  (rand-read 4k ~130k vs ~316k en ext4; sqlite 0.137 s vs 0.086 s
  por el fsync de btrfs). mem-bandwidth 29335 y mem-latency
  41.82 ns idénticos a Sparky/LMDE; arranque userspace 1.666 s.

## 3. Procedimiento Ubiquity (bodhi, linuxlite, trisquel)

(Pendiente de documentar al instalar bodhi: Ubiquity en español,
«Le damos la bienvenida», Español preseleccionado; páginas Teclado →
Tipo de instalación → Discos → Zona horaria → Usuario → Instalando.)

## 4. Procedimiento Gazelle (mxlinux, antix)

(Pendiente de documentar al instalar mxlinux: instalador propio con
pestañas Help/Live Log; páginas Terms of Use → Disco → Progreso →
Config → Usuario → Final; botones Close/Back/Next/Start.)

## 5. Procedimiento debian-installer (bunsenlabs)

(Pendiente: d-i gráfico (newt) a pantalla completa; idioma Español;
`Tab`/`Enter`/flechas. El ISO es live híbrido; verificar si arranca
directo al instalador o a sesión live.)

## 6. Procedimiento refractainstaller (devuan)

(Pendiente: el Nov 26 dejó un mapa completo en
`/home/rixuko/distros/devuan/capturas/` (56 capturas: particiones,
installer-1..10, tz, locale, kbd, grub, usuario, contraseñas).
Seguirlo paso a paso.)

## 7. Post-instalación (igualar al resto del lote)

En el sistema instalado, usuario `reox`, contraseña `reoxlab1`:

    echo reoxlab1 | sudo -S apt-get update
    echo reoxlab1 | sudo -S apt-get install -y openssh-server
    echo reoxlab1 | sudo -S systemctl enable --now ssh
    echo reoxlab1 | sudo -S sh -c 'echo reox:reoxlab | chpasswd'

Verificar desde HAL: `sshpass -p reoxlab ssh reox@<ip>` con
hostname, os-release, `df -h /`, `/boot/efi/EFI/`, `efibootmgr`,
internet y zona horaria America/Mexico_City.

OJO: `os-release` de algunas derivadas NO distingue la distro
(como los sabores de Ubuntu en el Lote 1); la distinción en
resultados viene de `host.vm_name` (y del nombre de fichero `-hal`).
