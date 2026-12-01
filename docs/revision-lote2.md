# Revisión independiente — Lote 2 (12 distros Debian)

Fecha: 2026-12-01. Revisor: coordinador de cierre (recálculo determinista
con script desde las repeticiones crudas de los JSON; sin modelos).
Alcance: los 12 JSON del Lote 2 en `resultados/` (`*-20261201-hal.json`,
Devuan renombrado a `devuan-20261201-hal.json` en el cierre) y la tabla
agregada (`resultados/tabla-agregada.md`, 28 corridas).

## Veredicto: APROBADO CON OBSERVACIONES

Las 12 medias geométricas coinciden con el recálculo desde las repeticiones
crudas a dos decimales, las 180 celdas del Lote 2 en la tabla agregada
coinciden con los JSON (medianas, `ausente`/`inválida`) y los 12 resúmenes
(geomean + n/15) también. No hay ningún error que invalide la medición de
una distro concreta. Las observaciones son caveats de interpretación, no
errores de cálculo — el principal: **las geomeans de 12/15 no son
comparables con las de 15/15** (ver §3).

## 1. Recálculo (mediana de 3 reps; geomean con menos-es-mejor invertido `(1/x)*100`)

| Distro (VM) | Recálculo | Publicado | Pruebas |
|---|---|---|---|
| sparky | 1243.08 | 1243.08 | 15/15 |
| lmde | 1325.26 | 1325.26 | 15/15 |
| spirallinux | 1395.32 | 1395.32 | 15/15 |
| pureos | 1084.28 | 1084.28 | 15/15 |
| q4os | 1467.11 | 1467.11 | 15/15 |
| linuxlite | 1059.81 | 1059.81 | 15/15 |
| trisquel | 1256.53 | 1256.53 | 15/15 |
| bodhi | 1534.92 | 1534.92 | 15/15 |
| bunsenlabs | 1557.97 | 1557.97 | 15/15 |
| antix | 3575.01 | 3575.01 | 12/15 |
| devuan | 3608.13 | 3608.13 | 12/15 |
| mxlinux | 3407.65 | 3407.65 | 12/15 |

Diferencia recálculo–publicado: 0.00 en las 12. Todas las medianas `ok`
coinciden con la mediana de sus 3 repeticiones.

## 2. Metodología verificada

- **VM idéntica:** 4 vCPU, 7.7–7.8 GiB de RAM, disco virtio qcow2 40G,
  `pc-i440fx-resolute`, host-passthrough en las 12. La diferencia 7.7/7.8 GiB
  es redondeo del reporte, sin efecto.
- **3 repeticiones** en las 12 pruebas no de arranque de las 12 distros.
- **Arranque: 1 observación** en las 9 distros con systemd (reps=1, status
  ok). Sin systemd: antiX y Devuan las 3 en `missing`; MX Linux kernel y
  userspace en `invalid` (fallo de ejecución: no hay `systemd-analyze`) y
  gráfico en `missing`.
- **Host en reposo:** loadavg antes de cada corrida entre 0.06 y 1.38;
  máximo durante la corrida entre 2.27 y 3.01 en las 12. LMDE (Cinnamon)
  no es un caso aparte: antes [0.42, 0.41, 0.50], máximo [2.37, 1.03, 0.74],
  dentro de la banda del lote.
- **Enlaces WP del cierre verificados 12/12** (borradores, autor reox):
  cada post contiene su geomean y `reoxlab.com/?p=1567`.

## 3. Caveat principal: 12/15 no comparable 1:1 (y el ranking engaña)

Las 3 pruebas de arranque son lentas en segundos, es decir, puntajes bajos
que tiran la media geométrica hacia abajo. Al excluirlas, la geomean sube
mecánicamente ~2.3×. Recalculada sobre **las 12 pruebas comunes** a todas,
antiX/Devuan/MX Linux quedan en mitad de tabla, no en cabeza:

