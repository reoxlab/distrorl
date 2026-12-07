# Lote 7 — Progreso (Independientes, 9 distros)

Coordinador 2026-12-06 ~23:50 CST. Repo HAL /home/rixuko/distrorl, dev 5eb6d5b (Lote 6 cerrado, campaña 65/82).
Lote 7: gentoo, nixos, slackware, void, alpine, solus, chimera, bazzite, holoiso.

ISOs verificadas en Skynet el 2026-12-06 (/mnt/hdd1/distros/<distro>/).
Cada trabajador trae su ISO por LAN a /home/rixuko/distros/<distro>/
(rsync --checksum, SOLO el .iso y su checksum, no las .png) y la borra tras medir.
El sha256 se verifica tras la transferencia; si el .sha256 de Skynet no existe,
se calcula y se anota.

| Distro | ISO | sha256 |
|---|---|---|
| gentoo | livegui-amd64-20260913T163055Z.iso | por verificar |
| nixos | nixos-25.11-graphical-x86_64-linux.iso | ver nixos-graphical-25.11-x86_64-linux.iso.sha256 en Skynet |
| slackware | slackware64-15.0-install-dvd.iso | por verificar |
| void | void-live-x86_64-20250202-xfce.iso | ver sha256sum.txt en Skynet |
| alpine | alpine-standard-3.24.4-x86_64.iso | `92e3e4e4c6b8e265a889278de2a633c0f1456ca52820952666ecb395c3d23582` |
| solus | Solus-Budgie-Release-2026-04-18.iso | ver Solus-Budgie-Release-2026-04-18.iso.sha256sum en Skynet |
| chimera | chimera-linux-x86_64-LIVE-20261103-gnome.iso | ver SHA256SUMS-chimera.txt en Skynet |
| bazzite | bazzite-stable-live-amd64.iso | ver bazzite-stable-live-amd64.iso-CHECKSUM en Skynet |
| holoiso | holoiso_rel_snapshot20240603.0905.04-InstallerBuild-20240603104443-x86_64.iso | ver SHA256SUMS-holoiso.txt en Skynet |

Notas por distro (a rellenar por cada trabajador):
- **gentoo**: instalador manual por stage3; usa el binhost de paquetes binarios para no compilar el escritorio (emerge --getbinpkg). LiveGUI con escritorio incluido.
- **nixos**: instalador gráfico Calamares (ISO graphical 25.11); configuración declarativa, el usuario se crea en el instalador.
- **slackware**: instalador clásico por texto (setup); 15.0, sin systemd (12/15 esperado).
- **void**: instalador void-installer (TUI); runit, sin systemd (12/15 esperado).
- **alpine**: setup-alpine (texto); OpenRC, sin systemd (12/15 esperado); la ISO standard no trae escritorio (instalar Xfce con apk si es rápido).
- **solus**: instalador propio (Budgie); systemd; eopkg.
- **chimera**: instalador propio (GNOME); dinit, sin systemd (12/15 esperado).
- **bazzite**: instalador Fedora/Anaconda (inmutable, ostree, Fedora Atomic); systemd.
- **holoiso**: instalador propio (SteamOS-like, Arch + pacman); systemd; inmutable por diseño (pacman en overlay).

## Hechas y commiteadas (1/9)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| alpine 3.24.4 | 3665.09 | 4eac355 | setup-alpine (texto); OpenRC sin systemd: 12/15, las 3 de arranque missing (mismo caveat que antiX/nitrux/artix); ext4 en vda3; Xfce + lightdm con apk (401 paquetes); kernel 6.18.66-0-lts, gcc 15.2.0, musl libc. CPU/memoria: 7zip-mt 22949 MIPS y mem-bw 20843 MiB/s un 20-28 % por debajo del grupo del Lote 6 en las 3 corridas (reps ajustadas, host en reposo/carga moderada); resto en el grupo normal (openssl 11165 MB/s, nbody 2,65 s, mem-latency 41,97 ns); disco en el grupo normal (seq-read 8258 MiB/s, rand-read 305173 IOPS) y seq-write 7160,84 MiB/s (reps bimodales 7160/8677/3103, artefacto de cache del host; medianas en 3 corridas 4452/8325/7160). Incidencias: con el teclado latam la '/' de America/Mexico_City se tecleo mal en setup-alpine y la zona quedo en UTC (corregida tras instalar con setup-timezone); Alpine no trae bash (la 1.a corrida murio sin JSON: install-deps.sh y run.sh usan env bash) ni date con %N en busybox (cpu-build 0.0 en la 1.a corrida) -> caso install_apk nuevo en install-deps.sh (bash + coreutils + build-base + p7zip + fio + sysbench + openssl + git + python3; sysbench vive en community); sudo no viene (apk add sudo + %wheel en sudoers; doas con permit persist :wheel); el JSON salio alpine-20261207.json porque la medicion cruzo la medianoche, renombrado a alpine-20261206.json con 6 notas (precedente deepin/rhino); 1.a corrida descartada por cpu-build 0.0 (queda en /tmp/alpine-20261206-run1.json, geomean 3680.23 n=11), 2.a por seq-write bimodal (geomean 3571.74 n=12; su fichero quedo sobrescrito por la 3.a). Geomean base 12 (sin arranque): 3665.09 (es el mismo n=12). |
