#!/usr/bin/env bash
# DistroRL driver/run-distro.sh (lado Magi): corre la suite en una VM y trae
# el JSON con la carga del host registrada.
# Uso: ./driver/run-distro.sh <nombre-vm> [fecha AAAAMMDD]
# Requiere en Magi: virsh, sshpass, python3. Credenciales del guest: reox/reoxlab.
# La VM debe existir en libvirt con la definicion DistroRL (ver docs/metodologia-vm.md).
set -u
VM="${1:?uso: run-distro.sh <nombre-vm> [fecha]}"
DATE="${2:-$(date +%Y%m%d)}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SUITE="$ROOT/suite"
GUEST_USER="reox"
GUEST_PASS="reoxlab"
LOADLOG="/tmp/distrorl-load-$VM-$DATE.log"

# Ejecuta un comando dentro del guest por SSH con la contrasena demo.
# Parametros: $1 = comando a ejecutar en el guest (una cadena).
# Devuelve: la salida del comando; el codigo de salida es el del ssh.
# Supuesto: la variable IP ya esta fijada (la pone el driver tras
# virsh domifaddr) y sshpass esta instalado en Magi. La contrasena
# (reoxlab) es la demo de la serie, no un secreto.
ssh_guest() { sshpass -p "$GUEST_PASS" ssh -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=15 \
    "$GUEST_USER@$IP" "$1"; }

echo "== DistroRL driver — VM $VM — $DATE =="
virsh start "$VM" 2>&1 | head -2
IP=""
for _ in $(seq 1 36); do
    IP=$(virsh domifaddr "$VM" 2>/dev/null | awk '/192\.168\.122\./ {print $4}' | cut -d/ -f1 | head -1)
    [ -n "$IP" ] && break
    sleep 5
done
[ -z "$IP" ] && { echo "ERROR: sin IP para $VM" >&2; exit 1; }
echo "IP del guest: $IP"
for _ in $(seq 1 60); do
    ssh_guest "echo SSH-OK" 2>/dev/null | grep -q SSH-OK && break
    sleep 5
done
ssh_guest "echo SSH-OK" 2>/dev/null | grep -q SSH-OK || { echo "ERROR: sin SSH a $IP" >&2; exit 1; }

echo "== copiando suite =="
ssh_guest "rm -rf ~/distrorl && mkdir -p ~/distrorl" >/dev/null
sshpass -p "$GUEST_PASS" scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o LogLevel=ERROR -r "$SUITE" "$GUEST_USER@$IP:~/distrorl/suite" \
    || { echo "ERROR: scp de la suite" >&2; exit 1; }

echo "== instalando dependencias dentro del guest =="
ssh_guest "echo $GUEST_PASS | sudo -S ~/distrorl/suite/install-deps.sh" 2>&1 | tail -12

echo "== muestreo de carga del host (cada 20 s) =="
: > "$LOADLOG"
( while true; do date +%s; cat /proc/loadavg; sleep 20; done > "$LOADLOG" 2>&1 & echo $! > /tmp/distrorl-load-$VM.pid )

echo "== corriendo la suite en el guest =="
ssh_guest "cd ~/distrorl && ./suite/run.sh ~/distrorl/resultados" 2>&1 | tail -25
kill "$(cat /tmp/distrorl-load-$VM.pid)" 2>/dev/null

echo "== trayendo el JSON =="
mkdir -p "$ROOT/resultados"
JSON=$(ssh_guest "ls ~/distrorl/resultados/*.json | head -1")
[ -z "$JSON" ] && { echo "ERROR: el guest no produjo JSON" >&2; exit 1; }
BASENAME=$(basename "$JSON")
sshpass -p "$GUEST_PASS" scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o LogLevel=ERROR "$GUEST_USER@$IP:$JSON" "$ROOT/resultados/$BASENAME" \
    || { echo "ERROR: scp del JSON" >&2; exit 1; }
python3 "$ROOT/driver/merge-host.py" "$ROOT/resultados/$BASENAME" "$LOADLOG" "$VM"

echo "== apagando la VM =="
ssh_guest "echo $GUEST_PASS | sudo -S poweroff" >/dev/null 2>&1 || virsh shutdown "$VM" >/dev/null 2>&1
echo "JSON: $ROOT/resultados/$BASENAME"
python3 "$ROOT/suite/aggregate.py" "$ROOT/resultados"
