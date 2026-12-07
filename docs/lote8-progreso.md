# Lote 8 — Progreso (Ligeras y restantes, 8 distros)

Coordinador 2026-12-06 ~23:50 CST. Repo HAL /home/rixuko/distrorl, dev 5eb6d5b (Lote 6 cerrado, campaña 65/82).
Lote 8: puppy, slitaz, tinycore, porteus, tails, aerynos, pearos, sdesk.

ISOs verificadas en Skynet el 2026-12-06 (/mnt/hdd1/distros/<distro>/).
Cada trabajador trae su ISO por LAN a /home/rixuko/distros/<distro>/
(rsync --checksum, SOLO el .iso y su checksum, no las .png) y la borra tras medir.
El sha256 se verifica tras la transferencia; si el .sha256 de Skynet no existe,
se calcula y se anota.

| Distro | ISO | sha256 |
|---|---|---|
| puppy | BookwormPup64_10.0.12.iso | `ae65f6e6d70a96f48bdbb291c2426f8a2fd77a73692e149e81a5eecb6fe7509f` |
| slitaz | slitaz-core-x86_64-cooking.iso | ver slitaz-core-x86_64-cooking.md5 en Skynet |
| tinycore | CorePlus-17.1.iso | por verificar |
| porteus | Porteus-XFCE-v5.01-x86_64.iso | por verificar |
| tails | tails-amd64-7.18.iso | ver SHA256SUMS-tails.txt en Skynet |
| aerynos | aerynOS-2026.11-GNOME-live-x86_64.iso | por verificar |
| pearos | pearOS-NiceC0re-2026.11-x86_64.iso | por verificar |
| sdesk | sdesk-2025.10.17-quartz-x86_64.iso | ver SHA256SUMS-sdesk.txt en Skynet |

Notas por distro (a rellenar por cada trabajador):
- **puppy**: BookwormPup64 (Debian 12 base); live frugal, instalador propio; sin systemd (12/15 esperado). Usuario root por defecto: crear reox/reoxlab.
- **slitaz**: cooking core 64-bit; instalador tazinst (texto/GUI); sin systemd (12/15 esperado). Muy ligera, RAM pequeña.
- **tinycore**: CorePlus 17.1; instalador tc-install; sin systemd (12/15 esperado). Instalación mínima + Xfce a elegir.
- **porteus**: Porteus XFCE 5.01 (Slackware base); instalador propio; sin systemd (12/15 esperado). Persistencia por diseño modular.
- **tails**: 7.18 (Debian base, live amnésico); NO es instalable de forma estándar: medir desde el live persistido o instalar con el instalador Tails (clonado). Sin systemd en live (12/15 esperado). OJO: Tails no trae sshd por defecto y su red pasa por Tor: el driver SSH del host puede fallar; adapta (mide en local o documenta el desvío).
- **aerynos**: aerynOS 2026.11 GNOME (Serpent OS, moss); instalador propio; systemd.
- **pearos**: pearOS NiceC0re 2026.11 (Arch-based); instalador propio (Calamares-like); systemd.
- **sdesk**: SDesk 2025.10.17 quartz (Arch + GNOME); instalador propio; systemd.

## Hechas y commiteadas (1/8)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| puppy | 2443.86 | 3d2fb9b | Instalación frugal con FrugalPup v44 (el instalador propio completo no soporta UEFI: avisa y usa grub4dos/msdos): GPT + ESP vfat 512 MiB (sda1) + ext4 39,5 GiB (sda2, etiqueta «primary»), GRUB2 UEFI en /EFI/Puppy + fallback /EFI/BOOT/BOOTX64.EFI, entrada «Puppy dpupbw64 10.0.12» (pmedia=atahd pdrv=primary psubdir=/bookwormpup64_10.0.12 pfix=fsck,fsckp, TZ=America/Mexico_City), usuario reox/reoxlab (sudo), sshd activo, zona America/Mexico_City, hostname puppy; sin systemd: 12/15, las 3 de arranque missing (mismo caveat que antiX/nitrux/artix/alpine/gentoo/slackware/void/chimera). kernel 6.1.148, gcc 12.2.0, glibc 2.36, python 3.11.2, OpenSSL 3.0.22, 7zip 26.02, fio 3.33, sysbench 1.0.20, JWM. CPU/memoria en el grupo normal (7zip-mt 23381 MIPS, 7zip-1t 5649,5 MIPS, mem-bw 29374,16 MiB/s, mem-latency 49,44 ns, nbody 2,5361 s, build 0,064 s) salvo openssl 6086,63 MB/s, en el grupo bajo ~6k como Debian 12 bookworm; disco MUY por debajo del grupo (seq-read 4320,67 MiB/s, seq-write 3764,71 MiB/s, rand-read 37215,22 IOPS, rand-write 24456,01 IOPS) porque el initrd de Puppy no trae virtio_blk y el disco va por SATA AHCI emulado (no comparable 1:1 en disco); sqlite 0,096 s. Incidencias: el initrd no ve /dev/vda (virtio_blk es modulo en el zdrv, no compilado en el kernel) -> disco cambiado de virtio a SATA (mismo qcow2); el arranque exige etiqueta FS «primary» en sda2 (e2label, el init busca por LABEL); la persistencia es una carpeta de guardado dpupbw64save (PUPMODE 13, 410M) y el 1.er apagado exige clicar SAVE en el dialogo «First shutdown: save session» antes de 60 s (dos intentos fallidos por timeout, el 2.o tras ejecutar shutdownconfig a mano: wmpoweroff lo vuelve a ejecutar y trunca los resultados); ASKTOSAVE=false en /etc/eventmanager para que los apagados guarden sin preguntar; el cortafuegos firewall_ng regenera las reglas al iniciar sesion y borra la regla del puerto 22 de rc.local -> CONFIG_SSH=true en /root/.config/firewall/fw.conf; Puppy retiene casi todo el sistema base (apt-mark showhold, cientos de paquetes) -> caso install_apt_puppy nuevo en install-deps.sh (apt-mark unhold libc6 libc-dev-bin libc6-dev + --allow-change-held-packages; el flag solo no basto; libc6 2.36-9+deb12u13 -> u14); 1.a corrida abortada por fio/sysbench/git MISSING (dependencias), 2.a limpia, 12/12, sin descartes (reps de disco ajustadas, sin bimodalidad); host en reposo (loadavg max 2,82). Geomean base 12 (sin arranque): 2443.86 (es el mismo n=12). |
