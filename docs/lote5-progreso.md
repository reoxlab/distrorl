# Lote 5 — Progreso (familia Arch, 9 distros)

Coordinador 2026-12-03 ~20:30 CST. Repo HAL /home/rixuko/distrorl, dev 3e74cba (Lote 4 cerrado).
Lote 5: endeavouros, archcraft, cachyos, garuda, artix, rebornos, mabox, biglinux, blendos.
Push vía rsync HAL→Magi + push desde Magi.

El Lote 5 se define por familia, como los lotes 2 (Debian), 3 (derivadas
Debian/Ubuntu) y 4 (Fedora/RHEL). Restan 35 distros del catálogo de 82 tras
el Lote 4 (47/82); las 9 de este lote son las basadas en Arch/Manjaro.
Quedan para lotes posteriores 26: aerynos, alpine, anduinos, bazzite,
chimera, deepin, endless, extix, gentoo, holoiso, nitrux, nixos, pearos,
pikaos, porteus, puppy, rhino, sdesk, siduction, slackware, slitaz, solus,
tails, tinycore, vanillaos, void.

ISOs verificadas en Skynet el 2026-12-03 (/mnt/hdd1/distros/<distro>/).
Cada trabajador trae su ISO por LAN a /home/rixuko/distros/<distro>/
(rsync --checksum) y la borra tras medir.

| Distro | ISO | sha256 |
|---|---|---|
| endeavouros | EndeavourOS_Titan-Nova-2026.08.15.iso | `0487f46fe29e0ab2ed153ba874568cc542a0507fb6029f29ad552b36ba447393` |
| archcraft | archcraft-2026.08.01-x86_64.iso | `fb6c2f1b9c6c6659ff7bf1281213f2b3a1930356711d7f5197de1ed3d86349db` |
| cachyos | cachyos-desktop-linux-261122.iso | `d9472167efbfa45a0600aa03e6e60c3a919092d6ee7a0f256c8b92ae6a767376` |
| garuda | garuda-dr460nized-linux-garuda-260819.iso | `3dac6b04225fe9577ea0143a1c712e13316dff26985c2c4417f8c5e4af77f7f7` |
| artix | artix-xfce-openrc-20261102-x86_64.iso | `876e3389b64ef8e801316adf9e41e9ced22c74865d4662c204f269cae1a3691a` |
| rebornos | rebornos_iso-2026.01.22-x86_64.iso | `8042bbd81b0f6ad30b0ad328f4c8c7480fbbfa6dbe0f6924b35c726fa4f99b40` |
| mabox | mabox-linux-26.09-Istredd-260911-linux618.iso | `8fba01109f083c714884d2bbe0e959785659aa7fd3998b4dd7a726eb3fb34607` |
| biglinux | biglinux_2026-10-03_k612.iso | `3c6d02ce37a7564ffd6edead74f2a2640ae93f20d4a7b60a2601217968f90a4f` |
| blendos | blendOS-2026.10.01.iso | `381c6ad0341484902ec268c8f36b96aa8c53975850f4b8dfdaed5fbd055ab2a3` |

Notas por distro (el instalador de todas es Calamares salvo blendOS, que
trae su propio instalador; artix usa OpenRC sin systemd, así que sus 3
pruebas de arranque quedan missing y su geomean es 12/15, no comparable
con las n=15 — mismo caveat que antiX/Devuan/MX/PCLinuxOS):

- **endeavouros** (Titan-Nova 2026.08.15): Calamares; Arch puro + KDE Plasma.
- **archcraft** (2026.08.01): Calamares; Arch + Openbox.
- **cachyos** (261122): Calamares; Arch optimizado + KDE Plasma.
- **garuda** (dr460nized 260819): Calamares; Arch + KDE Plasma (Dragonized).
- **artix** (xfce-openrc 20261102): Calamares; Arch sin systemd (OpenRC).
- **rebornos** (2026.01.22): Calamares; Arch.
- **mabox** (26.09 Istredd, kernel 6.18): Calamares; basada en Manjaro + Openbox.
- **biglinux** (2026-10-03, kernel 6.12): basada en Manjaro.
- **blendos** (2026.10.01): inmutable basada en Arch; instalador propio.

## Hechas y commiteadas (9/9)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| endeavouros Titan-Nova 2026.08.15 | 1713.34 | 78c036b | Calamares offline; Arch puro + KDE Plasma; ext4 sin swap; geomean casi idéntica a Arch (1715.64); seq-read 10893 y rand-read 301k IOPS, los más altos de la campaña |
| archcraft 2026.08.01 | 1019.85 | 02c965f | Calamares; Arch + Openbox; ext4 sin swap; geomean muy por debajo de EndeavourOS (1713.34) por el arranque (userspace 37,5 s) y seq-write 520; seq-read 10039 y rand-read 296k IOPS en el grupo alto |
| cachyos 261122 | 1346.33 | ccbae98 | Calamares; Arch optimizado + KDE Plasma; Btrfs (por defecto, con snapper) sin swap; geomean por debajo de EndeavourOS (1713.34) por el disco (seq-read 5224, rand-read 160k IOPS) y el arranque (userspace 6,08 s); CPU/memoria en el grupo normal |
| garuda Dr460nized 260819 | 811.5 | 27ceb13 | Calamares; Arch + KDE Plasma; Btrfs (por defecto, con snapper) sin swap; geomean la más baja del lote 5 por el arranque (userspace 90,6 s: el target garuda-virtualmachine-guest-config espera al guest-agent 90 s) y el disco (rand-write 17,5k IOPS); CPU/memoria en el grupo normal |
| artix xfce-openrc 20261102 | 3551.99 | 93c6e25 | Calamares; Arch sin systemd (OpenRC); geomean 12/15 NO comparable 1:1 con las n=15 (sin las 3 de arranque); en las 12 pruebas comunes 3551.99, 4.ª del lote 5 (tras EndeavourOS 4004.33, Arch 3696.12 y blendOS 3667.44); seq-read 9225 y rand-read 300969 IOPS en el grupo alto; fio 3.43 compilado desde fuentes (no está en sus repos) |
| rebornos 2026.01.22 | 1393.02 | 76b9a16 | Calamares; Arch; Xfce; ext4 sin swap; geomean 3.ª del lote 5 entre las n=15 (tras EndeavourOS 1713.34 y blendOS 1559.72); rand-read 320861 IOPS el más alto de la campaña; fio 3.43 y 7zip 26.06 compilados desde fuentes (conflicto gcc-libs 15/16 en repos) |
| mabox 26.09 Istredd | 1266.89 | 630e594 | Calamares; Manjaro + Openbox; ext4 sin swap; geomean 5.ª del lote 5 entre las n=15 (tras EndeavourOS 1713.34, blendOS 1559.72, RebornOS 1393.02 y CachyOS 1346.33); rand-read 299936 IOPS en el grupo alto; arranque userspace 2,91 s, de los más rápidos del lote; seq-write 1549 con dispersión alta entre reps |
| biglinux 2026-10-03 | 1035.86 | d05a74c | Calamares; Manjaro + KDE Plasma; Btrfs (zstd:3) sin swap; geomean 6.ª del lote 5 entre las n=15 (tras EndeavourOS 1713.34, blendOS 1559.72, RebornOS 1393.02, CachyOS 1346.33 y Mabox 1266.89); disco el más lento del lote salvo garuda en rand-write (seq-read 4971, rand-read 148k IOPS, seq-write 1156); re-medición limpia tras una corrida contaminada por carga del host (405.52, no commiteada) |
| blendos 2026.10.01 | 1559.72 | 6174275 | Instalador propio; inmutable basada en Arch + GNOME; ext4 sin swap; geomean 2.ª del lote 5 entre las n=15 (tras EndeavourOS 1713.34); CPU en el grupo alto (7zip-mt 30959, el más alto del lote); disco medio-alto en secuencial (seq-read 9570, seq-write 4267) y bajo en aleatorio (rand-read 186k IOPS); arranque rápido (kernel 0,95 s, userspace 2,81 s); re-medición limpia tras una 1.ª corrida 8/15 (gestor desconocido + /usr de solo lectura; no commiteada) |

