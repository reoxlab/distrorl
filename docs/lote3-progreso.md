# Lote 3 — Progreso (derivadas Debian/Ubuntu, 10 distros)

Coordinador 2026-12-01 ~12:24 CST. Repo HAL /home/rixuko/distrorl, dev 04eaa89 (Lote 2 cerrado).
Lote 3: emmabuntus, peppermint, primtux, voyager, linuxmint, popos, zorinos, elementaryos, kdeneon, tuxedos.
Push vía rsync HAL→Magi + push desde Magi. WP 1489 (emmabuntus) NO tocar.

## Hechas y commiteadas (2/10)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| emmabuntus DE 6 | 1616.24 | 92b5df7 | Calamares; os-release dice Debian 13 (corregido a emmabuntus en el JSON) |
| peppermint | 1473.09 | 0777945 | Calamares; os-release correcto (PeppermintOS Debian, ID=peppermint) |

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

## Pendientes (8/10)

- primtux, voyager, linuxmint, popos, zorinos, elementaryos, kdeneon, tuxedos.
- hal-define.py: LOTES_3 tiene emmabuntus y peppermint; añadir las 8 restantes al medirlas.
