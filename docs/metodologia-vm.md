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

### Disco de openSUSE: btrfs y valores de fio más bajos (verificado 2026-11-30)

La raíz de openSUSE es **btrfs** (layout por defecto con subvolúmenes y
`/.snapshots`, verificado dentro del guest). Sus 4 pruebas de disco son
sistemáticamente más bajas que las de las otras 5 distros (lectura seq
~5,8 GB/s frente a ~8,5-9,4 GB/s; rand 4k lectura ~142k IOPS frente a
~300k IOPS), con las 3 repeticiones ajustadas y el host en reposo: es una
diferencia sistemática, no contaminación, y la medición es válida. La
causa no está establecida (hipótesis: CoW/snapshots de btrfs y/o el disco
transferido de Magi por el plan B). El qcow2 es sparse (~14,5 GB reales
de 41 GB aparentes) con modo 0600 root, artefacto de la transferencia,
sin efecto sobre la E/S del guest. Pendiente: registrar el filesystem de
cada distro en la huella del entorno (`suite/env.py`) y, si se quiere
confirmar la causa, re-medir el disco con un archivo `nodatacow` o tras
una instalación limpia desde el DVD.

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

## Host: HAL (host de medicion desde 2026-11-30)

- CPU: Intel Core i5-11260H (6 nucleos / 12 hilos)
- RAM: 18 GiB
- SO: Ubuntu 26.04 (hal-9000)
- Hipervisor: libvirt + QEMU/KVM, red NAT `default` (192.168.122.0/24)
- Las 6 VMs base se instalaron en HAL el 2026-11-30 (ver
  `docs/instalacion-hal.md`); Magi queda solo para la serie de videos.

**Todos los benchmarks se miden EN HAL, sin excepcion** (decision de
Francisco 2026-11-30 12:31). El resultado de openSUSE medido en Magi el
2026-11-30 ~10:35 queda INVALIDADO (ver `resultados/README.md`): la CPU de
Magi (i7-7700) difiere de la de HAL y el resultado no es comparable. Se
re-mide en HAL como las demas.

## Protocolo de enfriamiento entre distros (obligatorio)

HAL es un portatil (Dell G15 5511) y ya toco 100 C en los benchmarks v2
(coretemp marca high = crit = 100 C). Medir en caliente falsea los tiempos
y arriesga throttling, asi que **entre cada distro hay una pausa de
enfriamiento**: host en reposo, sin VMs corriendo, hasta que la temperatura
de CPU vuelva a valores normales. **El ritmo lento es por diseno, no un
atraso**: la serie prima la comparabilidad sobre la velocidad.

- Medicion: `sensors` (paquete `lm-sensors`), sensor `coretemp-isa-0000`,
  `Package id 0`.
- Reposo observado en HAL (2026-11-30, sin VMs corriendo, ~10 min
  tras apagar la ultima): Package id 0 48-49 C, Core 0 44 C.
- Umbral para arrancar la siguiente medicion: **Package id 0 <= 55 C en la primera lectura** (sin VMs corriendo). El reposo en vacio es 48-49 C,
  asi que 50 C no dejaria margen; 55 C da unos 6 C de margen y sigue lejos
  del limite de 100 C. Si tras 15 min en reposo no baja de 55 C, anotar la
  temperatura de partida en el JSON de la corrida
  y avisar al coordinador; no encadenar mediciones en caliente.
- **Limitacion conocida (2026-11-30, revision Fase 3):** el driver
  (`driver/run-distro.sh`, `esperar_enfriamiento()`) arranca con la
  primera lectura <= 55 C, sin ventana de estabilidad de 2 minutos, y
  espera como maximo 15 min (no 10). La doc anterior exigia estabilidad
  de 2 minutos y 10 min; se corrige aqui a lo que el driver hizo
  realmente. Ademas no queda registro de temperatura en los JSON, asi
  que el enfriamiento no es verificable a posteriori desde los datos.
  No se re-mide nada por esto.
- El procedimiento de corrida (`driver/run-distro.sh`) debe contemplar
  esta espera antes de arrancar cada VM (verificacion previa de
  temperatura; si el host esta caliente, espera y reintenta).

## Media geométrica (resumen general, estilo Phoronix)

Decisión de Francisco 2026-11-30 14:02: el post principal y su chart llevan
la media geométrica como resumen general, además de la tabla por prueba
(que sigue siendo el contenido principal).

- Fórmula: para cada prueba con resultado válido (status `ok`, mediana > 0)
  se toma un puntaje en escala «más es mejor»: la mediana tal cual si la
  prueba es «más es mejor», o `(1/mediana)*100` si es «menos es mejor»
  (segundos, ns). La media geométrica es `exp(media(ln(puntaje)))` sobre
  todas las pruebas incluidas.
- Las pruebas inválidas o ausentes se excluyen; cada JSON anota en
  `summary` el valor, cuántas pruebas entraron (`n_pruebas`) y cuáles.
- OJO: las pruebas tienen escalas muy distintas (MIPS, IOPS, segundos),
  así que el número es un índice resumen dentro de esta misma batería de
  pruebas, no una magnitud física; solo sirve para ordenar las distros en
  esta serie y no sustituye a la tabla por prueba.
- Implementación: `suite/aggregate.py` (función `media_geometrica`, con
  backfill a los JSON) y `suite/assemble.py` (la calcula al ensamblar cada
  corrida nueva); la tabla la muestra en «Media geométrica (resumen
  general)».