## En curso

- **endeavouros Titan-Nova 2026.08.15** (20261203): MEDIDA 2026-12-03 ~21:10, geomean 1713.34 (15/15).
  Instalación Calamares offline (~5 min de copia): idioma español de México (México), zona
  America/Mexico City (auto-detectada, Mexico City), teclado Spanish (Latin American)/Default,
  bootloader systemd-boot (predeterminado), Borrar disco /dev/vda (GPT: EFI 2.00 GiB FAT32 +
  endeavouros 38.00 GiB ext4, No swap, sin cifrar), usuario reox/reox, hostname endeavouros,
  contraseña reoxlab (con «Reuse user password as root password»), sin inicio automático.
  Kernel 7.1.8-arch1-3, gcc 16.2.1, glibc 2.44, python 3.14.10, OpenSSL 4.1.1, p7zip 26.06,
  fio 3.43, sysbench 1.0.20, DE Plasma (Wayland en SDDM).
  ISO EndeavourOS_Titan-Nova-2026.08.15.iso (3.898.638.336 B) traída de Skynet por LAN a
  /home/rixuko/distros/endeavouros/ (rsync --checksum); sha256
  0487f46fe29e0ab2ed153ba874568cc542a0507fb6029f29ad552b36ba447393 verificado en HAL;
  ISO borrada de HAL tras medir (40G libres).
  Medianas: 7zip-1t 7146,0 MIPS, 7zip-mt 30435,0 MIPS, build 0,07 s, openssl 11672,79 MB/s,
  nbody 2,8349 s, mem-bw 29207,65 MiB/s, mem-lat 45,26 ns, seq-read 10893,62 MiB/s (reps
  10893/11130/7876), seq-write 3806,69 MiB/s (reps 3806/229/4000: rep 2 anómala 229,08),
  rand-read 301661,68 IOPS, rand-write 120139,32 IOPS, sqlite 0,073 s, boot kernel 0,531 s,
  userspace 3,205 s, graphical 3,103 s. Host: Package 49 C antes, carga antes 0,14/0,57/0,49,
  máx durante 2,09/1,07/0,72, reposo (11 muestras, temp registrada en el JSON).
  Caveats: geomean 1713.34 prácticamente idéntica a Arch Linux 1715.64 (−0,13%) y por debajo de
  Manjaro 1802.35; seq-read 10893,62 el más alto de la campaña (supera a centosstream 9941);
  rand-read 301661,68 IOPS el más alto de la campaña; rand-write 120139,32 en el grupo alto;
  disco en el grupo alto (ext4 sin lastre CoW, como las XFS de RHEL); boot kernel 0,531 s,
  userspace 3,205 s (initrd 1,618 s, total 5,355 s); openssl 11672 con AES-NI; mem-bw 29207 y
  mem-lat 45,26 en el grupo normal; sqlite 0,073 normal; nbody 2,8349 normal.
  Incidencias: (1) los clics QMP con la fórmula directa (divisor 800) caen en la Y pedida, pero
  las estimaciones visuales salían ~40 px altas: calibrado con visual_grounding (cursor real y
  botón Siguiente en 1056,734); el primer clic en «Start the Installer» abrió el diálogo de
  resolución por error de puntería; (2) «Start the Installer» abre «Choose installation
  method»: Offline (KDE, sin internet, sin actualizaciones durante la instalación); (3) los
  campos de usuario venían pre-rellenados (login «reox», hostname «reox-ubuntu2604pc»): hay que
  borrar con Ctrl+A + Supr antes de teclear (primer intento: login «reoxreox» y hostname
  «reox-ubuntu2604pcendeavouros»); (4) «virsh detach-disk endeavouros sda --config» falla
  («disk device type cdrom cannot be detached»): se expulsó el medio con «virsh change-media
  endeavouros sda --eject --live --config»; OJO: expulsar el CD en caliente rompe la sesión
  live (squashfs ilegible: errores SQUASHFS en TTY3, atajos globales y ACPI dejan de
  responder) — no expulsar hasta terminar con la sesión live; (5) «Hecho» con «Reiniciar
  ahora» marcado cerró Calamares sin reiniciar; tampoco respondieron «virsh shutdown», «virsh
  reboot», Ctrl+Alt+Supr, Alt+F2, Alt+Espacio ni Super (sesión live degradada por el eject);
  SysRq REISUB no reinició; se apagó con «virsh destroy» + «virsh start» y arrancó el sistema
  instalado (systemd-boot, SDDM Plasma Wayland); (6) openssh-server SÍ viene instalado pero
  sshd inactivo: «sudo systemctl enable --now sshd» (sudo pide contraseña; el driver usa
  «echo reoxlab | sudo -S»); (7) la IP del guest es 192.168.122.213; (8) SDDM muestra
  «Sesión de escritorio: Plasma (Wayland)»; (9) type-es.py ampliado con mapa latam verificado
  en symbols/latam (+, *, ^ tecla muerta, | AltGr+1, backslash, ¡, ¿, ñ, ç); el tecleo de
  «reoxlab» y de comandos con «-» funcionó; para pipes seguir usando SSH desde HAL; (10)
  seq-write rep 2 anómala (229,08 MiB/s frente a 3806/4000): mediana robusta 3806,69.
  Trabajo previo: hal-define.py ya traía endeavouros en LOTES_5 (ISO y CDROM SATA); helpers en
  /home/rixuko/distros/endeavouros/ (shot.sh, key.sh, click.sh, type-es.py nuevos; click.sh con
  calibración por visual_grounding; type.sh y click.sh viejos del 26 nov sustituidos);
  install-deps.sh NO necesitó cambios (el caso pacman ya cubre Arch/ID_LIKE arch; pacman
  instaló gcc/make/p7zip/fio/sysbench/openssl/git/python); la sesión del 26 nov dejó capturas
  de referencia en capturas/ y capturas/post/ (instalación completa de prueba).

