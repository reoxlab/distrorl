# Extra fuera de la campaña: Clear Linux OS 43800 (extra 84)

**Clear Linux OS 43800** (Intel, descontinuada en 2025): medida en HAL el 2026-12-07
por orden expresa de Francisco (reapertura de la campaña, ~16:55 CST), DESPUÉS del
cierre 82/82. **NO cuenta en las 82: es la extra 84.** Geomean **3886,94 (12/15)**:
la más alta de toda la campaña (Void 3749,40; Omarchy 1087,56).

## Resultado

| Prueba | Mediana | Notas |
|---|---|---|
| 7-zip 1 hilo | 7146,0 MIPS | en el grupo alto (~7100) |
| 7-zip multi | 30036,5 MIPS | grupo alto (~30000) |
| Compilación C | 0,041 s | **la más rápida de la tabla** (resto 0,055–0,107 s) |
| OpenSSL AES-256-GCM | 11739,01 MB/s | grupo alto |
| N-cuerpos C | 2,3163 s | grupo medio (2,19–2,99 s) |
| Memoria BW | 24770,17 MiB/s | por debajo del grupo ~29200; resto del lote 28500–29370 |
| Memoria latencia | 39,07 ns | **la mejor de la tabla** (resto 40,28–59,69 ns; Omarchy 104,42) |
| Disco seq lectura | 8325,2 MiB/s | grupo medio |
| Disco seq escritura | 1848,38 MiB/s | ruidosa (ver abajo) |
| Disco rand 4k lectura | 315836,14 IOPS | grupo alto |
| Disco rand 4k escritura | 103287,63 IOPS | grupo alto |
| SQLite | 0,071 s | grupo rápido |
| Arranque kernel / userspace / gráfico | inválida / inválida / ausente | carrera de arranque (ver abajo) |

Host en reposo en ambas corridas (nota `reposo`, 11 muestras de carga; carga máx.
2,33/1,06/0,66). Kernel 6.15.7-1591.native, glibc 2.41 (la de Zig; la del sistema es
2.42), python 3.13.2, OpenSSL 3.4.1, DE GNOME. VM: 4 vCPU host-passthrough, 7,7 GiB,
virtio qcow2 40 GiB, pc-i440fx-resolute. Entrada en `driver/install/hal-define.py`
en tabla EXTRAS, aparte de LOTES_6.

## Arranque: las 3 pruebas quedan inválidas (carrera, no limitación de Clear)

`t-sys-boot.sh` corre primero en `run.sh`, y el driver solo espera a que SSH
responda. En Clear, SSH abre sesión a los ~6 s de arrancar, pero el arranque no
termina hasta ~12,6 s (el polo largo es `irqbalance.service`, 9,9 s): la prueba
llega con `systemd-analyze` diciendo «Bootup is not yet finished
(FinishTimestampMonotonic=0)» y las 3 pruebas quedan inválidas/ausentes. Se
reprodujo en 2 corridas seguidas (determinista, no suerte). Valores reales del
arranque, medidos fuera de la suite (contexto diagnóstico, NO forman parte del
JSON): kernel 0,570 s, userspace 12,058 s, objetivo gráfico alcanzado a los
12,014 s (diario del arranque del driver); en un arranque posterior: kernel
0,638 s, userspace 10,989 s, gráfico 10,376 s. La suite marca el detalle
«fallo de ejecucion» por defecto cuando el fragmento no trae motivo; el motivo
real es el arranque sin terminar.

## Disco seq escritura: ruidosa entre corridas

Corrida 1 (la oficial): reps 612,81 / 1848,38 / 3605,63 MiB/s, mediana 1848,38.
Corrida 2 (descartada, queda en `/tmp/clear-linux-os-20261207-run2.json`):
mediana 7474,45 MiB/s y geomean 4387,28. Las otras 11 pruebas coinciden entre
ambas corridas dentro de ~1–5 %, así que el vaivén es del fio de escritura
sobre qcow2, no del host. Se conserva la corrida 1 (primera oficial; la
conservadora: geomean menor). No se eligió la corrida 2 por su geomean mayor.

## Instalación y toolchain (desvíos)

- ISO: `clear-43800-live-desktop.iso` (build 43800, 2025-07-21, última de Clear),
  de archive.org, ítem `clear-linux-iso-43800`; md5
  `9e6f1e246448d8ac1de7755c45ad012c`, sha1
  `011f6ce8bc500e0b60780f06e941c79e03cced9c`. El CDN oficial está muerto
  (`cdn.download.clearlinux.org` ni resuelve); no hay otro espejo usable.
- `clr-installer` (masivo por YAML) NO instala offline: particiona y formatea bien,
  pero `swupd os-install` exige el CDN y falla (exit 4). Instalación manual:
  `unsquashfs` del rootfs live a vda3 + `clr-boot-manager` en chroot con efivarfs
  montado (scripts `driver/install/clear-manual-install.sh` y
  `driver/install/clear-fix-boot.sh`). Arranca a GDM con el usuario reox (uid 1000,
  wheel+wheelnopw, sudo sin contraseña).
- Sin gcc nativo (no hay bundle os-core-dev por el CDN muerto). Toolchain: **Zig
  0.15.2 como `gcc`** (`zig cc`, target plano `x86_64-linux-gnu`, sin pin de glibc;
  la suite reporta gcc 20.1.2 y glibc 2.41, que son las de Zig). `install_clearlinux`
  en `suite/install-deps.sh`: libaio 0.3.113 solo estático (zig no enlaza los
  `.os`), fio 3.43, sysbench 1.0.20 (pkg.m4 de pkgconf + envoltorio `strip` sobre
  `zig objcopy`), GNU make/m4/autoconf/automake/libtool desde fuentes, 7-Zip 26.06.
  Los envoltorios gcc/cc añaden `-I/usr/local/include -L/usr/local/lib -lgcc_s`
  (al enlazar). Caveat: los binarios de la suite usan la glibc de Zig, no un gcc
  nativo de Clear. Commit de infra: `cc73e24`.
- OJO: `suite/aggregate.py` reescribe TODOS los JSON de `resultados/` con indent=2
  al regenerar la tabla (el JSON de omarchy, commiteado con indent=1, aparece
  modificado solo por formato; valores idénticos). No tocarlo en este commit.
