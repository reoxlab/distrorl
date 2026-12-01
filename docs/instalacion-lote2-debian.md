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
  (`virsh change-media <vm> sda --eject --config`) antes de reiniciar
  — el eject sin `--config` no persiste y `detach-disk` falla en
  cdrom (lección PureOS, §2.4).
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
| sparky, lmde, pureos, q4os, spirallinux, linuxlite | Calamares | §2 (teclado; lanzar como root desde terminal) |
| bodhi, trisquel | Ubiquity (español) | §3 |
| mxlinux, antix | Gazelle (MX/antix installer) | §4 |
| bunsenlabs | debian-installer (newt, gráfico) | §5 |
| devuan | refractainstaller | §6 |

Regla común: usuario `reox`, contraseña de instalación `reoxlab1`
(Calamares/Ubiquity exigen ≥8 caracteres), sin autologin; tras el
primer arranque, `apt-get install -y openssh-server`,
`systemctl enable --now ssh` y `chpasswd` a `reoxlab` (§7).
Zona horaria America/Mexico_City en todas.

## 2. Procedimiento Calamares (sparky, lmde, pureos, q4os, spirallinux, linuxlite)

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
   Done, `virsh change-media <vm> sda --eject --config` (el CDROM es
   sda SATA; OJO: `virsh detach-disk` FALLA en cdrom y el eject sin
   `--config` NO persiste — al reiniciar libvirt reinserta la ISO y
   la VM vuelve a arrancar el live; ver §2.4). Luego Done.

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

### 2.4 PureOS 11 (Crimson) — Calamares + particionado manual + rescate chroot

- Live GNOME: usuario `pureos`, sudo sin contraseña. Al arrancar
  aparece el asistente inicial de GNOME (Welcome, English ✓ United
  States) — matarlo con `pkill -f gnome-initial-setup`.
  **Ctrl+Alt+T NO abre terminal** (abre la búsqueda de Activities):
  terminal vía Super → teclear «terminal» → Enter (nueva ventana
  con Ctrl+Shift+N). Lanzador `pureos-live-installer.desktop`;
  `calamares` en `/usr/bin/calamares`; lanzado con
  `sudo nohup calamares` (sin redirección ni `&`, corre en primer
  plano y bloquea esa terminal). Alt+N SÍ funciona en este
  Calamares (Welcome → Location → Keyboard → Partitions).
- **BLOQUEO del checkbox «Encrypt system» (RESUELTO por vía
  manual):** en Partitions con «Erase disk» seleccionado, «Encrypt
  system» viene MARCADO por defecto y Next queda deshabilitado sin
  passphrase; el cifrado LUKS rompería la metodología. El checkbox
  NO respondió a: clic QMP (203,565), Tab×2+Espacio,
  Shift+Tab×3+Espacio, `xdotool` click, Alt+E, clic en la etiqueta
  (280,565), doble clic, ni Espacio con el foco visiblemente en él
  (verificado con zoom 400% vía ImageMagick: el tick seguía ahí).
  El recuadro visto alrededor de la etiqueta era hover del puntero,
  no foco de teclado. `grep -ri encrypt /etc/calamares/` → sin
  resultados; `grep -ri luks` → solo el módulo `luksbootkeyfile`
  en `settings.conf`. No hay clave de config para el valor por
  defecto. Los clics SÍ llegaron a otros controles (Activities,
  radio Manual), así que el checkbox estaba forzado/no interactivo
  en el modo automático, no es un fallo general del ratón.
- **Solución: particionado manual.** Clic en el radio «Manual
  partitioning» (203,205) → Next por Alt+N (el clic en Next no
  avanzó) → editor manual. Alt+T abre «Create Partition Table» →
  GPT ya seleccionado → Enter. Seleccionar la fila «Free Space»
  (clic), Tab×2 + Espacio abre «Create a Partition». Cadena Tab
  del diálogo (verificada paso a paso): Size → File System →
  Encrypt → Mount Point → FS Label → Flags → Cancel → OK. La
  lista Flags NO está en la cadena Tab: para marcar un flag hay
  que clicar su fila (selecciona) y luego pulsar Espacio.
  - **EFI:** Size 300 MiB (Ctrl+A + teclear 300 — OJO: un
    Ctrl+A+Delete aplicado con el foco en Size borró el 300 y hubo
    que reescribirlo; verificar siempre el foco con captura antes
    de borrar); File System fat32 (tecla F cicla fat12 → fat16 →
    fat32); Mount Point `/boot/efi` (hay que clicar el campo para
    darle foco antes de teclear; el combo ES editable); flag `boot`
    marcado (clic en la fila y=517 + Espacio); Encrypt sin marcar.
  - **Raíz:** Size 40653 MiB (todo el resto, valor por defecto),
    File System btrfs (por defecto de PureOS), Mount Point `/`
    (Tab desde Encrypt), sin flags, Encrypt sin marcar.
  - Summary verificado: GPT en /dev/vda; 300MiB fat32 flag boot,
    mount /boot/efi; 40653MiB btrfs, «Install PureOS on new btrfs
    system partition»; zona America/Mexico_City; English (US);
    sin mención de cifrado/LUKS.