- **archcraft 2026.08.01** (20261203): MEDIDA 2026-12-03 ~21:53, geomean 1019.85 (15/15).
  Instalación Calamares (~7 min de copia): idioma español de México (México),
  zona America/Mexico City (auto-detectada), teclado Spanish (Latin American)/Default,
  Desktop Openbox (no «Everything», que instalaría todos los WMs), Borrar disco
  /dev/vda (GPT: EFI 512.00 MiB FAT32 + Archcraft 39.50 GiB ext4, No swap, sin
  cifrar), usuario reox/reox, hostname archcraft, contraseña reoxlab (misma para
  admin), sin inicio automático.
  Kernel 7.1.5-arch1-2, gcc 16.2.1, glibc 2.44, python 3.14.10, OpenSSL 4.1.1, p7zip 26.06,
  fio 3.43, sysbench 1.0.20, DE Openbox (LightDM, sesión Openbox).
  ISO archcraft-2026.08.01-x86_64.iso (3.734.601.728 B) traída de Skynet por LAN a
  /home/rixuko/distros/archcraft/ (rsync --checksum); sha256
  fb6c2f1b9c6c6659ff7bf1281213f2b3a1930356711d7f5197de1ed3d86349db verificado en HAL;
  ISO borrada de HAL tras medir.
  Medianas: 7zip-1t 7111,5 MIPS, 7zip-mt 30267,5 MIPS, build 0,069 s, openssl 11631,0 MB/s,
  nbody 2,8364 s, mem-bw 29203,13 MiB/s, mem-lat 44,09 ns, seq-read 10039,21 MiB/s (reps
  10448/9309/10039), seq-write 520,59 MiB/s (reps 520/3984/394: muy dispersas),
  rand-read 296207,91 IOPS, rand-write 123652,83 IOPS, sqlite 0,073 s, boot kernel 1,176 s,
  userspace 37,509 s, graphical 37,509 s. Host: Package 51 C antes, carga antes 0,27/0,45/0,54,
  máx durante 2,39/1,09/0,79, reposo (11 muestras, temp registrada en el JSON).
  Caveats: geomean 1019.85 muy por debajo de EndeavourOS 1713.34 (−40,5%) y de Arch
  1715.64; el lastre es el arranque: userspace y graphical 37,509 s (frente a 3,205/3,103 s
  en EndeavourOS; arranque total 38,686 s, una sola observación por diseño) y seq-write
  520,59 (frente a 3806,69 en EndeavourOS, con reps muy dispersas); el resto en el grupo
  normal/alto: seq-read 10039, rand-read 296k IOPS, rand-write 123k, mem-bw 29203,
  openssl 11631, 7zip-mt 30267, nbody 2,8364, sqlite 0,073.
  Incidencias: (1) con picom (compositor) activo, `virsh screenshot` NO muestra el
  contenido de las ventanas (solo marcos y fondo): el teclado parecía muerto (ni send-key
  QMP, ni virsh send-key, ni input-send-event, ni Ctrl+Alt+F2, ni hold-time 500 ms) y el
  terminal no mostraba prompt, pero el teclado SÍ funcionaba (teclear `firefox`/`thunar`
  abría las apps); `pkill picom` en la sesión live devolvió la visibilidad completa —
  en Archcraft, matar picom antes de trabajar por capturas; (2) la sesión live arranca
  con teclado US: type-es.py (mapa español) tecleaba `-` como `/` (`--info` → `//info`);
  se fijó con `setxkbmap es` en la sesión live y el mapa español funcionó (`a-b/c_d.e`
  exacto); (3) los desplegables Qt NO se abren con clic normal (pulsar+soltar cierra el
  popup sin elegir): hay que pulsar, arrastrar hasta el elemento y soltar (helper nuevo
  `drag.sh`); el primer intento eligió euskara por error de puntería en Y y se repitió
  con visual_grounding (fila español de México en 764,286); las estimaciones visuales
  propias salen decenas de px desviadas en Y: usar visual_grounding para objetivos
  pequeños; (4) en Usuarios, Calamares deriva el login del nombre completo: al corregir
  el nombre a «reox», el login pasó solo de «reoxlab» a «reox»; rellenar campo a campo con
  verificación; (5) sudo en el live es sin contraseña (`SUDO_OK`); en el instalado pide
  contraseña (reoxlab); el primer intento falló porque el comando `ip -brief addr`
  tecleado mientras sudo esperaba contraseña se tragó como contraseña («You gotta go
  owwwww!»); segundo intento con reoxlab OK; openssh-server venía instalado:
  `sudo systemctl enable --now sshd`; IP del guest 192.168.122.20; (6) tras «Hecho» se
  apagó con `virsh destroy` y se expulsó el CD en frío con `change-media --eject --config`
  (sin `detach-disk`); arranque limpio al login LightDM (reox, sesión Openbox); (7) el
  driver escribió el JSON como `archcraft-20261203.json`; se renombró a
  `archcraft-20261203-hal.json` (convenio del lote) y se regeneró la tabla (49 corridas,
  sin cambios); geomean verificada a mano con la fórmula (1019.85); (8) `git pull` en HAL
  falla (la llave rixuko de HAL no está registrada en Gitea, Permission denied); el
  remoto se verificó desde Magi (dev en 0c5f8bf) y el repo local ya estaba en ese commit;
  el push va por rsync HAL→Magi como en el resto del lote; (9) se añadió un teclado USB
  HID a la definición de la VM (`input keyboard bus usb`, además del PS/2) durante el
  diagnóstico del teclado; no afecta a la medición.
  Trabajo previo: helpers en /home/rixuko/distros/archcraft/ (shot.sh, key.sh, click.sh,
  type-es.py copiados de endeavouros con el dominio cambiado; nuevos key2.sh, drag.sh,
  rclick.sh, chord.sh); install-deps.sh NO necesitó cambios (el caso pacman ya cubre
  Arch/ID_LIKE arch; pacman instaló gcc/make/p7zip/fio/sysbench/openssl/git/python).

