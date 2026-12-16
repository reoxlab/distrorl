# Resultados DistroRL

Un JSON por corrida: `<distro>-<AAAAMMDD>[-hal].json` (ver `SPEC.md` §7).
El sufijo `-hal` distingue las corridas medidas en HAL de la corrida
invalidada de Magi (ver abajo). La tabla agregada
(`tabla-agregada.md`) se genera con `suite/aggregate.py`; nunca se
edita a mano. `aggregate.py` solo lee los `*.json` directamente bajo
`resultados/`; lo que esta en subcarpetas no entra en la tabla.

Primera tanda (v1.0.0, 2026-11-30): las 6 distros base se miden en HAL
(host i5-11260H, 12 hilos), una por una, con pausa de enfriamiento
entre cada una (Package id 0 <= 55 C; ver `docs/metodologia-vm.md`).

## INVALIDADO: `invalidados/opensuse-tumbleweed-20261130-magi.json` (medido en Magi)

**NO CITAR COMO VALIDO.** Este JSON se midio en Magi el 2026-11-30
~10:35, antes de la decision de Francisco del 2026-11-30 12:31:
**todos los benchmarks van en HAL, sin excepcion**. La CPU de Magi
(i7-7700) difiere de la de HAL (i5-11260H), asi que el resultado no es
comparable con el resto de la serie. Queda invalidado; **re-medido en HAL el 2026-11-30** (ver `resultados/opensuse-tumbleweed-20261130-hal.json`). Se conserva el archivo solo
como registro historico en `resultados/invalidados/`; no entra en
`tabla-agregada.md` ni en ningun chart.
