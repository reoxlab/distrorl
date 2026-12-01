# Instalación de los sabores de Ubuntu — Lote 1 DistroRL

Nota de trabajo del Lote 1 (campaña de 82 distros, 2026-11-30). Cubre los
10 sabores de Ubuntu: edubuntu, kubuntu, lubuntu, ubuntubudgie,
ubuntucinnamon, ubuntukylin, ubuntumate, ubuntustudio, ubuntuunity, xubuntu.

## 1. Dos familias de instalador

Los sabores NO usan todos el mismo instalador. Verificado en los ISO
(manifests `.manifest.full` + listado del squashfs con `unsquashfs -l`):

| Sabor | Instalador | Autoinstall (seed Subiquity) |
|---|---|---|
| edubuntu 26.10 | Subiquity (`ubuntu-desktop-bootstrap`, snap) | Sí |
| ubuntubudgie 26.04.1 | Subiquity | Sí |
| ubuntucinnamon 26.04.1 | Subiquity | Sí |
| ubuntukylin 26.10 | Subiquity | Sí (seed 26.10, ver §3) |
| ubuntumate 26.10 | Subiquity | Sí (seed 26.10, ver §3) |
| ubuntustudio 26.04.1 | Subiquity | Sí |
| xubuntu 26.04.1 | Subiquity | Sí |
| kubuntu 26.04.1 | Calamares | NO |
| lubuntu 26.04.1 | Calamares (+ cloud-init, sin subiquity) | NO |
| ubuntuunity 26.04 | Calamares | NO |

Regla práctica: si el squashfs contiene
`/snap/bin/ubuntu-desktop-bootstrap`, el sabor es Subiquity; si contiene
`/etc/calamares`, es Calamares. `cloud-init` está presente en todos salvo
kubuntu y ubuntuunity, pero sin Subiquity no hay autoinstall: cloud-init
solo descarga el seed y no aplica nada de él (el seed es formato
Subiquity, no cloud-config: `identity`/`packages`/`ssh`/`late-commands`
son claves de Subiquity).

Consecuencia: los 3 sabores Calamares se instalan a mano con su propio
instalador gráfico (§2). El sistema resultante es el que instala el
sabor por defecto; después del arranque se igualan usuario/contraseña y
openssh-server con los del seed (§2.5).

## 2. Procedimiento Calamares (kubuntu, lubuntu, ubuntuunity)

Arranque igual que los demás: direct kernel boot con kernel+initrd de
casper y la cmdline de autoinstall estándar (en Calamares es inerte salvo
que cloud-init descargue el seed; la sesión live arranca en la pantalla
de bienvenida «Try / Install»). El ratón HMP de QEMU (`mouse_move` /
`mouse_button`) NO llega al invitado; todo se maneja por teclado
(`virsh send-key` + `type-in-guest.py`).

### 2.1 Lanzar Calamares como root en la sesión gráfica

Desde TTY3 (usuario live del sabor, contraseña vacía), leer el entorno
de la sesión gráfica del proceso de bienvenida (`kubuntu-install` en
kubuntu, `lubuntu-installer-prompt` en lubuntu):

    tr '\0' '\n' < /proc/<pid-bienvenida>/environ | grep -E "DISPLAY|XAUTHORITY|XDG_RUNTIME|WAYLAND_DISPLAY"

Lanzar con ese entorno (sudo sin contraseña en la sesión live):

    sudo XAUTHORITY=<xauth> DISPLAY=:0 [WAYLAND_DISPLAY=wayland-0] \
      XDG_RUNTIME_DIR=/run/user/1000 nohup calamares >/tmp/calamares2.log 2>&1 &

Como usuario sin root Calamares arranca pero no ve el disco («not enough
drive space», «no partitions to install on», «not running with
administrator rights»). Como root desaparecen los tres avisos.

### 2.2 Páginas (teclado)

- Welcome: idioma American English (por defecto). `Alt+N`.
- Location: `Tab` hasta el combo Zone, teclear `Mexico City`, `Enter`.
  Queda Region America / Zone Mexico City. `Alt+N`.
- Keyboard: English (US) / Default, Generic 105-key PC (por defecto). `Alt+N`.
- Customize: Normal Installation (por defecto; en lubuntu solo hay
  Normal/Minimal). Sin updates, sin paquetes de terceros. `Alt+N`.
- Partitions: disco `vda` 40 GiB. `Tab` ×3 hasta el radio «Erase disk»,
  `Espacio` para seleccionarlo (EFI 300 MiB + resto ext4, swap a fichero).
  `Alt+N`.