- **cachyos 261122** (20261203): MEDIDA 2026-12-03 ~22:25, geomean 1346.33 (15/15).
  Instalación Calamares (~9 min, descarga paquetes de los espejos): idioma español de
  México (México), zona America/Mexico City (auto-detectada), teclado Spanish (Latin
  American)/Default, bootloader Limine (predeterminado), Desktop Plasma Desktop,
  paquetes por defecto (CachyOS Packages, shell config, Base-devel + Common,
  KDE-Desktop), Borrar disco /dev/vda (GPT: Boot 4.00 GiB FAT32 + CachyOS 36.00 GiB
  Btrfs, sin swap, sin cifrar), usuario reox/reox, hostname cachyos, contraseña reoxlab
  (misma para admin), sin inicio automático.
  Kernel 7.3.7-2-cachyos, gcc 16.2.1, glibc 2.44, python 3.14.10, OpenSSL 4.1.1, p7zip 26.06,
  fio 3.43, sysbench 1.0.20, DE Plasma 6.8.3 (KWin Wayland), shell fish 4.9.3.
  ISO cachyos-desktop-linux-261122.iso (3.230.695.424 B) traída de Skynet por LAN a
  /home/rixuko/distros/cachyos/ (rsync --checksum); sha256
  d9472167efbfa45a0600aa03e6e60c3a919092d6ee7a0f256c8b92ae6a767376 verificado en HAL;
  ISO borrada de HAL tras medir.
  Medianas: 7zip-1t 7044,5 MIPS, 7zip-mt 29493,5 MIPS, build 0,064 s, openssl 11659,62 MB/s,
  nbody 2,8417 s, mem-bw 29068,19 MiB/s, mem-lat 46,54 ns, seq-read 5224,49 MiB/s (reps
  4718/5535/5224), seq-write 3424,75 MiB/s (reps 3953/531/3424: rep 2 anómala 531,12),
  rand-read 160725,94 IOPS, rand-write 47932,71 IOPS, sqlite 0,067 s, boot kernel 0,535 s,
  userspace 6,081 s, graphical 6,079 s. Host: Package 47 C antes, carga antes 0,08/0,18/0,36,
  máx durante 2,37/1,06/0,68, reposo (12 muestras, temp registrada en el JSON).
  Caveats: geomean 1346.33 por debajo de EndeavourOS 1713.34 (−21,4%) y de Arch
  1715.64; el lastre es el disco: seq-read 5224,49 (frente a 10893 en EndeavourOS),
  rand-read 160725 IOPS (frente a 301661) y rand-write 47932 (frente a 120139) — la
  diferencia coincide con el cambio de ext4 (EndeavourOS) a Btrfs (CachyOS, por defecto
  con snapper); el arranque total 14,291 s (firmware 1,284 + loader Limine 5,160 +
  kernel 0,535 + initrd 1,229 + userspace 6,081) con userspace 6,081 s; el resto en el
  grupo normal: 7zip-1t 7044, 7zip-mt 29493, openssl 11659, mem-bw 29068, nbody 2,8417,
  sqlite 0,067.
  Incidencias: (1) al lanzar el instalador, Calamares avisa «You are using an older
  version of CachyOS ISO, please consider using latest version for installations»
  (diálogo «Calamares install type», OK para seguir); la ISO es la fijada por el lote;
  (2) el clic en «Instalar» del resumen no avanzó a la primera (estimación visual ~40 px
  alta en Y, lección conocida): calibrado con visual_grounding (Instalar en 1032,709;
  «Install Now» en 736,437); (3) UFW viene ACTIVO por defecto (deny incoming, solo KDE
  Connect 1714:1764 permitido): sshd instalado pero disabled/inactivo y, tras
  `systemctl enable --now sshd`, el puerto 22 seguía sin responder (ping OK, TCP/22
  timeout, sin firewalld); se abrió con `sudo ufw allow ssh` — en CachyOS, habilitar
  sshd NO basta, hay que abrir el puerto en UFW; (4) el driver falló al traer el JSON:
  el `ls` de fish en CachyOS devuelve salida con colores e iconos incluso por SSH no
  interactivo, así que `ls ~/distrorl/resultados/*.json` contaminó la ruta con escapes
  ANSI y el scp falló («ERROR: scp del JSON»); el JSON existía en el guest con las 15
  pruebas; se trajo por ruta explícita, se mergeó el host a mano (`merge-host.py`, 12
  muestras, reposo) y se apagó la VM por SSH; el driver NO llegó a apagar la VM ni a
  correr aggregate.py (se hizo a mano); (5) el driver escribió el JSON como
  `cachyos-20261203.json`; se renombró a `cachyos-20261203-hal.json` (convenio del lote)
  y se regeneró la tabla (50 corridas); geomean verificada por aggregate.py (1346.33);
  (6) `git pull` en HAL falla (llave no registrada en Gitea); remoto verificado desde
  Magi (dev en 22062ba) y repo local ya en ese commit; push por rsync HAL→Magi.
  Trabajo previo: hal-define.py ya traía cachyos en LOTES_5 (ISO y CDROM SATA); helpers
  en /home/rixuko/distros/cachyos/ (shot.sh, key.sh, click.sh, drag.sh, type-es.py
  copiados de archcraft con el dominio cambiado); install-deps.sh NO necesitó cambios
  (el caso pacman ya cubre Arch/ID_LIKE arch; pacman instaló
  gcc/make/p7zip/fio/sysbench/openssl/git/python).

