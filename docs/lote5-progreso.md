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

## Hechas y commiteadas (0/9)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