- **Instalación:** Alt+I → diálogo «Continue with installation?»
  → Enter en «Install now» → progreso (1% «Creating new btrfs
  partition on /dev/vda») → **«All done. PureOS 11 has been
  installed» en ~3 min** («Restart now» sin marcar).
- **LECCIÓN CRÍTICA — el eject del CDROM NO es persistente:**
  `virsh detach-disk pureos sda` FALLA («disk device type 'cdrom'
  cannot be detached») y `virsh change-media pureos sda --eject`
  solo expulsa la bandeja en la VM en marcha: al hacer
  destroy + start, libvirt vuelve a insertar la ISO del XML y la
  VM arranca el LIVE otra vez. La forma persistente es
  `virsh change-media <vm> sda --eject --config` (verificado:
  tras él, `domblklist` muestra sda con fuente `-` y la VM
  arranca del disco). **Cómo distinguir live de instalado:**
  GDM muestra «Live session user» (live) frente a «Reox»
  (instalado); la sesión live también enseña el asistente inicial
  y el icono del instalador, así que la pantalla del escritorio
  NO distingue. En este lote, los dos primeros arranques «del
  disco» tras la instalación fueron en realidad la sesión live.
- **BLOQUEO aparente de login (falsa alarma):** todos los intentos
  de login TTY como `reox`/`reoxlab1` y `root`/`reoxlab1` dieron
  «Login incorrect» — porque se tecleaban contra la sesión LIVE
  (el usuario `reox` no existe ahí; getty pide contraseña igual
  para usuarios inexistentes). La contraseña original del
  instalador (`reoxlab1`) nunca llegó a probarse contra el sistema
  instalado.
- **Rescate por chroot (desde el live, con el ISO reinsertado):**
  `sudo mount /dev/vda2 /mnt/rootfs` → la raíz btrfs tiene
  subvolúmenes `@`, `@home`, `@var` (la raíz real es `@`).
  Inspección: `reox:x:1000:1000:Reox:/home/reox:/bin/bash` existe;
  shadow con hash SHA512 válido (no bloqueada). `sudo chroot
  /mnt/rootfs/@ passwd reox` → clave puesta a `reoxlab`
  («password updated successfully»); verificado con
  `crypt.crypt("reoxlab", h)==h` → True. **Defecto del
  instalador: /home/reox NO existía** (`ls /mnt/rootfs/@/home`
  vacío — Calamares creó el usuario sin home): creado a mano
  con skel + `chown -R 1000:1000` sobre el subvolumen @home
  (montado con bind en el chroot, igual que @var, para que apt
  escriba el dpkg en el sitio correcto). **openssh-server en
  chroot:** la resolv.conf instalada es un symlink colgante a
  `../run/systemd/resolve/stub-resolv.conf`; sustituida
  temporalmente por un fichero estático (`nameserver 8.8.8.8` —
  10.0.2.3 NO resolvía `repo.pureos.net`; el live resuelve por
  systemd-resolved a 127.0.0.53). `apt-get update` descargó
  27.2 MB en 3min 20s (136 kB/s); `apt-get install -y
  openssh-server` (1:9.2p1-2+deb12u10) generó las host keys y el
  postinst YA habilitó ssh (symlinks sshd.service y
  multi-user.target.wants/ssh.service). Symlink de resolv.conf
  restaurado tras la instalación. Desmontaje en orden inverso
  (dev/pts, dev, proc, sys, home, var, raíz) + `sync`.
- **Verificación post-instalación (sistema instalado, GDM
  «Reox»):** login TTY `reox`/`reoxlab` OK (`reox@pureos:~$`,
  sin aviso de «No directory»); hostname `pureos`,
  `PRETTY_NAME="PureOS 11 (Crimson)"`, `VERSION_ID="11"`,
  kernel `6.1.0-49-amd64` (Debian 6.1.174-1), `/dev/vda2 40G
  5.2G 14% /` (btrfs), `/boot/efi/EFI/` con `boot` y `PureOS`,
  zona `America/Mexico_City (CST, -0600)`, NTP activo,
  `systemctl is-active ssh` → active, IP 192.168.122.247,
  SSH reox/reoxlab OK desde HAL.
- **Medición: media geométrica 1084.28**, 15/15 pruebas, host en
  reposo (52 °C al inicio tras esperar 60 s desde 62 °C, load máx
  2.61, nota 'reposo', 13 muestras). La más baja del lote hasta
  ahora (Debian 12 + GNOME + btrfs): nbody 2.5397 s (igual que
  SpiralLinux 2.5406 — mismo stack), 7zip 1t 5598.5, openssl
  6097.14, mem-bandwidth 29367, mem-latency 42.8 ns, rand-read-4k
  177724 (mejor que SpiralLinux ~130k pese a ser btrfs en ambas),
  sqlite 0.214 s (rep1 1.068, outlier de primera corrida),
  arranque userspace 8.461 s. Observación: disk-seq-write rep3 =
  1000.0 exacto (posible suelo/timeout del suite); la mediana
  (5657.46) no se ve afectada.
