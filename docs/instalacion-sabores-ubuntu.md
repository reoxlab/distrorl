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
salida 100). CORRECCION 2026-11-30: tampoco está en el pool de Ubuntu
Budgie 26.04.1 (misma salida 100 en el mismo paso); el Ubuntu 26.04
base sí lo trae, pero no se puede asumir que los sabores 26.04.1 lo
tengan. El seed estándar falla en cualquier sabor cuyo pool no incluya
openssh-server.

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
`late-commands` que instalan openssh-server dentro del target).
CORRECCION 2026-11-30 (budgie): la primera versión del seed 2610
también falló — los late-commands corren ANTES de que curtin restaure
las fuentes, así que el target sigue con solo el CDROM y el
`apt-get install -y openssh-server` de late-commands aborta igual
(salida 100, `AutoInstallUserSuppliedCmdError`, sin
subiquity-traceback.txt). El seed se parcheó para restaurar primero
las fuentes dentro de late-commands (`cp
ubuntu.sources.curtin.orig → ubuntu.sources` + `rm cdrom.sources`,
luego update + install + enable ssh). Primera validación del seed
parcheado: ubuntukylin.

## 4. Arreglo de run-distro.sh: doble lease DHCP (2026-11-30)

`virsh domifaddr` puede devolver dos IPs para la misma MAC (lease viejo
de la sesión live + vigente; kubuntu .211/.212). El driver tomaba la
primera (`head -1`, la vieja) y abortaba «sin SSH» aunque el guest vivía
en la otra. Corregido con `detectar_ip_ssh()`: prueba las candidatas de
la más reciente a la más antigua (`tac`) y se queda con la primera que
responde por SSH; reintenta hasta 36 veces.

## 5. Rescate de ubuntubudgie 26.04.1 (2026-11-30, noche)

Dos intentos de autoinstall fallaron con la misma salida 100 de
openssh-server (seed estándar y seed 2610 sin parchear). El target
quedó casi completo (usuario reox, kernel 7.0.0-30-generic, EFI
BOOT+ubuntu en vda1) y se rescató como edubuntu, con dos diferencias:

1. DNS en el chroot: `cp /etc/resolv.conf /mnt/etc/resolv.conf` es
   un no-op («same file») porque el target enlaza resolv.conf al
   stub de systemd-resolved y /run está bind-montado; el apt del
   chroot fallaba con «Temporary failure resolving». Solución:
   borrar el enlace y escribir un archivo estático (`nameserver
   192.168.122.1`) en `/mnt/etc/resolv.conf`, y restaurar el enlace
   al final. Además hay que borrar `/mnt/etc/apt/sources.list.d/
   cdrom.sources` (su `URIs: file:///cdrom` deja un error de
   Release en cada apt).
2. El apt del chroot NO persistió: imprimió RESCUE-OK y los enlaces
   de ssh.service, pero tras arrancar el sistema `dpkg -l` decía
   «un» (paquete no instalado), sin binario sshd ni unidad
   ssh.service (las host keys sí existían). Posible causa: el
   prompt debconf de sshd_config («keep the local version») durante
   el install del chroot + el apagado sucio (umount «target is
   busy», poweroff colgado, `virsh destroy`). En edubuntu el mismo
   rescate sí persistió. LECCIÓN: si el chroot no deja el paquete,
   instalar openssh-server DIRECTO en el sistema arrancado (como
   kubuntu/lubuntu: `apt-get update && apt-get install -y
   openssh-server && systemctl enable --now ssh`) — en budgie
   funcionó a la primera (1:10.2p1-2ubuntu3.8) y el sistema quedó
   verificado (hostname ubuntu-26.04, PRETTY_NAME «Ubuntu 26.04.1
   LTS», vda2 39G 12G usados, BootCurrent 0002, ssh active,
   America/Mexico_City). Pendiente medir cuando el host esté en
   reposo (el currículo escalonado estaba en etapa C).

## 6. Lección de lubuntu: no recrear el disco antes de medir