- **garuda Dr460nized 260819** (20261203): MEDIDA 2026-12-03 ~22:50, geomean 811.5 (15/15).
  Instalación Calamares (~4 min de copia): idioma español de México (México),
  zona America/Mexico City, teclado Spanish (Latin American)/Default, Borrar disco
  /dev/vda (GPT: EFI 300.00 MiB FAT32 + Garuda 39.71 GiB Btrfs, No swap, sin
  cifrar), usuario reox/reox, hostname garuda, contraseña reoxlab (misma para
  admin), sin actualizaciones durante la instalación.
  Kernel 7.2.0-1-garuda, gcc 16.2.1, glibc 2.44, python 3.14.10, OpenSSL 4.1.1,
  p7zip 26.06, fio 3.43, sysbench 1.0.20, DE Plasma 6.7.4 (KWin Wayland), shell
  fish 4.8.1 (cambiado a bash para el usuario reox antes de medir).
  ISO garuda-dr460nized-linux-garuda-260819.iso (3.559.471.104 B) traída de Skynet
  por LAN a /home/rixuko/distros/garuda/ (rsync --checksum); sha256
  3dac6b04225fe9577ea0143a1c712e13316dff26985c2c4417f8c5e4af77f7f7 verificado en
  HAL; ISO borrada de HAL tras medir.
  Medianas: 7zip-1t 6905,0 MIPS, 7zip-mt 27419,0 MIPS, build 0,07 s, openssl
  11590,47 MB/s, nbody 2,8713 s, mem-bw 29060,91 MiB/s, mem-lat 45,46 ns (rep 1
  anómala 71,71), seq-read 5145,73 MiB/s (reps 4946/5145/5657), seq-write 1612,6
  MiB/s (reps 1703/373/1612: rep 2 anómala 373,86), rand-read 135755,57 IOPS,
  rand-write 17499,6 IOPS, sqlite 0,072 s, boot kernel 0,534 s, userspace 90,615 s,
  graphical 90,615 s. Host: Package 52 C antes, carga antes 0,85/0,84/0,72,
  máx durante 2,81/1,5/1,03, reposo (14 muestras).
  Caveats: geomean 811.5 la más baja del lote 5 hasta ahora, por debajo de
  EndeavourOS 1713.34 (−52,6%), de CachyOS 1346.33 y de Archcraft 1019.85; el
  lastre es el arranque: userspace y graphical 90,615 s (arranque total
  1 min 32,8 s) — causa verificada: garuda-virtualmachine-guest-config.target
  (WantedBy multi-user.target) quiere qemu-guest-agent.service, que espera el
  dispositivo virtio-serial org.qemu.guest_agent.0 que la definición VM no
  provee; timeout de 90 s; reproducido en un segundo arranque (90,855 s);
  el resto del arranque es normal (kernel 0,534 s, initrd 1,656 s). También
  lastra el disco: rand-write 17499,6 IOPS (frente a 120139 en EndeavourOS y
  47932 en CachyOS) y seq-read 5145,73 — Btrfs por defecto con snapper, como
  CachyOS; el resto en el grupo normal: 7zip-1t 6905, 7zip-mt 27419, openssl
  11590, mem-bw 29060, nbody 2,8713, sqlite 0,072.
  Incidencias: (1) el desplegable de idioma no se abre con clic normal (solo lo
  enfoca); el salto por teclado («espa») llegó a «español de España» y las
  flechas recorren variantes; la lista real de Garuda solo tiene 4 variantes de
  español (España, Argentina, México, Puerto Rico); se abrió con Alt+Abajo y se
  eligió «español de México (México)» con clic calibrado por visual_grounding;
  (2) la zona venía en New York (auto-detectada): el desplegable de Zona se
  abrió con Alt+Abajo y se eligió «Mexico City»; (3) el clic en «Siguiente»
  con la estimación visual (946,731) no avanzó; calibrado con visual_grounding
  (centro real 996,738); (4) en Usuarios, Calamares derivó el hostname
  «reox-ubuntu2604pc» del nombre: se corrigió a «garuda» con Ctrl+A + Supr
  antes de teclear; (5) al primer arranque, el Asistente de Configuración de
  Garuda pide aplicar las actualizaciones iniciales: se rechazó con Cancelar y
  luego Aceptar en «Before you go» (sin actualizar; el asistente puede
  relanzarse desde Rani); (6) la sesión usa Wayland: «setxkbmap es» avisa
  «Running setxkbmap against an Xwayland server»; el mapa español de type-es.py
  funcionó igual (verificado «a-b» y «a/b|c_d.e» exactos); (7) openssh-server SÍ
  viene instalado (10.5p1-1) pero sshd inactivo: «sudo systemctl enable --now
  sshd»; UFW NO está instalado en Garuda (sin bloqueo como en CachyOS); IP del
  guest 192.168.122.233; (8) el shell por defecto es fish 4.8.1: para evitar el
  fallo de CachyOS (el «ls» de fish con colores/iconos contamina la ruta del
  JSON), se cambió el shell de reox a bash con «chsh -s /bin/bash reox» antes
  de medir; el driver completó el ciclo entero sin intervención (JSON traído,
  host mergeado, VM apagada, aggregate corrido); (9) el driver escribió el JSON
  como «garuda-20261203.json»; se renombró a «garuda-20261203-hal.json»
  (convenio del lote) y se regeneró la tabla (51 corridas); geomean verificada
  a mano con la fórmula (811.5); (10) «git pull» en HAL falla (llave no
  registrada en Gitea); remoto verificado desde Magi (dev en 917cb0f) y repo
  local ya en ese commit; push por rsync HAL→Magi.
  Trabajo previo: hal-define.py ya traía garuda en LOTES_5 (ISO y CDROM SATA);
  helpers en /home/rixuko/distros/garuda/ (shot.sh, key.sh, click.sh, drag.sh,
  type-es.py copiados de cachyos con el dominio cambiado); install-deps.sh NO
  necesitó cambios (el caso pacman ya cubre Arch/ID_LIKE arch; pacman instaló
  gcc/make/p7zip/fio/sysbench/openssl/git/python); la sesión del 26 nov dejó
  capturas de referencia en ~/distros/garuda/ (01-29) y post/.

- **artix xfce-openrc 20261102** (20261203): MEDIDA 2026-12-03 ~23:23, geomean 3551.99 (12/15).
  Instalación Calamares (~4 min de copia): idioma español de México (México),
  zona America/Mexico City (auto-detectada), teclado Spanish (Latin American)/Default,
  Borrar disco /dev/vda (MSDOS: EFI 300 MiB FAT32 /boot/efi + Artix 30.91 GiB ext4
  + swap 8.80 GiB, sin cifrar), usuario reox/reox, hostname artix, contraseña
  reoxlab (misma para admin), sin actualizaciones durante la instalación.
  Kernel 7.2.11-artix1-1, gcc 16.2.1, glibc 2.44, python 3.14.10, OpenSSL 4.1.1,
  p7zip 26.06, fio 3.43 (compilado desde fuentes, ver incidencias), sysbench 1.0.20,
  DE Xfce (xfce-wayland según env), shell bash por defecto.
  ISO artix-xfce-openrc-20261102-x86_64.iso (2.232.604.672 B) traída de Skynet por
  LAN a /home/rixuko/distros/artix/ (rsync --checksum); sha256
  876e3389b64ef8e801316adf9e41e9ced22c74865d4662c204f269cae1a3691a verificado en
  HAL; ISO borrada de HAL tras medir.
  Medianas: 7zip-1t 7132,0 MIPS, 7zip-mt 29933,5 MIPS, build 0,069 s, openssl
  11651,85 MB/s, nbody 2,8336 s, mem-bw 29258,47 MiB/s, mem-lat 48,6 ns,
  seq-read 9225,22 MiB/s, seq-write 3835,21 MiB/s (reps 4338/3835/290: rep 3
  anómala 290,83), rand-read 300969,0 IOPS, rand-write 70715,94 IOPS (reps
  124652/50753/70715: dispersión alta entre reps), sqlite 0,143 s (rep 1 anómala
  0,976); arranque missing (sin systemd). Host: Package 50 C antes, carga antes
  0,52/0,55/0,65, máx durante 2,43/1,18/0,9, reposo (12 muestras).
  Caveats: geomean 3551.99 es 12/15 y NO es comparable 1:1 con las n=15: al
  excluir las 3 pruebas de arranque la geomean sube mecánicamente (mismo caveat
  que antiX/Devuan/MX Linux/PCLinuxOS del lote 2); en las 12 pruebas comunes la
  geomean recalculada es 3551.99, 3.ª de 6 entre las Arch del lote 5 + Arch
  (EndeavourOS 4004.33, Arch 3696.12, Artix 3551.99, Archcraft 3379.81, CachyOS
  3307.13, Garuda 2754.89); CPU/memoria en el grupo normal-alto; disco en el
  grupo alto (seq-read 9225, rand-read 300969 IOPS, cerca de EndeavourOS);
  seq-write y rand-write con dispersión alta entre reps (medianas robustas);
  sqlite 0,143 normal-alto.
  Incidencias: (1) 1.ª corrida INVÁLIDA (2/15, solo openssl y sqlite):
  install-deps.sh no reconocía Artix (ID=artix SIN ID_LIKE) y salía con
  «gestor desconocido»; (2) 2.ª corrida INVÁLIDA (2/15): fio no existe en
  ningún repo de Artix (system/world/galaxy/lib32, verificado con pacman -Ss
  fio) y el pacman -Sy conjunto abortó TODA la transacción (gcc/make/7z/
  sysbench quedaron MISSING); (3) arreglo en install-deps.sh (commits 8a7ab63
  y 76f5435): caso artix explícito a pacman + fio 3.43 compilado desde el
  tarball oficial de brick.kernel.dk con --disable-native (para no sesgar el
  harness con -march=native); libaio ya viene en el sistema base y da el
  motor que usa la suite (verificado motor libaio y JSON de una prueba
  randread); la 3.ª corrida salió completa (12/15); (4) el doble clic en el
  icono «Install Artix» con dos click.sh no abre el instalador (intervalo
  entre clics demasiado largo); Calamares se lanzó desde terminal («sudo
  calamares»); (5) el desplegable de idioma no se abre con clic normal; se
  abrió con Alt+Abajo (chord.sh) y se eligió «español de México (México)»
  con clic calibrado por visual_grounding; (6) en Usuarios el primer
  rellenado salió mal (nombre «artix», login «artix», hostname
  «artix-ubuntu2604pc», contraseñas sin coincidir): se corrigió campo a campo
  con coordenadas de visual_grounding y Ctrl+A antes de teclear; (7) la
  sesión live arranca con teclado US: «setxkbmap es» en terminal antes de
  instalar; (8) openssh-server SÍ viene instalado pero sshd inactivo:
  «sudo rc-update add sshd default; sudo rc-service sshd start» (OpenRC, no
  systemctl: systemctl no existe en Artix); UFW no instalado; IP del guest
  192.168.122.220; shell bash por defecto (sin el problema fish de
  Garuda/CachyOS); (9) el driver escribió el JSON como «artix-20261203.json»;
  se renombró a «artix-20261203-hal.json» (convenio del lote) y se regeneró
  la tabla (52 corridas); geomean verificada a mano con la fórmula (3551.99).
  Trabajo previo: hal-define.py ya traía artix en LOTES_5 (ISO y CDROM SATA);
  helpers en /home/rixuko/distros/artix/ (shot.sh, key.sh, click.sh, drag.sh,
  chord.sh, type-es.py adaptados de garuda a 1024x768); install-deps.sh SÍ
  necesitó cambios (ver incidencias); la sesión del 26 nov dejó capturas de
  referencia en capturas/ y post/ (instalación completa de prueba; la VM de
  entonces ya no existía).