- **INCIDENCIA (corrida 1, abortada):** `install-deps.sh` no
  reconocía PureOS: su os-release trae `ID=pureos` SIN `ID_LIKE`,
  así que el `case` caía en «gestor desconocido» y no instalaba
  ninguna dependencia (la suite habría quedado casi toda
  missing). Se abortó la corrida, se añadió `pureos` a la rama
  apt del `case` (con comentario en español) y se verificó la
  instalación directa en el guest (8/8 herramientas) antes de
  re-medir desde cero. La corrida 2 es la válida.

### 2.5 Q4OS 6 Andromeda (Plasma) — Calamares clásico + perfil Desktop

- Live Plasma: usuario `adminq`, hostname `debian`, sudo sin
  contraseña. Al arrancar, diálogo «Language» (English_American)
  antes del escritorio → Enter. Escritorio con diálogo «Welcome
  screen» (Run Desktop Profiler, Install Applications, etc.) —
  cerrarlo con la X. **Ctrl+Alt+T SÍ abre Konsole** aquí.
  Lanzador `Install Q4OS` en el escritorio; `calamares` en
  `/usr/bin/calamares`; lanzado con `sudo nohup calamares`
  (primer plano, bloquea la terminal). **Alt+N sí funciona**.
- Páginas: Welcome (American English) → Location → Keyboard →
  **Software** → Partitions → Users → Summary → Install → Finish.
- Location: GeoIP ya pone Region America / Zone Mexico City.
- Keyboard: English (US) / Default, Generic 105-key PC.
- **Software (página propia de Q4OS):** «Package Selection» con
  lista Q4OS Desktop / Q4OS Basic / Q4OS Live / Q4OS Pure; Next
  deshabilitado hasta elegir. Elegido **Q4OS Desktop**
  («Recommended for regular users. Full featured Desktop with Web
  Browser, Office Suite and recommended applications set.»). El
  perfil descarga paquetes de red durante la instalación
  (fonts-noto-extra 72.4 MB, Thunderbird 79.5 MB, Chromium
  91.7 MB…): la instalación total tarda ~12 min y la barra se
  queda en 77% mientras el perfil avanza por paquetes.
- Partitions: disco «vda - 40.00 GiB (/dev/vda)», EFI. El clic
  QMP en el radio «Erase disk» SÍ lo selecciona (a diferencia de
  SpiralLinux). Preview: EFI system 300.00 MiB FAT32 +
  Q4OS_Andromeda 30.91 GiB ext4 + **swap 8.80 GiB** («Swap (with
  Hibernate)» por defecto; LMDE también creaba swap, se deja el
  default). **«Encrypt system» SIN marcar** (a diferencia de
  PureOS, aquí viene desmarcado).
- Users: Reox / reox / q4os / reoxlab1 ×2, ✓ en todos los campos;
  «Log in automatically» desmarcado; «Use the same password for
  the administrator account» marcado (root con la misma clave).
  Moverse con Tab.
- Summary verificado: America/Mexico_City, American English (US),
  Generic 105-key PC / English (US), Erase disk /dev/vda, GPT +
  fat32 300MiB /boot/efi (boot) + ext4 31646MiB root + swap
  9011MiB; sin mención de cifrado.
- Instalación: Alt+I instala directo (sin diálogo de
  confirmación); ~12 min hasta «All done. Q4OS Andromeda has
  been installed on your computer» («Restart now» marcado).
  **Eject ANTES de Done:** `virsh change-media q4os sda --eject
  --config` (el eject sin --config no persiste, §2.4). OJO: el
  `dumpxml` en caliente sigue mostrando la ISO (config en vivo);
  el persistente (`--inactive`) ya no la trae. Al pulsar Done la
  VM se APAGA (no reinicia): el live pide «Please remove the
  live-medium… press ENTER» y tras Enter queda en `shut off`;
  arrancar con `virsh start`.
- **Verificación post-instalación:** SDDM con usuario «Reox»,
  «Desktop Session: Plasma (Wayland)»; login TTY `reox`/`reoxlab1`
  OK a la primera (kernel 6.12.118+deb13-amd64). Post-install por
  pasos (el typer parte las tuberías): `sudo apt-get update`
  (repositorios debian trixie + q4os), `sudo apt-get install -y
  openssh-server` (1:10.0p1-7+deb13u4), `sudo systemctl enable
  --now ssh`, `sudo passwd reox` → reoxlab. **sudo NO pide
  contraseña en Q4OS** (el primer sudo fue directo). Verificado:
  hostname `q4os`, os-release `ID=debian` (Q4OS no pone su propio
  ID — la distinción viene de `host.vm_name` y del JSON),
  `PRETTY_NAME="Debian GNU/Linux 13 (trixie)"`,
  `/dev/vda2 31G 8.5G 30% /` (ext4), `/boot/efi/EFI/` con `boot`,
  `debian` y `Q4OS_Andromeda`, zona `America/Mexico_City (CST,
  -0600)`, NTP activo, `systemctl is-active ssh` → active, IP
  192.168.122.248, SSH reox/reoxlab OK desde HAL.
