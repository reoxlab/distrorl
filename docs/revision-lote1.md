# Revisión independiente del Lote 1 de DistroRL

> Autor: Codex como rixuko (modelo gpt-6.2-sol, 48,652 tokens), sesión 01a230da-c7e7-7631-adc4-cd814c078a9e, 2026-12-01.
> Repo verificado: rama dev, commit 942535c21d1bcad61644325d0a1c197fc4fe7d14.
> Nota: el sandbox de Codex era de solo lectura y rechazó la escritura del archivo; la revisión se recuperó íntegra del log de la sesión (primera ocurrencia completa).

**Veredicto: APROBADO CON OBSERVACIONES.** Las diez medias geométricas coinciden con los JSON y la tabla agregada a dos decimales. Se verificaron las 150 medianas a partir de las repeticiones crudas. El cumplimiento del umbral térmico de 55 °C queda pendiente de verificación para las diez corridas. Con la evidencia disponible, no se identificó un error que invalide la medición de un sabor concreto.

## 1. Recálculo y discrepancias

Se recalculó la media geométrica sin ejecutar `suite/aggregate.py`. Se incluyeron las pruebas con `status = ok` y mediana positiva. Para las métricas donde un valor menor es mejor, se calculó `(1/x) × 100`, donde `x` es la mediana de la prueba. Para las demás se usó la mediana directamente. Se obtuvo la media geométrica mediante la exponencial del promedio de los logaritmos de los 15 puntajes.

La Tabla 1 muestra el recálculo a ocho decimales y los valores publicados. La diferencia entre el recálculo redondeado a dos decimales y cada valor publicado es **0.00 en los diez sabores**. También coinciden las 150 celdas de métricas, incluidas sus unidades, entre los JSON y la tabla agregada.

**Tabla 1. Medias geométricas del Lote 1**

| Sabor (`host.vm_name`) | Recálculo | JSON | Tabla agregada | Pruebas |
|---|---:|---:|---:|---:|
| edubuntu | 1591.25638299 | 1591.26 | 1591.26 | 15/15 |
| kubuntu | 1435.75297899 | 1435.75 | 1435.75 | 15/15 |
| lubuntu | 1266.18491177 | 1266.18 | 1266.18 | 15/15 |
| ubuntubudgie | 1239.82799341 | 1239.83 | 1239.83 | 15/15 |
| ubuntucinnamon | 1374.37498176 | 1374.37 | 1374.37 | 15/15 |
| ubuntukylin | 1392.05355221 | 1392.05 | 1392.05 | 15/15 |
| ubuntumate | 1363.25249760 | 1363.25 | 1363.25 | 15/15 |
| ubuntustudio | 1162.24029968 | 1162.24 | 1162.24 | 15/15 |
| ubuntuunity | 1282.25316551 | 1282.25 | 1282.25 | 15/15 |
| xubuntu | 1158.87869566 | 1158.88 | 1158.88 | 15/15 |

## 2. Integridad e identificación

Cada JSON registra HAL como host, contiene 15 pruebas `ok` con mediana positiva e incluye `vm_name`, `load_note`, `loadavg_before`, `loadavg_max_during` y `load_samples`. También están presentes y poblados `env.kernel`, `env.gcc` y `env.desktop`. En los diez archivos, `summary.n_pruebas` vale 15 y `summary.pruebas` enumera las pruebas incluidas en el recálculo.

La tabla usa el `vm_name` correcto en las dos colisiones de `pretty`. Para `Ubuntu 26.10` se distinguen Edubuntu, Kylin y MATE. Para `Ubuntu 26.04.1 LTS` se distinguen Kubuntu, Lubuntu, Budgie, Cinnamon, Studio y Xubuntu, además de Ubuntu base, que queda fuera del lote. Ubuntu Unity aparece como `Ubuntu 26.04 LTS`, etiqueta única en la tabla.

## 3. Metodología frente al SPEC

- **Repeticiones.** Se verificaron tres repeticiones para cada una de las 12 pruebas de CPU, memoria, disco y SQLite, y una observación para cada una de las tres métricas de arranque. Las 150 medianas coinciden con las calculadas a partir de `reps`.
- **Configuración de VM.** Los diez JSON registran cuatro vCPU, `host-passthrough`, máquina `pc-i440fx-resolute` y disco `virtio qcow2 40G`. La plantilla descrita en `driver/install/hal-define.py` conserva los 8 GiB asignados y UEFI/OVMF. Los JSON carecen del XML efectivo y de un campo de firmware por corrida. El valor `vm.ram_gib` procede de `MemTotal` del invitado. Edubuntu registra **7.2 GiB** y los otros nueve sabores **7.7 GiB**. La diferencia de memoria visible es verificable. La asignación efectiva de 8 GiB y su igualdad entre corridas quedan pendientes de comprobación con los XML.
- **Temperatura.** El umbral de HAL se documenta en `docs/metodologia-vm.md`. Ningún JSON conserva la lectura inicial de `Package id 0`. El driver puede seguir si falta la lectura o si se agota la espera de 15 minutos, y trunca la parte decimal antes de comparar con 55. Por lo tanto, queda sin acreditar el cumplimiento de **≤55 °C en las diez corridas**.
- **Carga.** La Tabla 2 recoge las ternas de 1, 5 y 15 minutos. Nueve corridas se etiquetan `reposo` y sus máximos de un minuto están entre **2.18 y 2.57**. Cinnamon es la única marcada con carga moderada, con **0.16** inicial y **4.06** de máximo a un minuto. Unity (**0.43 / 1.95 / 2.39**) y Kylin (**0.25 / 1.43 / 1.79**) muestran una carga reciente mayor en las ventanas largas. El muestreo empieza con la VM ya arrancada y después de instalar dependencias. Por lo tanto, `loadavg_before` acredita la primera muestra de la suite y deja sin verificar la carga previa al arranque de la VM.

