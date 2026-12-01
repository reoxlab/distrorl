# Lote 3 — Progreso (derivadas Debian/Ubuntu, 10 distros)

Coordinador 2026-12-01 ~12:24 CST. Repo HAL /home/rixuko/distrorl, dev 04eaa89 (Lote 2 cerrado).
Lote 3: emmabuntus, peppermint, primtux, voyager, linuxmint, popos, zorinos, elementaryos, kdeneon, tuxedos.
Push vía rsync HAL→Magi + push desde Magi. WP 1489 (emmabuntus) NO tocar.

## Hechas y commiteadas (3/10)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| emmabuntus DE 6 | 1616.24 | 92b5df7 | Calamares; os-release dice Debian 13 (corregido a emmabuntus en el JSON) |
| peppermint | 1473.09 | 154e12a | Calamares; os-release correcto (PeppermintOS Debian, ID=peppermint) |
| primtux 9 | 1467.76 | 4cd02cc | Ubiquity; os-release dice linuxmint (corregido a primtux en el JSON); grub reparado a mano |

## En curso

- **emmabuntus DE 6** (WP 1489): MEDIDA 2026-12-01 ~13:28, geomean 1616.24 (15/15).
  Instalación Calamares (~2 min): idioma es, zona America/Mexico_City, teclado Spanish/Predeterminado,
  Borrar disco /dev/vda (GPT: EFI 300 MiB FAT32 + ext4 35,73 GiB + swap 3,97 GiB), usuario Reox/reox,
  hostname emmabuntus, contraseña reoxlab1 cambiada a reoxlab; openssh-server instalado, ssh activo.
  Medianas: 7zip-1t 7112,5 MIPS, 7zip-mt 29638 MIPS, build 0,065 s, openssl 11354,75 MB/s,
  nbody 2,2545 s, mem-bw 29245 MiB/s, mem-lat 45,2 ns, seq-read 9061,95 MiB/s,
  seq-write 6095,24 MiB/s (reps 2178/7529/6095: alta varianza, lección Lote 2),
  rand-read 310965 IOPS, rand-write 78721 IOPS, sqlite 0,086 s, boot kernel 2,645 s,
  userspace 2,164 s, graphical 2,164 s. Host: Package 53 °C, carga 0,07-0,33, reposo.
  Incidencias: (1) el diálogo de bienvenida de Emmabuntüs y la app «Bienvenida» roban el foco
  y bloquean los clics en Calamares: se cierran/matan por PID antes de instalar;
  (2) Alt+S apaga el invitado limpiamente (2 veces, 12:39 y 13:00 UTC): NUNCA usar Alt+letra;
  (3) el reboot de Calamares falla (systemctl I/O error tras desmontar) y `virsh reboot` no
  responde: hace falta `virsh reset` + `virsh start`;
  (4) el JSON salió como debian-20261201.json (os-release miente): renombrado a
  emmabuntus-20261201-hal.json y distro.id corregido a emmabuntus.
  Teclado del live en español (type-es.py); clics QMP funcionan en radios y diálogos modales,
  no en los botones Siguiente/Instalar de la ventana principal (navegación por Tab+Espacio/Enter).

- **peppermint** (20261201): MEDIDA 2026-12-01 ~14:05, geomean 1473.09 (15/15).
  Instalación Calamares (~3 min): idioma es, zona America/Mexico_City, teclado Spanish,
  Borrar disco /dev/vda (GPT: EFI 300 MiB FAT32 + ext4 39,71 GiB, sin swap), usuario Reox/reox,
  hostname peppermint, contraseña reoxlab; openssh-server instalado a mano y activado, ssh OK.
  Medianas: 7zip-1t 7167,5 MIPS, 7zip-mt 29880,5 MIPS, build 0,061 s, openssl 11378,66 MB/s,
  nbody 2,2368 s, mem-bw 29304,37 MiB/s, mem-lat 41,62 ns, seq-read 9061,95 MiB/s,
  seq-write 1002,94 MiB/s (reps 1002/4196/520: varianza extrema, caveat Lote 2),
  rand-read 309862 IOPS, rand-write 58737 IOPS, sqlite 0,085 s, boot kernel 1,876 s,
  userspace 1,977 s, graphical 1,977 s. Host: Package 49-50 °C, carga antes 1,05/0,85/0,55,
  máx durante 2,39, reposo. Kernel 6.12.107+deb13-amd64, xfce-wayland.
  Incidencias: (1) el botón Instalar de Calamares NO responde a clics QMP ni xdotool
  (el puntero cae ~29 px por encima del botón; causa exacta sin establecer): se lanzó
  con teclado Mayús+Tab x2 + Espacio (lección emmabuntus confirmada);
  (2) install-deps.sh no reconocía ID=peppermint (sin ID_LIKE): la 1.ª corrida no instaló
  dependencias; se añadió peppermint al caso apt y se re-corrió el driver;
  (3) tras instalar, la VM rearrancó el live (boot cdrom primero): CDROM desprendido
  con --config + destroy + start, y el sistema instalado arrancó bien;
  (4) al elegir español en Calamares el teclado del live pasa a español: setxkbmap us
  antes de teclear en terminal; (5) la app Bienvenida roba el foco: matada por PID.