- **Medición: media geométrica 1467.11**, 15/15 pruebas, host en
  reposo (51 °C al inicio, load máx 2.91, nota 'reposo', 11
  muestras). La más alta de la familia Debian hasta ahora: stack
  trixie (gcc 14.2.0, openssl 3.5.9, fio 3.39) + raíz ext4
  (rand-read-4k 302357, rand-write-4k 72057) + Plasma: 7zip 1t
  7092, openssl 11377.07, nbody 2.2433 s (igual que Sparky/LMDE),
  mem-bandwidth 28808, mem-latency 43.8 ns, sqlite 0.087 s,
  arranque userspace 3.836 s (el más rápido del lote). El suite
  escribió `debian-20261201.json` (os-release ID=debian);
  renombrado a `q4os-20261201-hal.json`; la tabla desambigua con
  el vm_name: «Debian GNU/Linux 13 (trixie) (q4os)».

### 2.6 Linux Lite 8.2 — Calamares (NO Ubiquity) + clics QMP desviados

- **Corrección al mapa del lote:** Linux Lite 8.2 NO usa Ubiquity;
  usa **Calamares** vía `/usr/libexec/linuxlite/calamares-prelaunch.sh`
  (`Exec=` de `install-linuxlite.desktop`; `which ubiquity` → exit 1).
  El resumen inicial que la ponía en Ubiquity era erróneo.
- Live XFCE: usuario `linux`, hostname `linux`, kernel
  7.3.0-linuxlite (propio), sudo con contraseña. Diálogo «Lite
  Welcome» con botón verde «INSTALL NOW». **Ctrl+Alt+T SÍ abre
  terminal** («Command Line», prompt con ble.sh). Lanzador
  `sudo nohup /usr/libexec/linuxlite/calamares-prelaunch.sh`
  (primer plano). **Alt+N sí funciona**. Páginas: Welcome
  (American English) → Location → Keyboard → Partitions → Users
  → Summary → Install → Finish (sin página Software).
- **Clics QMP DESVIADOS en esta XFCE:** los clics no caen donde se
  piden (el botón INSTALL NOW no reaccionó; los clics en el campo
  Zone y en su flecha tampoco). Calibración con el mapa: un clic
  enviado a (564,422) cayó en Coyhaique (pin ~615,545) y uno a
  (497,294) en Denver (pin ~565,378) — la correspondencia
  enviado→real no es un offset constante ni una escala simple.
  Vía fiable aquí: **teclado** (Tab, flechas, tecleo con el combo
  enfocado).
- Location: GeoIP pone New York. Para cambiar a Mexico City: Tab
  hasta el combo Zone (queda con borde naranja) → Down (abre la
  lista y mueve a la siguiente zona) → teclear «Mexico City» (la
  búsqueda por teclado del combo salta a la entrada) → Enter.
  La lista se abre y muestra «Mexico City» seleccionada con el
  pin ya en Ciudad de México. El clic en el mapa NO es fiable
  aquí (dos intentos cayeron en Coyhaique y Denver).
- Keyboard: English (US) / Default, Generic 105-key PC.
- Partitions: «Erase disk» viene YA seleccionado; preview EFI
  system 512.00 MiB FAT32 + rootfs 35.55 GiB ext4 + swap 3.95 GiB
  («Swap (no Hibernate)»); **«Encrypt system» sin marcar**.
- Users: Reox / reox / linuxlite / reoxlab1 ×2, ✓ en todos;
  «Log in automatically» desmarcado. (No hay casilla de «misma
  clave para administrador» como en Q4OS.) Moverse con Tab.
- Summary verificado: America/Mexico_City, American English (US),
  Generic 105-key PC / English (US), Erase disk /dev/vda, GPT +
  fat32 512MiB /boot/efi (boot) + ext4 36401MiB root + swap
  4044MiB; sin cifrado.
- Instalación: Alt+I instala directo; ~6 min («Unpacking image
  1/1, file 203359/303485» al 34%, «Configuring locales» al 58%)
  hasta «All done. Linux Lite 8.2 has been installed» («Restart
  now» SIN marcar). **Eject ANTES de Done:**
  `virsh change-media linuxlite sda --eject --config`; Done
  cierra el instalador y deja la sesión live; apagar con
  `virsh destroy` + `virsh start`.