| Distro | Geomean 12 comunes | Geomean publicada |
|---|---|---|
| pureos | 3016.17 | 1084.28 (15/15) |
| spirallinux | 3076.03 | 1395.32 (15/15) |
| bodhi | 3141.86 | 1534.92 (15/15) |
| trisquel | 3282.70 | 1256.53 (15/15) |
| mxlinux | 3407.65 | 3407.65 (12/15) |
| antix | 3575.01 | 3575.01 (12/15) |
| devuan | 3608.13 | 3608.13 (12/15) |
| linuxlite | 3696.85 | 1059.81 (15/15) |
| sparky | 3728.96 | 1243.08 (15/15) |
| bunsenlabs | 3798.85 | 1557.97 (15/15) |
| q4os | 3838.59 | 1467.11 (15/15) |
| lmde | 3963.04 | 1325.26 (15/15) |

La tabla agregada y el post insignia (WP 1567, no tocado) deben leer las
12/15 con esta salvedad. Las secciones WP del cierre ya incluyen el aviso
en los 3 posts afectados.

## 4. Identificación de distro: el os-release miente en 5 de 12

`distro.pretty` en los JSON es literalmente el os-release instalado, y en
5 casos no es la distro medida. La identidad real es `host.vm_name` (y el
kernel/escritorio lo corroboran):

| VM | os-release (`pretty`) | Real |
|---|---|---|
| antix | Debian GNU/Linux 13 (trixie) | antiX 26.1 (kernel `6.6.139-antix.1`, fluxbox) |
| mxlinux | Debian GNU/Linux 13 (trixie) | MX Linux 25.3 (xfce) |
| q4os | Debian GNU/Linux 13 (trixie) | Q4OS 6.11 (plasma) |
| spirallinux | Debian GNU/Linux 12 (bookworm) | SpiralLinux (kernel `6.5.0-0.deb12.1`, lightdm) |
| bodhi | Ubuntu 22.04 LTS | Bodhi Linux 7.0 (kernel `5.15.0-78-generic`, enlightenment) |

La tabla agregada desambigua con el sufijo `(vm)` cuando el pretty colisiona
(`…(antix)`, `…(mxlinux)`, `…(q4os)`), pero **SpiralLinux aparece como
`Debian GNU/Linux 12 (bookworm)` sin sufijo y Bodhi como `Ubuntu 22.04 LTS`
sin sufijo**: un lector de la tabla sola las confunde con Debian 12 y
Ubuntu 22.04. Las secciones WP del cierre usan los nombres reales. Para el
chart final de las 82 conviene etiquetar por VM, no por os-release.

## 5. Varianza: dos pruebas frágiles con mediana de 3

- **SQLite:** en 6 distros la 1.ª repetición es ~5–10× más lenta que las
  otras dos (p. ej. trisquel [1.042, 0.097, 0.095] s; bodhi [1.633, 0.157,
  0.157] s; mxlinux, pureos, spirallinux, devuan igual). Patrón de caché
  fría; la mediana lo rescata, pero con n=3 una sola repetición caliente
  más bastaría para mover la mediana.
- **Escritura secuencial de disco:** CV (desv./mediana) de 0.44 a 0.91 en
  6 distros (trisquel 0.91, mxlinux 0.77, linuxlite 0.62, antix 0.62,
  sparky 0.60, devuan 0.44; p. ej. linuxlite [1397, 3835, 7211] MiB/s).
  Es la prueba menos estable del lote; sus medianas son orientativas.
- **Arranques n=1:** ruidosos por diseño; no usarlos para ordenar distros
  cercanas (p. ej. bodhi 1534.92 vs bunsenlabs 1557.97 difieren 1.5 %).

## 6. Pendiente / fuera de alcance

- No se re-midió nada; la revisión es solo de los datos entregados.
- Decisiones abiertas para Francisco (no decididas aquí): Fedora Everything
  netinst vs Live; re-medir Manjaro; btrfs en openSUSE.
- El chart completo de las 82 distros es entregable final de la campaña,
  no de este lote.
