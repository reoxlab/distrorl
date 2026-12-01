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
  (`virsh detach-disk <vm> sda --config`) antes de reiniciar.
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
| sparky, lmde, pureos, q4os, spirallinux | Calamares | §2 (teclado; lanzar como root desde terminal) |
| bodhi, linuxlite, trisquel | Ubiquity (español) | §3 |
| mxlinux, antix | Gazelle (MX/antix installer) | §4 |
| bunsenlabs | debian-installer (newt, gráfico) | §5 |
| devuan | refractainstaller | §6 |

Regla común: usuario `reox`, contraseña de instalación `reoxlab1`
(Calamares/Ubiquity exigen ≥8 caracteres), sin autologin; tras el
primer arranque, `apt-get install -y openssh-server`,
`systemctl enable --now ssh` y `chpasswd` a `reoxlab` (§7).
Zona horaria America/Mexico_City en todas.

## 2. Procedimiento Calamares (sparky, lmde, pureos, q4os, spirallinux)

Arranque desde el CDROM (OVMF, menú del live → sesión live).
La pantalla del live es 1280x800; el ratón QMP funciona pero todo se
hace por teclado (`virsh send-key` + `type-in-guest.py`), como en el
Lote 1.

1. `Ctrl+Alt+T` (terminal en la sesión live).
2. `sudo nohup calamares >/tmp/calamares.log 2>&1 &` (sudo sin
   contraseña en el live; como root Calamares sí ve el disco).
3. Welcome: idioma American English (o español en LMDE/Q4OS).
   `Alt+N` (en la UI en español, `Siguiente`; si `Alt+N` no responde,
   `Tab` hasta Siguiente + `Enter`).
4. Location: Region America / Zone Mexico City (lo detecta solo por
   GeoIP); `Alt+N`.
5. Keyboard: English (US) / Default; `Alt+N`.
6. Partitions: `Tab` ×3 hasta el radio «Erase disk», `Espacio`
   (EFI 300 MiB + resto ext4, sin swap). `Alt+N`.
7. Users: nombre `Reox` (el login se autorrellena a `reox`),
   Computer Name = nombre de la VM (`sparky`, `lmde`, …),
   contraseña `reoxlab1` en ambos campos; desmarcar «Log in
   automatically» (`Tab` + `Espacio`). `Alt+N`.
8. Summary: verificar (zona, teclado, erase /dev/vda). `Alt+I`
   (Install); Calamares no pide confirmación aparte en Sparky.
9. Al terminar («All done», «Restart now» marcado): ANTES de pulsar
   Done, `virsh detach-disk <vm> sda --config` (el CDROM es sda SATA).
   Luego Done (`Alt+D`).

### 2.1 Sparky 8.4 — instalada y verificada 2026-12-01

- Instalación Calamares completa en <4 min; al pulsar Done la VM
  quedó en `shut off` (sin el cuelgue de reinicio del Lote 1);
  `virsh start` arrancó del disco a la pantalla de login.
- Verificación: hostname `sparky`, `/dev/vda2 39G 5.9G 16% /`,
  `/boot/efi/EFI/` con `boot` y `sparky`, `BootCurrent 0005`,
  zona `America/Mexico_City (CST, -0600)`, kernel
  `6.12.101+deb13-amd64`, `PRETTY_NAME="SparkyLinux 8.4
  (Seven-Sisters)"`, ssh active, SSH reox/reoxlab OK desde HAL.
- (Medición: **media geométrica 1243.08**, 15/15 pruebas, host en
  reposo; nbody 2.2399 s — como Debian base, más rápido que los
  sabores Ubuntu ~2.84 s; arranque userspace 12.247 s; escritura
  secuencial con alta varianza entre reps como en el Lote 1.)

## 3. Procedimiento Ubiquity (bodhi, linuxlite, trisquel)

(Pendiente de documentar al instalar bodhi: Ubiquity en español,
«Le damos la bienvenida», Español preseleccionado; páginas Teclado →
Tipo de instalación → Discos → Zona horaria → Usuario → Instalando.)

## 4. Procedimiento Gazelle (mxlinux, antix)

(Pendiente de documentar al instalar mxlinux: instalador propio con
pestañas Help/Live Log; páginas Terms of Use → Disco → Progreso →
Config → Usuario → Final; botones Close/Back/Next/Start.)

## 5. Procedimiento debian-installer (bunsenlabs)

(Pendiente: d-i gráfico (newt) a pantalla completa; idioma Español;
`Tab`/`Enter`/flechas. El ISO es live híbrido; verificar si arranca
directo al instalador o a sesión live.)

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