**Tabla 2. Carga de HAL y número de muestras por corrida**

| Sabor | Carga inicial | Máximos durante la suite | Muestras |
|---|---|---|---:|
| edubuntu | 0.48 / 0.31 / 0.57 | 2.42 / 1.02 / 0.81 | 11 |
| kubuntu | 0.68 / 0.23 / 0.21 | 2.46 / 1.01 / 0.54 | 12 |
| lubuntu | 1.02 / 0.54 / 0.45 | 2.52 / 1.17 / 0.72 | 11 |
| ubuntubudgie | 0.59 / 0.95 / 1.06 | 2.30 / 1.50 / 1.25 | 11 |
| ubuntucinnamon | 0.16 / 0.16 / 0.34 | 4.06 / 1.45 / 0.79 | 11 |
| ubuntukylin | 0.25 / 1.43 / 1.79 | 2.18 / 1.67 / 1.83 | 11 |
| ubuntumate | 0.27 / 0.30 / 0.85 | 2.41 / 1.04 / 1.03 | 11 |
| ubuntustudio | 0.36 / 0.57 / 0.91 | 2.57 / 1.20 / 1.09 | 11 |
| ubuntuunity | 0.43 / 1.95 / 2.39 | 2.51 / 2.06 / 2.39 | 11 |
| xubuntu | 0.23 / 0.28 / 0.77 | 2.32 / 0.98 / 0.96 | 11 |

## 4. Salvedades en orden de importancia

1. **Condiciones iniciales de HAL.** La falta de temperatura registrada y de una muestra de carga anterior al arranque afecta la verificación de todo el lote. En Cinnamon, la bitácora atribuye el pico de **4.06** a la propia VM e indica que el entrenamiento ya había terminado. El `loadavg` agregado por sí solo no permite verificar esa atribución.
2. **Dispersión de escritura.** En escritura secuencial, Kubuntu registró **3878.79, 458.58 y 3737.23 MiB/s**. Xubuntu registró **1302.80, 3835.21 y 423.49 MiB/s**. En escritura aleatoria de 4 KiB, Edubuntu registró **102640.56, 64983.64 y 66181.27 IOPS**. Se verificaron las medianas publicadas. La dispersión limita la interpretación de las diferencias de escritura y su contribución al índice.
3. **Arranque de una sola observación.** En espacio de usuario se registraron **23.317 s** en Ubuntu Studio y **21.239 s** en Xubuntu, frente a **3.551 s** en Edubuntu y **3.167 s** en Kubuntu. Cada cifra procede de un solo arranque y la batería incorpora tres métricas de ese mismo evento. No se puede estimar la variabilidad entre arranques ni aislar el efecto del escritorio con esos datos.
4. **Autoinstall y rescates.** `openssh-server` faltaba en el *pool* de las ISO de Edubuntu y Budgie. Curtin dejaba las fuentes de APT restringidas al CD-ROM y se observaron fallos con código 100. También se documentaron fallos en `late-commands` y problemas de DNS o `/dev/pts` durante los rescates. La instalación en `chroot` persistió en Edubuntu. En Budgie, Cinnamon y Kylin persistieron las claves del host, pero faltaba `sshd` tras el arranque y se instaló el paquete desde el sistema arrancado. La nota sobre Kylin se contradice entre las secciones 7 y 8. La primera lo cita como validación del arreglo no interactivo y la segunda registra que ese mismo arreglo falló y requirió rescate.
5. **Reinstalación de Lubuntu y UUID.** Se pospuso la primera medición con HAL a **80 °C** y el disco se recreó para Budgie antes de medir. En la reinstalación, `hal-define.py` encontró el dominio existente con otro UUID y quedó activa una definición sin CD-ROM, lo que impidió arrancar la sesión live. La restauración desde un XML con UUID anterior también podía fallar. La corrida publicada corresponde a la reinstalación con Calamares.
6. **Detección del escritorio.** La huella por SSH prueba primero variables de sesión y procesos. Si no identifica el escritorio, toma un archivo de sesión instalado. Ese último mecanismo puede devolver una sesión distinta de la activa, como documenta `suite/env.py` para Unity y MATE. Los diez campos están poblados y la identidad de cada sabor se verificó por `host.vm_name`.