Lubuntu quedó instalada y verificada (SSH, EFI, disco) a las 21:40,
pero el host estaba a 80 °C con el entrenamiento y la medición se
pospuso; el disco de trabajo se recreó para budgie ANTES de medir
lubuntu, así que lubuntu se perdió y hay que reinstalarla (Calamares,
procedimiento de la sección 2). Regla: instalar → verificar → medir
es atómico por sabor; el disco solo se recrea DESPUÉS de la medición.

## 7. Rescate de ubuntucinnamon 26.04.1 (2026-12-01, madrugada)

El seed 2610 parcheado (restaurar fuentes en late-commands) TAMBIEN
fallo, otra vez en el `apt-get install -y openssh-server` de
late-commands (salida 100, `AutoInstallUserSuppliedCmdError`).
Causa raiz (nueva, distinta a la de budgie): el install dispara el
prompt debconf de sshd_config (el target trae sshd_config modificada
por el instalador) y `curtin in-target` NO monta /dev/pts en el
target, asi que debconf no puede abrir un pty (`E: Can not write log
(Is /dev/pts mounted?) - posix_openpt (2: No such file or directory)`)
y el proceso apt se queda parado (estado T) o aborta con salida 100.
Reproducido en chroot: el install descarga bien (openssh-server
1:10.2p1-2ubuntu3.8) y se para en «Preconfiguring packages ...».

Arreglo del seed (aplicado): install NO interactivo en
late-commands (`sh -c 'DEBIAN_FRONTEND=noninteractive apt-get
install -y -o Dpkg::Options::=--force-confdef
-o Dpkg::Options::=--force-confold openssh-server'`); sin prompt no
hay pty que abrir. Primera PRUEBA del seed con este arreglo:
ubuntukylin (no una validacion: la prueba fallo, ver seccion 8).

Rescate del target de cinnamon (aplicado y verificado): en chroot
hay que montar /dev/pts (`mount --bind /dev/pts /mnt/dev/pts`) para
que el apt interactivo no se pare, quitar cdrom.sources y correr el
install con DEBIAN_FRONTEND=noninteractive (INSTALL-EXIT:0). OJO:
cdrom.sources VUELVE a aparecer en el target final aunque los
late-commands lo borren — lo re-crea curtin en la etapa curthooks
(posterior a late-commands); quitarlo en el rescate/post-instalacion.

NO persistencia del rescate chroot (REPRODUCIDO 2/2): en budgie y
en cinnamon el apt del chroot termino en 0 (enlaces ssh.service,
host keys creadas) pero tras arrancar el sistema `dpkg -l` dice
«un» (paquete no instalado), sin binario sshd ni unidad (las host
keys SI persisten). Mecanismo sin explicar; en edubuntu el mismo
rescate SI persistio. REGLA: si el chroot no deja el paquete,
instalar openssh-server DIRECTO en el sistema arrancado (probado
3/3: kubuntu, lubuntu, budgie; cinnamon 4/4). Cinnamon quedo
verificada (hostname ubuntu-26.04, «Ubuntu 26.04.1 LTS», vda2 39G
12G, BootCurrent 0002, ssh active) y medida: 1374.37 (15/15).

Caveat de la medicion de cinnamon: el JSON trae
`load_note='carga moderada del host durante la corrida'`
(loadavg_before 0.16/0.16/0.34 en reposo, max durante 4.06/1.45/
0.79). El max 4.06 es la propia VM (4 vCPU saturados por el
benchmark); no habia carga ajena (curriculo terminado, sin
entrenamiento). Medianas consistentes con los demas sabores
(7zip-mt 28804, nbody 2.84, disk write 3764). Se da por valida y
se deja la nota como caveat para la revision independiente.

## 8. Rescate de ubuntukylin 26.10 (2026-12-01, madrugada)

