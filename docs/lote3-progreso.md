# Lote 3 — Progreso (derivadas Debian/Ubuntu, 10 distros)

Coordinador 2026-12-01 ~12:24 CST. Repo HAL /home/rixuko/distrorl, dev 04eaa89 (Lote 2 cerrado).
Lote 3: emmabuntus, peppermint, primtux, voyager, linuxmint, popos, zorinos, elementaryos, kdeneon, tuxedos.
Push vía rsync HAL→Magi + push desde Magi. WP 1489 (emmabuntus) NO tocar.

## Hechas y commiteadas (1/10)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| emmabuntus DE 6 | 1616.24 | 910dac3 | Calamares; os-release dice Debian 13 (corregido a emmabuntus en el JSON) |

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

## Pendientes (9/10)

- peppermint, primtux, voyager, linuxmint, popos, zorinos, elementaryos, kdeneon, tuxedos.
- hal-define.py: LOTES_3 solo tiene emmabuntus; añadir las 9 restantes al medirlas.