- **Verificación post-instalación:** LightDM con el fondo de
  Linux Lite; login TTY `reox`/`reoxlab1` OK a la primera
  (kernel 7.3.0-linuxlite). Post-install por pasos (el typer
  parte las tuberías): `sudo apt-get update` — **el primer
  intento falló por lock** (`/var/lib/apt/lists/lock` en manos
  del PID 1374, `apt-get update -qq` automático tras el primer
  arranque); esperar a que termine y reintentar. `sudo apt-get
  install -y openssh-server` → **ya estaba instalado**
  (1:10.2p1-2ubuntu3.8). `sudo systemctl enable --now ssh` →
  **falló**: `sshd -t` → «no hostkeys available» (`ls
  /etc/ssh/ssh_host_*` → no existe nada; la imagen trae el
  paquete sin generar las claves). Arreglo: `sudo ssh-keygen -A`
  (RSA ECDSA ED25519) + `sudo systemctl start ssh` → active.
  `sudo passwd reox` → reoxlab. Verificado: hostname
  `linuxlite`, os-release `ID=ubuntu` (Linux Lite no pone su
  propio ID — PRETTY_NAME="Linux Lite 8.2", VERSION 26.04.1 LTS
  Resolute Raccoon, ID_LIKE=debian; la distinción viene de
  `host.vm_name` y del JSON), `/dev/vda2 35G 8.0G 25% /` (ext4),
  `/boot/efi/EFI/` con `BOOT`, `Linux_Lite` y `ubuntu`, zona
  `America/Mexico_City (CST, -0600)`, NTP activo,
  `systemctl is-active ssh` → active, IP 192.168.122.72, SSH
  reox/reoxlab OK desde HAL.
- **Medición: media geométrica 1059.81**, 15/15 pruebas, host en
  reposo (53 °C al inicio tras 6 intentos de enfriamiento desde
  58 °C — hubo que apagar la VM para que bajara; load máx 2.52,
  nota 'reposo', 11 muestras). La más baja de la campaña hasta
  ahora: kernel propio 7.3.0-linuxlite, gcc 15.2.0, openssl 3.5.5,
  XFCE en Wayland: nbody 2.9486 s (lento frente a 2.24 s de las
  trixie), mem-latency 49.67 ns, 7zip 1t 6636.5, openssl 11232.78,
  rand-read-4k 297890, sqlite 0.077 s. **Caveat: arranque
  userspace 32.814 s** (frente a 3.8–12 s en el resto) — una sola
  observación por diseño; puede ser el primer arranque tras la
  instalación (el apt automático corría en segundo plano) y no
  un arranque típico. El suite escribió `ubuntu-20261201.json`
  (os-release ID=ubuntu); renombrado a
  `linuxlite-20261201-hal.json` (el pretty «Linux Lite 8.2» sí
  distingue en la tabla).

## 3. Procedimiento Ubiquity (bodhi, trisquel)

Documentado con Trisquel 12.0 (2026-12-01). Ubiquity 24.04.5trisquel49,
en ingles («Welcome», «Try Trisquel»). Paginas: Welcome → Keyboard →
Updates and other software → Installation type → Where are you? →
Who are you? → Installing. Ventana 804x743 aprox. en pantalla
1280x800; botones abajo a la derecha (Continue/Install Now ≈ 937,577).
Clics con lote2-click.sh, tecleo con type.py, teclas con virsh send-key.

- Welcome: «Try Trisquel» (sesion live); el instalador se lanza desde
  el icono del escritorio. La VM puede quedar parada en «Updates and
  other software» esperando input (CPU time ~128 s, live en reposo):
  NO es un cuelgue, es la pagina 4/7 esperando al usuario.
- Updates: desmarcar «Download updates while installing Trisquel»;
  «Install third-party software» no aparece en Trisquel (libre).
- Installation type: «Erase disk and install Trisquel»
  (preseleccionado); DESMARCAR «Encrypt the new Trisquel installation
  for security» y «Use LVM with the new Trisquel installation»
  (vienen marcadas). «Install Now» — en Trisquel NO pide confirmacion
  de escritura de disco.
- Where are you?: el GeoIP detecta New York. El clic en el mapa NO
  mueve el pin. Teclear en el campo: Ctrl+A, escribir «Mexico» (NO
  «Mexico City»: con el texto completo el autocompletado no ofrece la
  entrada) y elegir «Mexico City Time (Mexico)» del desplegable. OJO:
  tras la instalacion la zona quedo en America/New_York igualmente —
  verificar con `timedatectl` y corregir con
  `timedatectl set-timezone America/Mexico_City` (+ reescribir
  /etc/timezone, que timedatectl no actualiza).
- Who are you?: nombre `Reox`, usuario se autorrellena a `reox`,
  nombre del equipo se autorrellena con el nombre de la VM live
  (queda seleccionado: teclear encima lo reemplaza) → `trisquel`;
  clave `reoxlab1` en ambos campos (avisa «Weak password», se ignora);
  «Require my password to log in» marcado (sin autologin). Enter NO
  avanza de campo: moverse con Tab.