El seed 2610 con install NO interactivo TAMBIEN fallo en
late-commands (salida 100, `AutoInstallUserSuppliedCmdError` en el
`sh -c 'DEBIAN_FRONTEND=noninteractive apt-get install ...'`). El
prompt debconf NO es la (unica) causa: en chroot el mismo install
no interactivo corre limpio (UPDATE-EXIT:0, INSTALL-EXIT:0) con
/dev/pts montado + resolv.conf estatico + cdrom.sources quitado.
Causa probable restante: `curtin in-target` no monta /dev/pts y apt
falla con `E: Can not write log (Is /dev/pts mounted?) -
posix_openpt` (visto en el chroot de cinnamon, donde el apt se quedo
parado en estado T). Hipotesis para probar en otro lote: montar
/dev/pts en el target desde late-commands antes del install
(`curtin in-target -- mount --bind /dev/pts /dev/pts`). Mientras
tanto, el camino fiable para los sabores Subiquity es el rescate
manual en chroot (con /dev/pts + DNS estatico + no interactivo) y,
si no persiste, instalar openssh-server en el sistema arrancado.

No persistencia del rescate chroot: 3/3 en 26.04.1/26.10 tras
edubuntu (budgie, cinnamon, kylin: `dpkg -l` «un», sin sshd, host
keys si persisten); solo edubuntu persistio. Regla confirmada:
verificar SSH tras el arranque y, si falta, instalar en el sistema
arrancado (probado 5/5: kubuntu, lubuntu, budgie, cinnamon, kylin).
Kylin quedo verificada (hostname ubuntu-26.04, PRETTY_NAME «Ubuntu
26.10», vda2 39G 14G, BootCurrent 0002, ssh active, kernel
7.3.0-9-generic) y medida: 1392.05 (15/15, host en reposo).
OJO: os-release de kylin SI distingue el sabor (name «Ubuntu
Kylin», pretty «Ubuntu 26.10»); la tabla desambigua con vm_name
(«Ubuntu 26.10 (edubuntu)» vs «(ubuntukylin)»). Arranque userspace
9.51 s (1 observacion; budgie 11.98, cinnamon 10.45 — los sabores
con escritorio pesado arrancan mas lento que edubuntu 3.55 y
kubuntu 3.17; queda como caveat de la revision).

## 9. Reinstalacion de lubuntu 26.04.1 (2026-12-01, madrugada)

La primera instalacion de lubuntu se perdio (disco recreado para
budgie antes de medirla; ver seccion 6). Al reinstalarla, el arranque
se quedo congelado en el logo UEFI 7+ min: el guest tenia IP (.85)
pero nunca pidio el seed y la CPU estaba casi parada. Causa: el
`virsh detach-disk sda --config` de la primera instalacion habia
quitado el CDROM de la definicion persistente, y `hal-define.py`
fallo con «domain lubuntu already exists with uuid ...» (no
indefinia antes de definir), asi que la VM arranco con el
kernel/initrd pero SIN la ISO: casper no encuentra el live y el
arranque se para.

Arreglos (para el futuro, en hal-define.py / kernel-boot.py):
- `hal-define.py` debe indefinir el dominio antes de definirlo si
  ya existe; en UEFI el undefine exige `--nvram` («cannot undefine
  domain with nvram» sin el).
- `kernel-boot.py --restore` define desde
  `distrorl-backup/<vm>.xml` (UUID viejo); si el dominio se
  redefinio con UUID nuevo, el restore falla con «already exists
  with uuid». Usar en ese caso `distrorl-backup/hal/<vm>.xml` (el
  XML base con el UUID vigente) y luego `detach-disk sda --config`.
  OJO: undefine --nvram BORRA el NVRAM (entradas EFI del sistema
  instalado); no usarlo en un dominio con el sistema ya instalado
  sin respaldar el NVRAM.

La reinstalacion por Calamares fue identica a la primera (Welcome
> Mexico City > English US > Normal > Erase disk EFI 300 MiB +
lubuntu_2604 39.71 GiB > reox/lubuntu/reoxlab1 > Install; cuelgue
de reinicio, reset + start; openssh-server en sistema arrancado).
Lubuntu quedo verificada (hostname lubuntu, «Ubuntu 26.04.1 LTS»,
vda2 39G 7.9G, BootCurrent 0002, ssh active) y medida: 1266.18
(15/15, host en reposo). LOTE 1 COMPLETO: 10/10 sabores medidos.
