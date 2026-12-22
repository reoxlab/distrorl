# DistroRL

**Benchmark propio y ligero para probar distros Linux en igualdad de
condiciones.** Proyecto de [Distronautas](https://distronautas.com/benchmarks/)
y Reox Lab. Suite v2 — 2026-12-21.

Propio y ligero frente a Phoronix Test Suite, con las métricas mapeadas a
las de Phoronix para ser comparables con el mundo, **sin instalar ni usar
PTS** como harness. Python es el controlador oficial; la implementación en
Rust se validó equivalente (sesgo de compilación −2,3 %).

## Qué mide (suite v2, 16 pruebas)

| Categoría | Pruebas |
|---|---|
| CPU (5) | 7-zip 1 hilo y multi, compilación C fija (`-O2`), OpenSSL AES-256-GCM, N-cuerpos en C |
| Memoria (2) | Ancho de banda (sysbench) y latencia (programa propio) |
| Disco (5) | fio secuencial 1M y aleatorio 4k (lectura/escritura, 1 GiB, `direct=1`) + SQLite con python3 stdlib |
| Arranque (3) | Kernel, userspace y hasta el objetivo por defecto (`graphical.target` en escritorio, `multi-user.target` en servidor), vía `systemd-analyze` |
| Red (1) | `net-tcp`: TCP loopback + host↔invitado por virtio-net, en Gbit/s. Sin internet: se mide la pila del kernel y el driver, no el proveedor |

## Rating y desglose

- **Referencia: Ubuntu Server 26.04 LTS = 100.** Ubuntu Desktop y los
  sabores (Kubuntu, Edubuntu…) son filas propias medidas.
- Rating por prueba: `100 × mediana/referencia` si mayor es mejor;
  `100 × referencia/mediana` si menor es mejor (tiempos). 120 = 20 % mejor
  que Ubuntu Server en esa prueba.
- Rating por categoría: media geométrica de sus pruebas. **Rating global:
  media geométrica de las 5 categorías con igual peso**, para que CPU
  (5 pruebas) no domine sobre Red (1 prueba).
- Cada corrida guarda por prueba repeticiones, mediana, desviación, unidad
  y sentido; el desglose por prueba y categoría se publica en la tabla de
  [distronautas.com/benchmarks](https://distronautas.com/benchmarks/).
- Cobertura parcial (menos de 16/16, p. ej. Alpine sin systemd): se muestra
  el desglose válido, **sin rating global** comparable. Nunca se rellena
  una prueba fallida con cero ni con 100.

## Metodología

- Misma VM libvirt/KVM para todas las distros: **4 vCPU host-passthrough,
  8 GiB RAM, 40 GiB virtio**, en HAL-9000 (Dell G15 5511, Intel i5-11260H,
  Ubuntu Server 26.04 LTS, QEMU/KVM + libvirt).
- **Una sola VM a la vez**, host en reposo y temperatura igualada
  (≤55 °C) antes de cada medición; el ventilador no se toca midiendo.
- 3 repeticiones por prueba, mediana, semillas fijas, un JSON por corrida
  con la huella del entorno. Nada de binarios en el repo.
- Campaña en curso: mínimo 363 distros (descargar → instalar → medir →
  verificar JSON → borrar la ISO), resultados en Distronautas conforme
  cierran. Las versiones rolling se etiquetan con su snapshot/ISO y fecha.

Primeros resultados v2 (2026-12-21): Manjaro 111,43 · Arch 111,22 ·
Ubuntu Desktop 107,49 · Fedora 100,98 · Ubuntu Server 100,00 (referencia) ·
Debian 99,95 · openSUSE Tumbleweed 99,84 · Alpine parcial 13/16.

## Uso

```bash
# Dentro del guest (una vez):
sudo ./suite/install-deps.sh
./suite/run.sh            # escribe resultados/<distro>-<fecha>.json

# Desde el host (una distro, con carga del host registrada):
./driver/run-distro.sh opensuse-tumbleweed
```

## Documentación

- [`SPEC.md`](SPEC.md): spec completo, tabla de equivalencias DistroRL ↔ PTS,
  sustituciones ligeras documentadas y formato JSON.
- [`docs/metodologia-vm.md`](docs/metodologia-vm.md): definición de la VM y
  specs del host.
- [`resultados/tabla-agregada.md`](resultados/tabla-agregada.md): tabla de
  resultados de la campaña.

## Desarrollo

- Regla permanente (Francisco, 2026-11-30): **toda función lleva su
  comentario en español** — qué hace, parámetros, qué devuelve y lo no
  obvio (supuestos, unidades, casos límite). Sin excepciones.
- Trabajo en `dev`; `main` recibe solo versiones cerradas.

## Licencia

GPLv3. Ver [`LICENSE`](LICENSE).