- Users: nombre `reox` (el login se autorrellena a `reox`), Computer Name
  `kubuntu` / `lubuntu` / `ubuntuunity` (sustituir el derivado
  `reox-ubuntu2604pc`), contraseña **`reoxlab1`** en ambos campos.
  Calamares exige mínimo 8 caracteres: `reoxlab` (7) da «Password is too
  short» y bloquea Next; con 8 caracteres solo avisa «too weak» y deja
  avanzar. Sin autologin. `Alt+N`.
- Summary: verificar (zona, teclado, erase /dev/vda). `Alt+I` (Install),
  confirmar «Install Now» con `Enter`.
- Install: desempaquetado (~8–10 min; lubuntu tiene 2 imágenes squashfs).
  Al terminar, «All done», casilla «Restart now» marcada.

### 2.3 El reinicio de Calamares se cuelga (kubuntu y lubuntu)

Tras pulsar Done con «Restart now», la sesión live emite el broadcast
de reinicio pero el apagado no se ejecuta: el dominio sigue en `running`,
la CPU en reposo, el ping responde con la IP de la live y no hay nuevo
lease DHCP. Arreglo (probado en ambos):

    virsh reset <vm>      # el dominio queda en "shut off"
    virsh start <vm>      # arranca desde el XML persistente ya restaurado

Antes de pulsar Done hay que restaurar el XML y desanexar el CDROM
(como en el flujo Subiquity):

    python3 driver/install/kernel-boot.py <vm> --restore
    virsh detach-disk <vm> sda --config

El `<boot dev='cdrom'/>` residual en el XML persistente no afecta: en
UEFI manda la entrada NVRAM creada por la instalación (Boot0002
«Kubuntu» / «Lubuntu», primera en BootOrder).

### 2.4 Post-instalación (igualar al resto del lote)

En TTY3 del sistema instalado, usuario `reox`, contraseña `reoxlab1`:

    echo reoxlab1 | sudo -S apt-get update
    echo reoxlab1 | sudo -S apt-get install -y openssh-server
    echo reoxlab1 | sudo -S systemctl enable --now ssh
    echo reoxlab1 | sudo -S sh -c 'echo reox:reoxlab | chpasswd'

La contraseña vuelve a `reoxlab` (la que espera `run-distro.sh`) y SSH
queda activo. Verificar desde HAL: `sshpass -p reoxlab ssh reox@<ip>`
con hostname, os-release, `df -h /`, `/boot/efi/EFI/`, `efibootmgr`,
internet y zona horaria America/Mexico_City.

OJO: `os-release` de los sabores NO distingue el sabor (kubuntu y
lubuntu reportan `PRETTY_NAME="Ubuntu 26.04.1 LTS"`, ID=ubuntu). La
distinción en resultados viene de `host.vm_name` (y del nombre de
fichero `-hal`); `suite/aggregate.py` desambigua la etiqueta de la tabla
cuando dos corridas comparten el mismo `pretty` (`"pretty (vm_name)"`).

## 3. Sabores 26.10 y el fallo de openssh-server (edubuntu)

En 26.10, curtin cambia las fuentes apt del target a solo-CDROM durante
la instalación y restaura `ubuntu.sources` solo al final; `openssh-server`
no está en el pool del CDROM de Edubuntu 26.10 y Subiquity aborta con
«Something went wrong» (`system-install --download-only openssh-server`,
salida 100). En 26.04 el paquete sí está en el pool (o el orden difiere)
y no falla.

Rescate aplicado en edubuntu (probado): restaurar las fuentes en el
target (`ubuntu.sources.curtin.orig` → `ubuntu.sources`, quitar
`cdrom.sources`), bind-mounts, DNS estático en la live (IP
192.168.122.167/24, ruta 192.168.122.1, resolv.conf con nameserver
192.168.122.1), `chroot /target apt-get update && apt-get install -y
openssh-server && systemctl enable ssh`, restaurar el enlace
resolv.conf → stub, `poweroff`.

Prevención para ubuntukylin y ubuntumate (26.10): seed nuevo
`driver/install/ubuntu-autoinstall-2610/` (copia del de 26.04 sin el
`ssh: install-server` ni `packages: [openssh-server]`, con
`late-commands` que hacen `apt-get update` + `apt-get install -y
openssh-server` + `systemctl enable ssh` dentro del target, cuando las
fuentes ya están restauradas). Si falla igual, aplicar el rescate de
edubuntu.

## 4. Arreglo de run-distro.sh: doble lease DHCP (2026-11-30)

`virsh domifaddr` puede devolver dos IPs para la misma MAC (lease viejo
de la sesión live + vigente; kubuntu .211/.212). El driver tomaba la
primera (`head -1`, la vieja) y abortaba «sin SSH» aunque el guest vivía
en la otra. Corregido con `detectar_ip_ssh()`: prueba las candidatas de
la más reciente a la más antigua (`tac`) y se queda con la primera que
responde por SSH; reintenta hasta 36 veces.