- Installing: copia archivos + descarga paquetes de idioma de la red
  («Retrieving file N of 21», luego «Installing ...»); ~12 min en
  total. Al terminar, dialogo «Installation Complete»: ANTES de
  «Restart Now», `virsh change-media <vm> sda --eject --config`; la VM
  queda en `shut off` (como Sparky) y se arranca con `virsh start`.
- Particionado resultante (Ubiquity): EFI 513M (vda2), / 14.1G ext4
  (vda3, 5.8G libres tras instalar), swap 1.2G (vda4), /home 24.2G
  (vda5). La raiz es mas pequena que en Calamares (39G) pero suficiente
  para la suite.

### 3.1 Trisquel 12.0 Ecne — instalada, verificada y medida 2026-12-01

- Verificacion: hostname `trisquel`, `Trisquel GNU/Linux 12.0 Ecne`,
  kernel 6.8.0-107-generic, gcc 13.3.0, glibc 2.39, python 3.12.3,
  OpenSSL 3.0.13, DE mate, zona America/Mexico_City (CST) tras la
  correccion, BootCurrent 0005 `Trisquel GNU/Linux`, NET-OK, ssh active.
- Medicion: **media geometrica 1256.53**, 15/15 pruebas, host en reposo
  (Package 48-51 °C, loadavg max. 2.66 = la propia VM; 13 muestras).
  Recalculada desde el JSON: 1256.53 identica.

### 3.2 Bodhi 7.0 — instalada y verificada 2026-12-01 (Ubiquity AUTOMÁTICO por preseed)

- Desviación mayor: Bodhi 7.0 arranca directo al asistente de primer uso
  de Moksha/Enlightenment («Language», lista con banderas, botón «Next»),
  sin escritorio. El asistente IGNORA todos los clics de ratón (QMP
  absoluto y relativo, XTest/xdotool, con windowactivate/windowfocus, VT7
  activa o no); solo el teclado mueve el resaltado (flechas Up/Down) pero
  Enter/Space/Tab/Alt+N no avanzan. El asistente es el popup E_Popup
  4194337 (1280x800, a pantalla completa); `enlightenment_remote
  -window-close/-window-kill 4194337` no lo cierra (es modal propio de E).
  El cursor QMP no mueve el puntero X (getmouselocation x:0 y:0); xdotool
  sí lo mueve (XTest) pero los clics no activan nada. NO insistir con el
  ratón en Moksha: ir directo al instalador automático.
- Solución que funcionó: `ubiquity --automatic` con preseed debconf.
  Preseed en `/home/rixuko/bodhi-preseed.cfg` (29 líneas: locale
  en_US.UTF-8, teclado us, zona America/Mexico_City, partman-auto disk
  /dev/vda method regular recipe atomic, confirmaciones partman, usuario
  Reox/reox clave reoxlab1, allow-password-weak, grub /dev/vda,
  download_updates false, use_nonfree false). Servido por HTTP desde HAL
  (`python3 -m http.server 8000` en /home/rixuko; la VM lo alcanza en
  192.168.122.1:8000) y descargado en el live con `curl -o
  /tmp/preseed.cfg`; cargado con `debconf-set-selections
  /tmp/preseed.cfg` (verificado en /var/cache/debconf/config.dat).
  Lanzado en segundo plano: `DISPLAY=:0
  XAUTHORITY=/home/bodhi/.Xauthority sudo -E ubiquity --automatic
  gtk_ui` (el asistente sigue encima, no importa: no hace falta ver ni
  tocar la ventana). Progreso por /var/log/installer/debug + /target
  (6.5G copiados). Duración ~35 min (lento por la red del live). Al
  terminar aparece el diálogo «Installation Complete» (ventana 6291466,
  752x521) — no se puede clicar por el asistente encima; terminar desde
  fuera: `virsh change-media bodhi sda --eject --config` + `virsh
  shutdown` (apagado limpio) + `virsh start`. GRUB verificado antes:
  /target/boot/efi/EFI/ubuntu/ con BOOTX64.CSV, grub.cfg, grubx64.efi,
  mmx64.efi, shimx64.efi; /target/etc/passwd con reox (uid 1000); logs
  copiados a /target/var/log/installer/.
- Particionado resultante (receta atomic): ESP 512M vfat (vda1), / 39.5G
  ext4 (vda2). Sin swap ni /home separados.
- Post-instalación (desviación): el espejo elegido por el instalador,
  mx.archive.ubuntu.com, es INALCANZABLE desde la VM (IPv6 «Network is
  unreachable», IPv4 «connection timed out» 185.125.190.82); los PPAs de
  Bodhi (kelebek333/nvidia-legacy, mozillateam/ppa) también fallan.
  `apt-get install openssh-server` daba «no installation candidate».
  Arreglo: `sed -i 's/mx.archive.ubuntu.com/archive.ubuntu.com/g'
  /etc/apt/sources.list` + mover los .list de launchpad a /tmp (quedando
  solo bodhi-repositories.list) + `apt-get update` (4.68 MB, 978 kB/s) +
  install. La zona quedó bien desde el preseed (America/Mexico_City, sin
  corrección).
