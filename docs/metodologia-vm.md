# DistroRL — Metodología de VM y host

## Host: Magi

- CPU: Intel(R) Core(TM) i7-7700 @ 3.60GHz (4 núcleos / 8 hilos)
- RAM: 30 GiB
- SO: Ubuntu 26.04.1 LTS (Resolute Raccoon), kernel 7.0.0-44-generic
- Hipervisor: libvirt + QEMU/KVM, red NAT `default` (192.168.122.0/24)

## Definición de VM (idéntica para las 6 distros)

| Parámetro | Valor |
|---|---|
| vCPU | 4, `host-passthrough` |
| RAM | 8 GiB |
| Disco | virtio, qcow2, 40 GiB (`/var/lib/libvirt/images/<vm>.qcow2`) |
| Red | virtio, NAT `default` |
| Vídeo | virtio |
| Máquina | `pc-i440fx-resolute` (ver desviación abajo) |
| Firmware | UEFI (OVMF, secure-boot) en las 6 — verificado 2026-11-30 |

Verificación 2026-11-30 (`virsh dominfo` + `dumpxml`): las 6 VMs tienen
4 vCPU y 8 GiB; el disco es `vda` virtio en las 6.

### Desviación conocida (v1): tipo de máquina

Las definiciones heredadas de la serie de vídeos no coinciden en el tipo de
máquina:

- `pc-i440fx-resolute`: ubuntu-26.04, fedora-45, opensuse-tumbleweed
- `pc-q35-10.2`: debian-13, manjaro-26, arch-linux

El resto (vCPU, RAM, disco virtio, red virtio) es idéntico. El tipo de
máquina afecta al chipset emulado, no a CPU/memoria/disco con virtio, así que
se deja como está en v1 y se documenta aquí; en v2 se recomienda unificar a
un solo tipo antes de instalar. La única VM instalada (openSUSE) no se toca
para no romper su arranque.

## Estado de las VMs (2026-11-30)

| VM | Disco | Estado |
|---|---|---|
| ubuntu-26.04 | 262 KB (vacío) | Sin instalar |
| fedora-45 | 262 KB (vacío) | Sin instalar |
| debian-13 | 262 KB (vacío) | Sin instalar |
| manjaro-26 | 262 KB (vacío) | Sin instalar |
| arch-linux | 197 KB (vacío) | Sin instalar |
| opensuse-tumbleweed | 7,08 GiB | Instalada, KDE Plasma (Wayland), usuario `reox` |

Los 5 discos vacíos son qcow2 recién creados sin instalación: las ISOs
referenciadas en sus definiciones ya no estaban en Magi
(`/home/reox/reoxlab/canal/distros/isos/` no contenía ningún `.iso`).
Las 5 ISOs se recuperaron de Skynet (`/mnt/hdd1/distros/<distro>/`) por
rsync vía LAN el 2026-11-30 y están de nuevo en Magi:

- `ubuntu-26.04.1-desktop-amd64.iso` (6,48 GB)
- `Fedora-Workstation-Live-45-1.4.x86_64.iso` (2,93 GB)
- `debian-13.7.0-amd64-netinst.iso` (793 MB)
- `manjaro-gnome-26.1.0-260812-linux71.iso` (5,30 GB)
- `archlinux-2026.11.01-x86_64.iso` (1,32 GB)

Pendiente (v1.1): instalación desatendida de las 5 (preseed Debian,
autoinstall Ubuntu, kickstart Fedora, archinstall Arch, Calamares/cli
Manjaro) y su primera corrida.

## Credenciales de los guests

Usuario `reox`, contraseña `reoxlab` (credenciales demo de la serie).
El driver (`driver/run-distro.sh`) entra por SSH con estas credenciales y
`guest-ssh.py` (pexpect) como alternativa sin sshpass.
