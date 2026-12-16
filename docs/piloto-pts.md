# Validación cruzada con Phoronix Test Suite (PTS)

Se propone contrastar el orden de las distribuciones en cargas comparables.
El piloto queda pendiente de validación. Se ejecutará por separado en
copias de las máquinas virtuales de HAL una vez cerrada la próxima campaña.
Se conservarán intactos los JSON de DistroRL.

## Selección y piloto

Se fijará la revisión de DistroRL y se archivará `graficas/valores-graficados.json`.
Se tomarán las primeras diez distribuciones de `ranking` y se añadirá la
referencia como control si queda fuera. Para obtener los nombres se usará

```bash
python3 -c 'import json; d=json.load(open("graficas/valores-graficados.json")); print(*d["ranking"][:10], "control", d["referencia"])'
```

Primero se probarán el control y la primera clasificada. Se registrarán
la versión de PTS, el identificador con versión de cada perfil, las opciones
disponibles, la orden efectiva, la versión del ejecutable y las unidades.
Se proponen los siguientes perfiles de acuerdo con SPEC §4. Su disponibilidad
y opciones se verificarán en el piloto antes de fijar el conjunto común.

| Perfil candidato | Condición para el contraste |
|---|---|
| pts/compress-7zip | Separar uno y cuatro hilos, comparar la misma puntuación en MIPS |
| pts/openssl | AES-256-GCM, bloque de 16 kB, misma definición de MB/s |
| pts/fio | 1 GiB, acceso directo, mismo motor y profundidad efectiva, lectura y escritura por separado, bloques de 1 MiB secuenciales o 4 KiB aleatorios |
| pts/stream, pts/build-linux-kernel, pts/sqlite | Contrastes exploratorios por diferencias de carga, fuera del índice común |

Si una opción difiere, se documentará y se excluirá ese par de pruebas
para todas las distribuciones. Si no queda una carga comparable se detendrá
el contraste. No se imputarán valores de arranque, latencia ni N-cuerpos.

## Medición y contraste

1. Se prepararán las dependencias antes de medir. Se restaurará la misma
   configuración de 4 CPU virtuales, 8 GiB y disco virtio. Se alternará el
   orden de las dos suites entre distribuciones y se anotará el orden real.
2. Antes de cada sesión se registrarán hora, carga del host y temperatura
   de HAL sin máquinas virtuales. Si falta la lectura o supera 55 °C tras
   15 minutos, se aplazará la sesión del piloto.
3. Se guardarán por separado las salidas originales, tres repeticiones
   válidas por carga, mediana y desviación estándar muestral. Se anotarán
   repeticiones automáticas adicionales y fallos. Se repetirá una sesión
   fallida antes de excluir una distribución, conservando ambos registros.
4. Se exigirá el control y al menos ocho de las diez seleccionadas con el
   mismo conjunto de cargas. Si quedan menos, el contraste seguirá pendiente.
   Se recalculará el índice de SPEC §10 en ambas suites con el mismo control,
   sustituyendo 15 por el número de cargas comunes y respetando su sentido.
5. Se publicarán los dos índices por distribución, diferencia de puestos
   y correlación de Spearman de los puestos con rangos medios en los empates.
   Se excluirá del cálculo el control añadido. Si todos los valores de una
   serie coinciden, la correlación queda indefinida. Se revisarán las mayores
   discrepancias por carga contra las repeticiones y versiones registradas.

El contraste se limita al grupo seleccionado y a las cargas comunes.
No permite validar por sí solo la clasificación completa de 15 pruebas.