- **primtux 9** (20261201): MEDIDA 2026-12-01 ~16:40, geomean 1467.76 (15/15).
  Instalación Ubiquity (~25 min con incidencias): idioma es, zona America/Mexico_City,
  teclado Spanish, Borrar disco /dev/vda (GPT: EFI 537 MiB FAT32 + ext4 42,4 GiB,
  swapfile 2 GiB), sin página de usuario (usuarios preinstalados Jerry/Koda/Léon/Poe,
  contraseña tuxprof); usuario reox creado en chroot (admin, contraseña reoxlab);
  openssh-server instalado en chroot y activado, ssh OK. Hostname primtux.
  Base Linux Mint 22.3 (zena, Ubuntu noble). Kernel 6.17.0-14-generic, gcc 13.3.0,
  glibc 2.39, python 3.12.3, OpenSSL 3.0.13, DE xfce.
  Medianas: 7zip-1t 5192 MIPS, 7zip-mt 22565 MIPS, build 0,062 s, openssl 12658,4 MB/s,
  nbody 2,1978 s, mem-bw 29219,09 MiB/s, mem-lat 51,48 ns, seq-read 8325,2 MiB/s,
  seq-write 3657,14 MiB/s, rand-read 289023 IOPS, rand-write 47097 IOPS, sqlite 0,134 s,
  boot kernel 2,577 s, userspace 1,539 s, graphical 1,524 s. Host: Package 47-49 °C,
  carga antes 0,40/0,18/0,15, máx durante 4,93 (nota «carga moderada»: el pico fue al
  final de la corrida, tras las pruebas de CPU, que corrieron con carga 0,4-2,6).
  7zip y mem-lat quedan en el grupo bajo de la campaña (~5200 MIPS, ~51 ns, como
  Debian 12, Fedora, PureOS, Trisquel): variación real entre distros, no artefacto.
  Incidencias: (1) os-release miente: ID=linuxmint (NAME PrimTux, VERSION 9): el JSON
  salió como linuxmint-20261201.json; renombrado a primtux-20261201-hal.json y
  distro.id corregido a primtux (install-deps.sh no necesitó cambios: ID_LIKE debian
  cae al caso apt); (2) ubi-partman falló con exit 10 al volver atrás desde la página
  de zona horaria y re-entrar al disco (segundo pase de partman): «Continue anyway»,
  el primer pase ya había escrito las particiones; (3) grub-install falló al final
  («no se puede encontrar el directorio EFI»): la ESP no estaba montada en
  /target/boot/efi por el crash de partman. Reparado a mano: montaje de la ESP +
  binds + grub-install --force --target x86_64-efi + update-grub en chroot desde
  una segunda sesión live (la primera sesión quedó con /dev/pts roto: sudo
  «impossible d'allouer le pty»; en sesión nueva sudo funcionó);
  (4) chpasswd y passwd rechazan reoxlab (< 8 caracteres, PAM): contraseña puesta
  con usermod -p y hash SHA-512 generado en el invitado (openssl passwd -6);
  (5) /usr del sistema instalado pertenece a poe:poe con modo 2775 (herencia del
  squashfs): cosmético, no afecta la medición; (6) el greeter instalado no responde
  a clics QMP ni a teclado (ni flechas/Tab): el acceso fue por TTY3 (Ctrl+Alt+F3;
  la GUI vive en tty7). El teclado de la consola es AZERTY con símbolos remapeados
  (QEMU): '-' = tecla /, '/' = Mayús+7, '$' = Mayús+4, '(' = Mayús+8,
  ')' = Mayús+9, letras/dígitos US; (7) el primer arranque desde disco quedó en
  pantalla negra ~4 min (el greeter tardó en aparecer); tras reset+start arrancó
  bien. El apagado ACPI abre el diálogo de sesión (hay que elegir
  Éteindre/Redémarrer); virsh shutdown solo no apaga; (8) el CDROM seguía en la
  config viva tras eject --config (solo afecta al próximo start): hace falta eject
  sin --config o destroy+start. El orden NVRAM prioriza el disco tras grub-install:
  con el ISO insertado ya no arranca el live solo.
  Teclado del live AZERTY por defecto: setxkbmap us antes de teclear; los clics QMP
  no funcionan en los botones inferiores de Ubiquity (Tab+Espacio/Enter), sí en
  listas, radios y diálogos modales. Zona horaria: clic en el mapa para abrir el
  desplegable y elegir Mexico City.

## Pendientes (7/10)

- voyager, linuxmint, popos, zorinos, elementaryos, kdeneon, tuxedos.
- hal-define.py: LOTES_3 tiene emmabuntus, peppermint y primtux; añadir las 7 restantes al medirlas.