- Verificación: hostname `bodhi`, Ubuntu 22.04 LTS (os-release/lsb dicen
  Ubuntu — Bodhi 7.0 es base Ubuntu 22.04; el kernel 5.15.0-78-generic y
  el MOTD dicen Bodhi 7.0), gcc 11.4.0, glibc 2.35, python 3.10.12,
  OpenSSL 3.0.2, DE Moksha (enlightenment.desktop; sesión gráfica no
  iniciada al verificar), zona America/Mexico_City, ESP con grub+shim,
  NET-OK, ssh active, IP 192.168.122.147. efibootmgr no instalado en el
  live ni en el sistema (no se pudo leer BootCurrent; el arranque UEFI
  desde disco quedó probado al reiniciar).
- Medición: **media geométrica 1534.92**, 15/15 pruebas, host en reposo
  (Package 46 °C, loadavg 0.06-0.08 antes; 13 muestras, nota `reposo`).
  Recalculada desde el JSON: 1534.92 idéntica. 6.ª de 24 corridas.
  Nota: el JSON se renombró a `bodhi-20261201-hal.json` (la suite lo
  escribió como `ubuntu-20261201.json` porque el os-release del
  invitado dice Ubuntu 22.04); la tabla lo muestra como «Ubuntu
  22.04 LTS» — es la corrida de Bodhi (única 22.04 del lote).

## 4. Procedimiento Gazelle (mxlinux, antix)

### 4.1 antiX 26.1 — instalada, verificada y medida 2026-12-01 (Gazelle/minstall)

- ISO `antiX-26.1_x64-full.iso` (sha256 verificado). Menú de arranque:
  entrada por defecto «antiX-26.1 x64-full», kernel 5.10 Legacy, init
  Runit; arranca solo en ~60 s o con Enter. Live zzz-icewm (1280x800)
  con icono «Install antiX».
- Clics: el QMP absoluto SÍ funciona en IceWM, pero los iconos del
  escritorio exigen DOBLE clic en una sola invocación
  (`lote2-click.sh <vm> <x> <y> 2`); dos clics sueltos (1 s aparte) son
  demasiado lentos y no abren nada; un clic simple tampoco selecciona.
- Instalador = minstall (Gazelle): pide la clave del usuario live
  (`demo`/`demo`) → «antiX Linux Installer» (pestañas Help/Live Log;
  páginas Terms of Use → Select type → Confirmation → Progress →
  Computer Identity → Localization → Default User → Installation
  complete). Botón Next abajo a la derecha (~985,685); Finish (~975,685).
- Terms of Use: teclado pc105/us ya. Next.
- Select type: «Regular install using the entire disk» (por defecto),
  vda 40.0 GB, Root 100 %, Encrypt desmarcado. Next.
- Confirmation: «Format and use the entire drive» → Start. Progreso:
  «Copying new system» (~20 %); se PAUSA en la página «Create a swap
  file» (marcado, /swap/swap 3072 MB; zram marcado 100 %) con «Paused
  for required operator input» — clicar Next para aceptar los defectos
  (swap FILE, no partición).
- Computer Identity: el nombre viene como «antix1» → cambiar a
  «antix» (el clic deja el cursor en medio del texto: Ctrl+A y teclear).
  Dominio example.dom (se deja).
- Localization: Locale «United States - American English»; Timezone
  America + New York → ciudad Mexico City (clicar el ítem del
  desplegable NO lo tomó; teclear «Mexico City» con el desplegable
  abierto + Enter sí). Formato 12 h.
- Default User: login `reox`, clave `reoxlab1` en ambos campos; cuenta
  root NO habilitada (defecto antiX, desaconsejado); sin autologin.
  Next → instala (97 % Updating initramfs) → «Installation complete»
  → Finish. Después: `virsh change-media <vm> sda --eject --config` +
  `virsh shutdown` + `virsh start`.
- Incidente: el PRIMER arranque tras instalar apagó la VM sola (domain
  not running a los ~75 s); el segundo `virsh start` arrancó bien al
  login SLiM. Causa desconocida; vigilar si se repite.
- Particionado: ESP + / 39G ext4 (vda2, 11G usados) + swap file
  /swap/swap 3G + zram. Sin /home ni swap de partición separados.
- Post-instalación: openssh-server 10.3p1 nosystemd YA venía instalado
  (lo trae el ISO full); sshd ya corría (servicio `sshd` en
  runsvdir → arranca al boot). `apt-get update` lento (29 MB en 5:26,
  91 kB/s; repos repo.antixlinux.com/trixie + ftp.de.debian.org).
  Clave cambiada a `reoxlab`. Zona America/Mexico_City correcta desde
  el instalador. IP 192.168.122.33 (primaria; .34 secundaria residual —
  domifaddr devuelve ambas, el driver prueba .33 primero por `tac`).