- **rebornos 2026.01.22** (20261203): MEDIDA 2026-12-03 ~23:59, geomean 1393.02 (15/15).
  Instalación con el instalador RebornOS 2026.03.01 (Calamares; sin páginas
  Desktops/WMs ni Advanced: instala Xfce por defecto; ~5 min de copia):
  idioma español de México (México), zona America/Mexico City
  (auto-detectada), teclado Spanish (Latin American)/Default, bootloader
  GRUB (predeterminado), Borrar disco /dev/vda (GPT: EFI 300 MiB FAT32 +
  RebornOS 39.71 GiB ext4, No swap, sin cifrar), usuario reox/reox,
  hostname rebornos, contraseña reoxlab (misma para admin), sin
  actualizaciones durante la instalación.
  Kernel 6.12.66-1-lts, gcc 15.2.1, glibc 2.42, python 3.14.2, OpenSSL 3.6.0,
  p7zip 26.06 y fio 3.43 (compilados desde fuentes, ver incidencias),
  sysbench 1.0.20, DE Xfce (xfce-wayland según env), shell bash por defecto.
  ISO rebornos_iso-2026.01.22-x86_64.iso (4.065.820.672 B) traída de Skynet
  por LAN a /home/rixuko/distros/rebornos/ (rsync --checksum); sha256
  8042bbd81b0f6ad30b0ad328f4c8c7480fbbfa6dbe0f6924b35c726fa4f99b40 verificado
  en HAL; ISO borrada de HAL tras medir.
  Medianas: 7zip-1t 7197,0 MIPS, 7zip-mt 30188,0 MIPS, build 0,075 s,
  openssl 11726,04 MB/s, nbody 2,83 s, mem-bw 29322,03 MiB/s, mem-lat 46,7 ns,
  seq-read 8827,59 MiB/s, seq-write 6360,25 MiB/s (reps 2900/7211/6360:
  dispersión alta entre reps), rand-read 320861,69 IOPS, rand-write
  94807,96 IOPS, sqlite 0,075 s, boot kernel 1,199 s, userspace 14,521 s,
  graphical 6,83 s. Host: Package 49 C antes, carga antes 0,22/0,62/0,68,
  máx durante 2,23/1,25/0,92, reposo (11 muestras).
  Caveats: geomean 1393.02, 2.ª del lote 5 entre las n=15 (tras EndeavourOS
  1713.34, por encima de CachyOS 1346.33, Archcraft 1019.85 y Garuda 811.5;
  Artix 3551.99 es 12/15 y no es comparable 1:1); CPU/memoria en el grupo
  normal (7zip-1t 7197 y openssl 11726 casi idénticos a EndeavourOS);
  disco en el grupo alto (seq-read 8827, rand-read 320861 IOPS, el más alto
  de la campaña hasta ahora, por encima de EndeavourOS 301661; rand-write
  94807 en el grupo alto); arranque userspace 14,521 s, lento frente a
  EndeavourOS (3,2 s) y CachyOS (6,08 s) pero lejos de Archcraft (37,5 s) y
  Garuda (90,6 s); seq-write y mem-lat con dispersión alta entre reps
  (medianas robustas); la ISO es de enero de 2026, así que su toolchain
  (gcc 15.2.1, OpenSSL 3.6.0, kernel LTS 6.12.66) es la más vieja del lote.
  Incidencias: (1) 1.ª corrida INVÁLIDA (9/15): install-deps.sh abortó por
  bloqueo de la base de datos de pacman (un `pacman -Syy` de arranque
  retenía db.lck) y 7z/fio quedaron MISSING (6 pruebas missing; la corrida
  se descartó, no se commiteó); (2) al reintentar, `pacman -Sy 7zip fio`
  aborta por conflicto de archivos: la ISO trae gcc-libs 15.2.1 y los
  repos van por gcc 16 con libs partidas (libgcc, libstdc++...) SIN
  Conflicts/Replaces contra gcc-libs 15, así que cualquier instalación que
  tire de las libs nuevas choca con «exists in filesystem (owned by
  gcc-libs)»; el fio del repo además enlaza libcrypto.so.4 (OpenSSL 4) y
  el sistema trae OpenSSL 3.6.0; un `pacman -Syu` completo lo resolvería
  pero actualizaría kernel/gcc/openssl y ya no se mediría la distro tal
  como se instala; (3) arreglo en install-deps.sh (commit d053516): caso
  rebornos explícito que compila desde fuentes solo lo que falta — fio
  3.43 (tarball oficial de brick.kernel.dk, --disable-native, como Artix)
  y 7zip 26.06 (fuente de github.com/ip7z/7zip, sha512 verificado,
  compilado con los mismos componentes y flags del PKGBUILD de Arch:
  PLATFORM=x64 IS_X64=1 MY_ASM=uasm USE_ASM=1; uasm sí instala limpio
  del repo); la 2.ª corrida salió completa (15/15); (4) los qcodes QMP
  van en MINÚSCULA («down», «ret», «pgdn»): «Down» y «Return» los rechaza
  QEMU en silencio y la tecla no llega (documentado en key.sh); la rueda
  QMP no desplaza las listas Qt de este instalador; (5) la lista de
  teclado no se mueve con flechas hasta enfocar la fila con clic: se
  eligió Spanish (Latin American) con clic + «down» y variante Default;
  (6) el hostname se auto-rellenó como «reox-ubuntu2604pc» y se corrigió
  a «rebornos» con Ctrl+A + Supr antes de teclear (el login «reox» venía
  bien); (7) el instalador de esta ISO (2026.03.01) no tiene las páginas
  Desktops/WMs ni Advanced que tenía el del 26 nov: instala Xfce por
  defecto (entonces se instaló Budgie); (8) openssh-server SÍ viene
  instalado pero sshd inactivo: «sudo systemctl enable --now sshd»; IP del
  guest 192.168.122.176 (domifaddr también muestra .175, lease viejo);
  shell bash por defecto (sin el problema fish de CachyOS/Garuda);
  (9) el driver escribió el JSON como «rebornos-20261203.json»; se
  renombró a «rebornos-20261203-hal.json» (convenio del lote) y se
  regeneró la tabla (53 corridas); geomean verificada en el JSON (1393.02).
  Trabajo previo: hal-define.py ya traía rebornos en LOTES_5 (ISO y CDROM
  SATA); helpers en /home/rixuko/distros/rebornos/ (shot.sh, key.sh,
  click.sh, drag.sh, chord.sh, type-es.py adaptados de artix a 1280x768);
  install-deps.sh SÍ necesitó cambios (ver incidencias); la sesión del 26
  nov dejó capturas de referencia en capturas/ y edicion/ (instalación
  completa de prueba; la VM de entonces ya no existía).

