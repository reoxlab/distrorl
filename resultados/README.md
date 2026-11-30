# Resultados DistroRL

Un JSON por corrida: `<distro>-<AAAAMMDD>.json` (ver `SPEC.md` §7).
La tabla agregada (`tabla-agregada.md`) se genera con
`suite/aggregate.py`; nunca se edita a mano.

Primera tanda (v1.0.0, 2026-11-30): solo openSUSE Tumbleweed tiene VM
instalada; las otras 5 distros están pendientes de instalación
(ver `docs/metodologia-vm.md`).

## INVALIDADO: `opensuse-tumbleweed-20261130.json` (medido en Magi)

**NO CITAR COMO VALIDO.** Este JSON se midio en Magi el 2026-11-30
~10:35, antes de la decision de Francisco del 2026-11-30 12:31:
**todos los benchmarks van en HAL, sin excepcion**. La CPU de Magi
(i7-7700) difiere de la de HAL (i5-11260H), asi que el resultado no es
comparable con el resto de la serie. Queda invalidado y **pendiente de
re-medir en HAL** como las demas distros. Se conserva el archivo solo
como registro historico; no entra en `tabla-agregada.md` ni en ningun
chart hasta su re-medicion en HAL.