- Verificación: hostname `antix`, os-release Debian 13 trixie
  (ID=debian — antiX se reporta como Debian), kernel
  6.6.139-antix.1-amd64-smp (el 5.10 es solo el kernel del live, NO el
  instalado), gcc 14.2.0, glibc 2.41, python 3.13.5, OpenSSL 3.5.7, DE
  zzz-icewm (la suite registra «fluxbox»), ESP con antiX/BOOT/debian,
  NET-OK, ssh active.
- Medición: **media geométrica 3575.01, 12/15 pruebas** (no 15/15). Las
  3 de arranque (sys-boot-kernel/userspace/graphical) quedan «missing»
  («systemd-analyze no disponible»): antiX usa runit, no systemd. La
  geomean 12/15 NO es comparable 1:1 con las de 15/15 — al excluir los
  3 puntajes bajos del arranque, el número se infla. En las 12 pruebas
  comunes no-boot, antiX = 3575.01, 15.ª de 25 (mitad de tabla; rango
  3016–3964). disk-seq-write con mucha varianza entre reps
  [2295.96, 3878.79, 419.33] (mediana 2295.96). Host en reposo (47 °C,
  11 muestras, nota `reposo`). Recalculada desde el JSON: 3575.01
  idéntica. JSON renombrado a `antix-20261201-hal.json` (la suite lo
  escribió como `debian-20261201.json` por el os-release).


(Pendiente de documentar al instalar mxlinux: mismo instalador Gazelle; documentar sus diferencias con antiX.)

## 5. Procedimiento debian-installer (bunsenlabs)

### 5.1 BunsenLabs 13 (Carbon) — instalada, verificada y medida 2026-12-01 (debian-installer gráfico)

- ISO `carbon-1-260211-amd64.hybrid.iso` (sha256 verificado). Menú GRUB
  del live: «Live system (amd64)», «Start installer», etc. Elegir
  «Start installer» (Down x3 + Enter): arranca el debian-installer
  GRÁFICO (GTK, a pantalla completa, 1280x800; NO es newt). Botón
  Continue abajo a la derecha (~1213,780) en todas las páginas; los
  clics QMP funcionan bien.
- Páginas: Select a language (English) → Select your location (lista
  corta; México no está: «other» → continente North America → país
  Mexico) → Configure locales (no hay locale en_MX: base «United
  States - en_US.UTF-8», ya seleccionado) → Configure the keyboard
  (American English) → Detect network hardware (automático) →
  Configure the network: Hostname («debian» preseleccionado → escribir
  «bunsenlabs»; el texto viene seleccionado, teclear lo reemplaza) →
  Domain name (vacío) → Set up users and passwords: Full name «Reox»
  → Username «reox» (autocompletado) → Password «reoxlab1» en ambos
  campos (Tab entre campos) → Configure the clock: zona «Central»
  (= America/Mexico_City) → Partition disks: Guided - use entire disk
  → disco vda 42.9 GB → esquema «All files in one partition» →
  resumen: ESP 1.0 GB (#1), / 39.7 GB ext4 (#2), swap 2.2 GB (#3) →
  «Finish partitioning and write changes to disk» → confirmar «Write
  the changes to disks? Yes» → Install the system (copia) → Configure
  the package manager: proxy HTTP (vacío) → «Installation complete»
  → Continue para reiniciar. Sin preguntas de software ni de GRUB
  (defectos del ISO).
- Antes de Continue (reinicio): `virsh change-media <vm> sda --eject
  --config`. Tras el reinicio la VM quedó apagada (como en antiX, el
  primer arranque tras instalar no se sostuvo); `virsh start` arrancó
  bien al login LightDM (usuario Reox).
- Post-instalación: `apt-get update` limpio (deb.debian.org trixie +
  pkg.bunsenlabs.org carbon, sin errores); openssh-server instalado
  (no venía); `systemctl enable --now ssh` (active); clave cambiada a
  `reoxlab`. Zona America/Mexico_City correcta desde el instalador.
  IP 192.168.122.172 (ens3).
- Verificación: hostname `bunsenlabs`, BunsenLabs GNU/Linux 13
  (Carbon), kernel 6.12.69+deb13-amd64, gcc NO instalado de serie (lo
  pone la suite: 14.2.0), glibc 2.41, python 3.13.5, OpenSSL 3.5.4
  (3.5.9 tras las deps de la suite), DE Openbox (sesiones
  bunsenlabs/lightdm-xsession/openbox), ESP con BOOT/debian, BootCurrent
  0005, NET-OK, ssh active.
- Medición: **media geométrica 1557.97**, 15/15 pruebas, host en reposo
  (49 °C, 11 muestras, nota `reposo`). Recalculada desde el JSON:
  1557.97 idéntica. JSON renombrado a
  `bunsenlabs-20261201-hal.json` (la suite ya lo escribió con ese
  nombre base; solo se añadió el sufijo `-hal`).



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