- **mabox 26.09 Istredd** (20261203): MEDIDA 2026-12-04 00:17–00:23 CST, geomean 1266.89 (15/15).
  Instalación Calamares (~4 min de copia): el live arranca con un prompt
  de texto «Initial Setup» que pide la zona (se tecleó America/Mexico_City);
  idioma español de México (México) — el instalador abrió en American
  English y se cambió en el desplegable —, zona America/Mexico City (venía
  New York; se cambió tecleando «mexico» en la lista), teclado Spanish
  (Latin American)/Default (venía Spanish de España; se eligió con clic),
  Borrar disco /dev/vda (GPT: EFI 300 MiB FAT32 + Mabox 39.71 GiB ext4,
  No swap, sin cifrar), usuario Reox Lab/reox, hostname mabox, contraseña
  reoxlab (misma para admin), inicio de sesión automático, sin
  actualizaciones durante la instalación.
  Kernel 6.18.49-1-MANJARO, gcc 16.2.1, glibc 2.44, python 3.14.10, OpenSSL
  4.1.0, p7zip 26.06 y fio 3.43 (de repos, sin compilar), sysbench 1.0.20,
  DE Openbox, shell bash por defecto.
  ISO mabox-linux-26.09-Istredd-260911-linux618.iso (3.548.446.720 B) traída
  de Skynet por LAN a /home/rixuko/distros/mabox/ (rsync --checksum);
  sha256 8fba01109f083c714884d2bbe0e959785659aa7fd3998b4dd7a726eb3fb34607
  verificado en HAL; ISO borrada de HAL tras medir.
  Medianas: 7zip-1t 5517,0 MIPS, 7zip-mt 22414,5 MIPS, build 0,107 s,
  openssl 11335,55 MB/s, nbody 2,9139 s, mem-bw 28466,68 MiB/s, mem-lat
  139,87 ns, seq-read 7529,41 MiB/s, seq-write 1549,17 MiB/s (reps
  1549/4266/427: dispersión alta entre reps), rand-read 299935,93 IOPS,
  rand-write 63627,18 IOPS, sqlite 0,074 s, boot kernel 0,937 s, userspace
  2,907 s, graphical 2,907 s. Host: Package 54 C antes, carga antes
  1,02/0,60/0,58, máx durante 3,77/2,02/1,18, reposo (13 muestras).
  Caveats: geomean 1266.89, 4.ª del lote 5 entre las n=15 (tras EndeavourOS
  1713.34, RebornOS 1393.02 y CachyOS 1346.33; por encima de Archcraft
  1019.85 y Garuda 811.5; Artix 3551.99 es 12/15 y no es comparable 1:1);
  CPU/memoria en el grupo normal (7zip-1t 5517, openssl 11335, mem-bw
  28466); disco en el grupo alto en lectura (seq-read 7529, rand-read
  299936 IOPS, cerca de EndeavourOS 301661) y medio en escritura
  (rand-write 63627); arranque de los más rápidos del lote (kernel 0,937 s,
  userspace 2,907 s, frente a EndeavourOS 3,2 s y CachyOS 6,08 s);
  mem-lat 139,87 ns, alta frente a RebornOS (46,7 ns); seq-write con
  dispersión alta entre reps (mediana robusta).
  Incidencias: (1) el live pide la zona en un prompt de texto antes del
  escritorio (Initial Setup); (2) Calamares abrió en inglés y la zona
  venía en New York con teclado Spanish de España: idioma, zona y teclado
  se corrigieron a mano (desplegables Qt: el clic no los abre, Alt+Abajo +
  búsqueda por teclado; la lista de teclado se elige con clic);
  (3) el login se auto-derivó como «reoxl» y el hostname como
  «reox-ubuntu2604pc»: corregidos a «reox» y «mabox» con Ctrl+A + Supr
  antes de teclear; (4) el botón «Instalar» no registró el primer clic
  (coordenadas; se repitió con grounding) y el diálogo de confirmación
  «Install Now» sí; (5) el diálogo de bienvenida de Mabox quedó abierto
  tras la instalación (su «Salir» no cerró a la primera): no afecta, la
  medición va por SSH; (6) openssh-server SÍ viene instalado (10.5p1-1)
  pero sshd inactivo: «sudo systemctl enable --now sshd»; IP del guest
  192.168.122.99; shell bash por defecto (sin el problema fish de
  CachyOS/Garuda); (7) la suite detectó distro.id=manjaro (os-release trae
  ID=manjaro) y fecha 20261204 (la corrida cruzó la medianoche): JSON
  corregido a id=mabox y fecha=20261203 (fecha del lote), renombrado a
  «mabox-20261203-hal.json» y tabla regenerada (54 corridas); geomean
  verificada en el JSON (1266.89, 15/15); (8) el CDROM se expulsó en frío
  tras «virsh destroy» con «change-media --eject --config» (no en caliente
  con la sesión live, que rompe el squashfs).
  Trabajo previo: hal-define.py ya traía mabox en LOTES_5 (ISO y CDROM
  SATA); helpers en /home/rixuko/distros/mabox/ (shot.sh, key.sh, click.sh,
  drag.sh, chord.sh, type-es.py adaptados de rebornos a 1280x768, más
  type-us.py para el prompt de zona de la consola live); install-deps.sh NO
  necesitó cambios (el caso pacman genérico cubre Manjaro/ID_LIKE arch;
  fio 3.43 y 7zip 26.06 de repos); Skynet guardaba capturas de referencia
  de una instalación previa (mabox-01..11, 26 nov) que se usaron para
  conocer el flujo del instalador.

