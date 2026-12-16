# DistroRL

**Benchmark propio y ligero para probar distros Linux en igualdad de
condiciones.** Familia RL (Reox Lab). v1.0.0 — 2026-11-30.

Por orden de Francisco (2026-11-30): propio y ligero frente a Phoronix Test
Suite, con las métricas mapeadas a las de Phoronix para ser comparables con
el mundo, **sin instalar ni usar PTS** como harness.

## Qué mide (v1)

| Área | Pruebas |
|---|---|
| CPU | 7-zip 1 hilo y multi, compilación C fija (`-O2`), OpenSSL AES-256-GCM, N-cuerpos en C (reutilizado de comparativa-lenguajes) |
| Memoria | Ancho de banda (sysbench, sustituto de STREAM) y latencia (programa propio) |
| Disco | fio seq 1M + aleatorio 4k, 1 GiB, `direct=1` |
| Base de datos | SQLite con python3 stdlib |
| Sistema | Arranque (`systemd-analyze`) + huella del entorno por corrida |

Metodología: misma VM libvirt para todas las distros (4 vCPU, 8 GiB, virtio),
host en reposo, 3 repeticiones por prueba y mediana, semillas fijas, un JSON
por corrida + tabla agregada. Nada de binarios en el repo.

## Uso

```bash
# Dentro del guest (una vez):
sudo ./suite/install-deps.sh
./suite/run.sh            # escribe resultados/<distro>-<fecha>.json

# Desde Magi (una distro, con carga del host registrada):
./driver/run-distro.sh opensuse-tumbleweed
```

## Documentación

- [`SPEC.md`](SPEC.md): spec completo, tabla de equivalencias DistroRL ↔ PTS,
  sustituciones ligeras documentadas y formato JSON (diseñado para que
  Linuxtlan lo consuma después).
- [`docs/metodologia-vm.md`](docs/metodologia-vm.md): definición de la VM y
  specs del host (Magi).
- [`resultados/tabla-agregada.md`](resultados/tabla-agregada.md): primera
  tabla de resultados.

## Desarrollo

- Regla permanente (Francisco, 2026-11-30): **toda función lleva su
  comentario en español** — qué hace, parámetros, qué devuelve y lo no
  obvio (supuestos, unidades, casos límite). Sin excepciones.

## Licencia

GPLv3. Ver [`LICENSE`](LICENSE).

## Clasificación de la campaña en HAL

De las 82 distribuciones de la campaña, 67 tienen las 15 pruebas válidas.
Las otras 15 carecen de las tres mediciones de arranque. Se muestran por
separado junto con Clear Linux (12/15) y Omarchy (15/15, con desbloqueo
manual incluido en el arranque), ambas medidas fuera de la campaña.

Se asignan 100 puntos a Ubuntu, medida en la primera tanda de HAL con
15/15 pruebas. Se eligió por ser la distribución que la audiencia reconoce
de inmediato, con una corrida completa desde el inicio. Se calcula la media geométrica de los rendimientos
relativos. En cada prueba se publica la mediana y, entre paréntesis, la
desviación estándar muestral. Para el arranque se indica — porque se dispone
de una observación. El umbral de inicio en HAL es de 55 °C (véase SPEC §10).

Se regenera la [tabla](resultados/tabla-agregada.md) antes de generar la
[gráfica del índice](graficas/16-media-geometrica.png). Para las gráficas
se requiere Matplotlib y para la verificación, Pillow.

```bash
python3 suite/aggregate.py --referencia ubuntu
python3 suite/graficas.py
python3 -m unittest discover -s suite
python3 suite/verificar-graficas.py
```

Para cambiar la base se sustituye `ubuntu` por el nombre del archivo sin
fecha ni sufijo del host, por ejemplo `arch`, y se repiten los comandos.
La [validación con Phoronix Test Suite](docs/piloto-pts.md) queda pendiente
para la próxima campaña.
