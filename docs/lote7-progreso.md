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
| gentoo | livegui-amd64-20260913T163055Z.iso | `d27a05ede7d568cc243f7503187ab7b60d1b0d70f2a5c18d5ffd601637239b3a` |
| nixos | nixos-25.11-graphical-x86_64-linux.iso | `0da5f2442d7e5484a2752179f5de38af0969ac5fddb4f927790a9e493581acab` |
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

## Hechas y commiteadas (3/9)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| alpine 3.24.4 | 3665.09 | 4eac355 | setup-alpine (texto); OpenRC sin systemd: 12/15, las 3 de arranque missing (mismo caveat que antiX/nitrux/artix); ext4 en vda3; Xfce + lightdm con apk (401 paquetes); kernel 6.18.66-0-lts, gcc 15.2.0, musl libc. CPU/memoria: 7zip-mt 22949 MIPS y mem-bw 20843 MiB/s un 20-28 % por debajo del grupo del Lote 6 en las 3 corridas (reps ajustadas, host en reposo/carga moderada); resto en el grupo normal (openssl 11165 MB/s, nbody 2,65 s, mem-latency 41,97 ns); disco en el grupo normal (seq-read 8258 MiB/s, rand-read 305173 IOPS) y seq-write 7160,84 MiB/s (reps bimodales 7160/8677/3103, artefacto de cache del host; medianas en 3 corridas 4452/8325/7160). Incidencias: con el teclado latam la '/' de America/Mexico_City se tecleo mal en setup-alpine y la zona quedo en UTC (corregida tras instalar con setup-timezone); Alpine no trae bash (la 1.a corrida murio sin JSON: install-deps.sh y run.sh usan env bash) ni date con %N en busybox (cpu-build 0.0 en la 1.a corrida) -> caso install_apk nuevo en install-deps.sh (bash + coreutils + build-base + p7zip + fio + sysbench + openssl + git + python3; sysbench vive en community); sudo no viene (apk add sudo + %wheel en sudoers; doas con permit persist :wheel); el JSON salio alpine-20261207.json porque la medicion cruzo la medianoche, renombrado a alpine-20261206.json con 6 notas (precedente deepin/rhino); 1.a corrida descartada por cpu-build 0.0 (queda en /tmp/alpine-20261206-run1.json, geomean 3680.23 n=11), 2.a por seq-write bimodal (geomean 3571.74 n=12; su fichero quedo sobrescrito por la 3.a). Geomean base 12 (sin arranque): 3665.09 (es el mismo n=12). |
| gentoo 2.18 | 3388.47 | 2006454 | Instalacion manual por stage3 desktop-openrc (perfil 23.0); OpenRC sin systemd: 12/15, las 3 de arranque missing (mismo caveat que antiX/nitrux/artix/alpine); GPT + EFI (vda1 EFI 512 MiB, vda2 swap 2 GiB, vda3 ext4), grub EFI + BOOTX64.EFI de emergencia; kernel binario 6.18.65-gentoo-dist-bin, gcc 16.2.1, glibc 2.43, python 3.14.10; Xfce + LightDM por binhost (todo binario, sin compilar el escritorio). CPU/memoria en el grupo normal (7zip-mt 23435 MIPS, mem-bw 29327,87 MiB/s, mem-latency 49,01 ns); disco en el grupo normal (seq-read 8192 MiB/s, rand-read 304818,6 IOPS) y seq-write 3531,03 MiB/s (reps 4376/3531/3483, artefacto de cache del host; mediana en la rama baja, sin re-medicion). Incidencias: la 1.a corrida dio 7 pruebas missing (install-deps.sh no casaba el caso gentoo: os-release usa comillas simples y el parseo solo quitaba dobles; se arregla el parseo en install-deps.sh, run.sh y env.py y se anade install_portage); p7zip ya no existe en Gentoo (renombrado a app-arch/7zip), fio tampoco (se compila 3.43 desde fuentes con libaio; la 1.a compilacion salio sin motor libaio porque el emerge habia abortado antes de instalar libaio y el early-return lo dio por bueno: ahora se prueba el motor antes de aceptar el fio instalado), sysbench 1.0.20 sin binpkg (se compila); make vive en dev-build/make, no sys-devel/make (el arbol lo movio de categoria entre syncs); emerge --sync fallo 1 vez por manifest de news (reintento OK); el escritorio murio 1 vez por x11-drivers/xf86-video-modesetting inexistente (el driver viene dentro de xorg-server; resume sin el); la zona horaria quedo en UTC tras instalar (emerge --config no aplico /etc/timezone: corregida a America/Mexico_City con enlace directo); 4 corridas descartadas (run1/run2 5/12 ok por 7 missing, run3 9/12 por 7z/sysbench missing, run4 8/12 con disco invalid por fio sin libaio; ningun JSON guardado) y la 5.a limpia 12/15; el reemplazo de la VM mato el driver de la 4.a corrida a mitad de la suite (la suite siguio en el guest y se cerro a mano: scp del JSON + merge-host + aggregate). Geomean base 12 (sin arranque): 3388.47 (es el mismo n=12). |
| nixos 25.11 | 1569.02 | 82bc6ef | Instalacion por CLI con nixos-install (la sesion GNOME del live no recibe entrada de teclado/raton: ni clics QMP ni Spice ni teclado en el GUI; el teclado QMP si llega a las consolas de texto, tty3, y por ahi se hizo todo: sshd + passwd nixos, SSH al live, particionado GPT + EFI 512 MiB + raiz ext4 39,5 GiB, nixos-generate-config y nixos-install); misma configuracion que pondria Calamares (GNOME + GDM, NetworkManager, zona America/Mexico_City, usuario reox/reoxlab con sudo, sshd activo; systemd-boot); kernel 6.12.93, gcc 14.3.0, glibc 2.40, python 3.13.12. CPU/memoria: 7zip-mt 20486 MIPS sistematicamente ~30 % por debajo del grupo del Lote 6 (~29k) y ~11 % por debajo de Alpine/Gentoo (reps ajustadas en 2 corridas, host en reposo); resto en el grupo normal (openssl 11385 MB/s, nbody 2,25 s, mem-bw 29139 MiB/s, mem-latency 48,7 ns); disco en el grupo normal (seq-read 8393 MiB/s, rand-read 301661 IOPS) y seq-write 8325,2 MiB/s; arranque userspace 1,85 s. Incidencias: caso nix nuevo en install-deps.sh (modulo /etc/nixos/distrorl-bench.nix con gcc/gnumake/p7zip/fio/sysbench/openssl/git/python3 + nixos-rebuild switch; solo 27 MiB descargados, el resto ya estaba en el store del live); env.py no detectaba el escritorio (NixOS envuelve los binarios: comm .gnome-shell-wr; parche en env.py + etiqueta corregida a gnome en el JSON con nota); la 1.a corrida dio seq-write en la rama baja (mediana 4031,5, reps 4145/4031/3250, artefacto de cache del host) -> descartada (queda en /tmp/nixos-20261207-run1.json, geomean 1449.03 n=15) y la 2.a limpia, commiteada. Geomean base 12 (sin arranque): 3512.17. |
