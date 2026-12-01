# Lote 2 — Progreso (Debian, 12 distros)

Coordinador relevo 2026-12-01 ~07:15 CST (anterior: contexto desbordado tras 6/12).
Repo HAL /home/rixuko/distrorl, dev 8e6ec70. Push vía rsync HAL→Magi + push desde Magi.

## Hechas y commiteadas (7/12)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| sparky 8.4 | 1243.08 | d74b03b | Calamares <4 min |
| lmde 7 | 1325.26 | 8c40a9a | live-installer propio |
| spirallinux | 1395.32 | 84e0fb5 | + libc6-dev en install-deps.sh |
| pureos 11 | 1084.28 | f2f4aab | eject CDROM con --config |
| q4os 6.11 | 1467.11 | 95acd85 | |
| linuxlite 8.2 | 1059.81 | 8e6ec70 | |
| trisquel 12.0 | 1256.53 | 30ac148 | Ubiquity; zona quedo en New_York, corregida a Mexico_City; raiz 14G + /home 24G |

## En curso

- **trisquel 12.0** (WP 1467): MEDIDA 2026-12-01 07:43, geomean 1256.53 (15/15).
- **bodhi 7.0** (WP 1321): MEDIDA 2026-12-01 ~09:25, geomean 1534.92 (15/15).
  Instalación por `ubiquity --automatic` + preseed (el asistente Moksha ignora el ratón);
  espejo mx.archive.ubuntu.com inalcanzable → archive.ubuntu.com; os-release dice Ubuntu 22.04.
- **antix 26.1** (WP 1037): MEDIDA 2026-12-01 ~10:11, geomean 3575.01 (**12/15**).
  Sin systemd: las 3 pruebas de arranque quedan missing; la geomean 12/15 no es
  comparable 1:1 (en las 12 comunes es 15.ª de 25). Instalación Gazelle/minstall.
- **bunsenlabs 13 (Carbon)** (WP 1319): MEDIDA 2026-12-01 ~10:40, geomean 1557.97 (15/15).
  Instalación debian-installer gráfico (GTK) desde «Start installer» del GRUB live.
- **devuan 6 (excalibur)** (WP 832): MEDIDA 2026-12-01 ~11:37, geomean 3608.13 (**12/15**).
  Sin systemd (sysvinit): las 3 pruebas de arranque quedan missing; geomean 12/15 no
  comparable 1:1 (en las 12 comunes es 15.ª de 27). Instalación Refracta (live Xfce);
  GRUB EFI sin entrada NVRAM ni fallback: BOOTX64.EFI añadido por qemu-nbd;
  openssh-server instalado por chroot; hostname quedó «reox» (campo no editable en Refracta).
- **mxlinux 25.3 (Xfce)** (WP 684): MEDIDA 2026-12-01 ~12:05, geomean 3407.65 (**12/15**).
  Sin systemd (sysvinit, PID 1 = init): las 3 pruebas de arranque quedan missing; geomean 12/15 no
  comparable 1:1. Instalación MX Installer (Gazelle) gráfico por teclado/ratón QMP; os-release
  instalado = Debian puro (ID=debian, igual que antiX); openssh-server + regla UFW 22 añadidos
  a mano (el live no trae SSH y UFW viene activo); hostname mxlinux, zona America/Mexico_City.
- Lote 2 COMPLETO 12/12.

## Pendiente cierre del lote

- Enlaces WP en los 12 posts (0/12 con ?p=1567 al inicio): sección
  «Resultados DistroRL» desde los JSON + enlace WP 1567; verificar por
  WP-CLI (geomean + reoxlab.com/?p=1567 en cada uno); borradores sin publicar.
- Revisión independiente del lote; nota Obsidian Proyectos/distrorl/ +
  espejo Nextcloud (md5 + occ files:scan 2 pases) + Graphify; commit
  final + push verificado (git ls-remote).
- NO tocar WP 1567. Decisiones abiertas (Fedora netinst vs Live,
  re-medir Manjaro, btrfs openSUSE) siguen esperando a Francisco.

## Cierre del lote (2026-12-01 ~12:30)

- Enlaces WP 12/12: seccion Resultados DistroRL + enlace WP 1567 en los posts
  1037, 1321, 1319, 832, 1003, 1330, 684, 1453, 1429, 1030, 1446, 1467.
  Borradores, autor reox; verificado por WP-CLI (geomean + reoxlab.com/?p=1567).
  WP 1567 NO tocado.
- Limpieza: devuan-20261201.json renombrado a devuan-20261201-hal.json;
  tabla agregada regenerada, byte-identica (28 corridas).
- Revision independiente: docs/revision-lote2.md, veredicto APROBADO CON
  OBSERVACIONES. 12/12 geomeans recalculadas (dif. 0.00), 180/180 celdas
  de la tabla verificadas. Caveat principal: las 12/15 no son comparables
  1:1; en las 12 pruebas comunes antiX/Devuan/MX quedan en mitad de tabla.
- Nota Obsidian: Proyectos/distrorl/Lote 2 - 12 distros Debian.md + espejo
  Nextcloud (md5 + occ files:scan 2 pases) + Graphify en HAL.
- Decisiones abiertas (esperan a Francisco): Fedora Everything netinst vs
  Live; re-medir Manjaro; btrfs openSUSE. Chart de las 82: entregable final.