- **biglinux 2026-10-03** (20261204): RE-MEDIDA 2026-12-04 ~12:30, geomean 1035.86 (15/15).
  Instalada en la sesión anterior (Calamares; idioma español de México, zona
  America/Mexico_City, usuario reox/reox, hostname biglinux, contraseña
  reoxlab): Calamares falló en el job btrfs-fix (bug determinista de la
  ISO), pero el sistema arranca; raíz Btrfs (subvol /@,
  compress-force=zstd:3, discard=async, autodefrag) sin swap, 40G.
  Kernel 6.12.108-1-MANJARO, gcc 16.2.1, glibc 2.44, python 3.14.10, OpenSSL
  4.1.0, p7zip 26.06, fio 3.43, sysbench 1.0.20, DE Plasma.
  ISO biglinux_2026-10-03_k612.iso (sha256
  3c6d02ce37a7564ffd6edead74f2a2640ae93f20d4a7b60a2601217968f90a4f
  verificado en HAL en la sesión anterior); ISO borrada de HAL tras medir
  (40G libres).
  Medianas: 7zip-1t 6857,5 MIPS, 7zip-mt 29956,5 MIPS, build 0,071 s, openssl
  11670,31 MB/s, nbody 2,8373 s, mem-bw 28910,36 MiB/s, mem-lat 50,56 ns,
  seq-read 4970,87 MiB/s, seq-write 1155,76 MiB/s, rand-read 147936,79 IOPS,
  rand-write 17955,07 IOPS, sqlite 0,073 s, boot kernel 2,259 s, userspace
  6,483 s, graphical 5,726 s. Host: Package 41 C antes, carga antes
  0,68/0,20/0,75, máx durante 2,29/1,02/0,97, reposo (14 muestras).
  Caveats: geomean 1035.86, 5.ª del lote 5 entre las n=15; en base 12
  (sin arranque) 2687.95, también por debajo de EndeavourOS (4004.33);
  disco el más lento del lote por Btrfs con compresión zstd:3 (seq-read
  4971, rand-read 148k IOPS, seq-write 1156); CPU/memoria en el grupo
  normal (7zip-mt 29956, openssl 11670, nbody 2,84, mem-bw 28910);
  arranque userspace 6,48 s y graphical 5,73 s, más lento que EndeavourOS
  (3,21/3,10 s) pero sin el lastre de garuda (90,6 s).
  Incidencias: (1) la primera corrida (20261204) salió CONTAMINADA por
  carga del host (JAX-FEM en HAL: carga antes 6,61, máx durante 9,05;
  geomean 405,52) y NO se commiteó — evidencia en
  /home/rixuko/distros/biglinux/biglinux-20261204-CONTAMINADA-carga-host.json;
  (2) en la re-medición limpia, las 3 pruebas de arranque salieron
  invalid/missing porque Startup finished in 3.184s (userspace) 
default.target reached after 243ms in userspace. respondió «Bootup is not
  yet finished» (la suite arrancó antes de que systemd completara el
  arranque: install-deps fue rápido porque pacman falló con «unable to
  lock database», aunque todas las herramientas ya estaban instaladas de
  la sesión anterior); se re-midieron con el mismo t-sys-boot.sh en el
  arranque inmediato posterior (mismo sistema instalado, host en reposo)
  y se re-ensambló el JSON con assemble.py + merge-host.py con el log de
  carga original; valores kernel 2,259 / userspace 6,483 / graphical
  5,726 s; nota de procedencia en el JSON y en tabla-agregada.md;
  (3) el Calamares falló en el job btrfs-fix (bug determinista de la
  ISO) pero el sistema arranca en Btrfs (ver arriba).

- **blendos 2026.10.01** (20261206): MEDIDA 2026-12-06 ~10:43, geomean 1559.72 (15/15).
  Instalada el 2026-12-04 con el instalador propio de blendOS (capturas en
  /home/rixuko/distros/blendos/lote5/): sistema inmutable basada en Arch;
  raíz ext4 sin swap, 40G (EFI 511M vfat + /dev/vda2 ext4).
  Kernel 7.3.6-zen1-2-zen, gcc 16.2.1, glibc 2.44, python 3.14.10, OpenSSL
  4.1.1, 7zip 26.06, fio 3.43, sysbench 1.0.20, DE GNOME.
  ISO blendOS-2026.10.01.iso (sha256
  381c6ad0341484902ec268c8f36b96aa8c53975850f4b8dfdaed5fbd055ab2a3
  verificado en HAL); ISO en /home/rixuko/distros/blendos/ (no se borra: la
  tarea de cierre prohibe borrar ISOs).
  Medianas: 7zip-1t 7123,0 MIPS, 7zip-mt 30959,0 MIPS, build 0,07 s, openssl
  11662,69 MB/s, nbody 2,8318 s, mem-bw 29197,52 MiB/s, mem-lat 48,76 ns,
  seq-read 9570,09 MiB/s, seq-write 4266,67 MiB/s, rand-read 185917,73 IOPS,
  rand-write 74282,8 IOPS, sqlite 0,074 s, boot kernel 0,954 s, userspace
  2,809 s, graphical 2,809 s. Host: Package 46 C antes, carga antes
  1,49/0,73/0,36, máx durante 2,26/1,23/0,63, reposo (11 muestras).
  Caveats: geomean 1559.72, 2.ª del lote 5 entre las n=15 (tras EndeavourOS
  1713.34); en base 12 (sin arranque) 3667.44, 3.ª del lote 5 (tras
  EndeavourOS 4004.33 y Arch 3696.12); disco medio-alto en secuencial y
  bajo en aleatorio (seq-read 9570, rand-read 186k IOPS); dispersión alta
  entre reps en escritura (seq-write 3779–8393, rand-write 51k–127k);
  CPU/memoria en el grupo normal-alto (7zip-mt 30959, el más alto del lote;
  openssl 11663, nbody 2,83, mem-bw 29198).
  Incidencias: (1) la primera corrida (20261206) salió 8/15 y NO se
  commiteó: install-deps.sh no reconocía ID=blendos sin ID_LIKE
  («gestor desconocido») y las 7 pruebas de 7zip/fio/sysbench quedaron
  missing (geomean 148.28, no comparable); (2) blendOS es inmutable: /usr
  y /var/lib/pacman son overlays de solo lectura y el remontaje rw lo
  rechaza el kernel, así que las dependencias se instalan con pacman
  --root en /tmp y se copian a /usr/local (binarios de Arch extra: 7zip
  26.06, fio 3.43, sysbench 1.0.20) con sus bibliotecas (libaio, libgfapi
  y transitivas, libmariadb, libpq, libluajit) y entrada en
  /etc/ld.so.conf.d — ver install_pacman_blendos en suite/install-deps.sh;
  (3) p7zip no existe en los repos de Arch (el paquete es 7zip) y los
  binarios reales viven en /usr/lib/7zip (los de /usr/bin son envoltorios
  con esa ruta cableada).
