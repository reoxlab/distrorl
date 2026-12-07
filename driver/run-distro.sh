#!/usr/bin/env bash
# DistroRL driver/run-distro.sh (lado HAL): corre la suite en una VM y trae
# el JSON con la carga del host registrada.
# Uso: ./driver/run-distro.sh <nombre-vm> [fecha AAAAMMDD]
# Requiere en HAL: virsh, sshpass, python3, sensors (lm-sensors). Credenciales del guest: reox/reoxlab.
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

# Espera a que el host se enfrie antes de medir (protocolo 2026-11-30 12:31:
# entre distros, pausa de enfriamiento; el ritmo lento es por diseno).
# Parametros: ninguno. Devuelve: 0 siempre (si no hay lectura de sensors,
# avisa y sigue sin esperar). Supuesto: lm-sensors instalado; el sensor es
# coretemp Package id 0. Umbral 55 C (reposo en vacio en HAL: 48-49 C).
# Espera hasta 15 minutos, mirando cada 60 s.
esperar_enfriamiento() {
    local temp intentos
    intentos=0
    while [ "$intentos" -lt 15 ]; do
        temp=$(sensors 2>/dev/null | grep "Package id 0" | grep -o "[0-9][0-9]*\.[0-9]" | head -1)
        if [ -z "$temp" ]; then echo "AVISO: sin lectura de sensors; se mide sin esperar enfriamiento"; return 0; fi
        temp=${temp%.*}
        if [ "$temp" -le 55 ]; then echo "Host frio: Package id 0 a $temp C; se arranca la medicion"; return 0; fi
        echo "Host caliente: Package id 0 a $temp C; esperando 60 s (intento $((intentos+1))/15)"
        sleep 60
        intentos=$((intentos+1))
    done
    echo "AVISO: tras 15 min el host sigue por encima de 55 C; se mide igual y se anota la temperatura de partida en el JSON"
    return 0
}

echo "== DistroRL driver — VM $VM — $DATE =="
esperar_enfriamiento
virsh start "$VM" 2>&1 | head -2
# Deteccion de IP con SSH: virsh domifaddr puede devolver varias IPs para la
# misma MAC (un lease viejo de la sesion live y el vigente, p. ej. kubuntu
# .211/.212). Se prueban de la mas reciente a la mas antigua (tac) y se queda
# la primera que responde por SSH; se reintenta hasta 36 veces (~3 min).
# Parametros: ninguno. Devuelve: 0 con IP fijada, o 1 si ninguna responde.
detectar_ip_ssh() {
    local cand
    for _ in $(seq 1 36); do
        for cand in $(virsh domifaddr "$VM" 2>/dev/null | awk '/192\.168\.122\./ {print $4}' | cut -d/ -f1 | tac); do
            IP="$cand"
            if ssh_guest "echo SSH-OK" 2>/dev/null | grep -q SSH-OK; then
                echo "IP del guest: $IP"
                return 0
            fi
        done
        IP=""
        sleep 5
    done
    return 1
}

# IP fija por entorno (Tails 7.18, 2026-12-07): el anonimato de MAC de
# Tails falsifica la MAC del guest, asi que el lease DHCP queda bajo otra
# MAC y `virsh domifaddr` no devuelve ninguna IP para la VM; el driver
# no puede detectar la IP solo. Con DISTRORL_GUEST_IP se salta la
# deteccion (la IP se lee en el guest con `ip -br a`). Sin la variable,
# el comportamiento es el de siempre.
IP="${DISTRORL_GUEST_IP:-}"
if [ -z "$IP" ]; then
    detectar_ip_ssh || { echo "ERROR: sin IP con SSH para $VM" >&2; exit 1; }
else
    echo "IP del guest (fija por DISTRORL_GUEST_IP): $IP"
    ssh_guest "echo SSH-OK" 2>/dev/null | grep -q SSH-OK || { echo "ERROR: sin SSH en $IP" >&2; exit 1; }
fi

echo "== copiando suite =="
ssh_guest "rm -rf ~/distrorl && mkdir -p ~/distrorl" >/dev/null
sshpass -p "$GUEST_PASS" scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o LogLevel=ERROR -r "$SUITE" "$GUEST_USER@$IP:~/distrorl/suite" \
    || { echo "ERROR: scp de la suite" >&2; exit 1; }

echo "== instalando dependencias dentro del guest =="
# Vanilla OS 3 no trae sudo (ni apt): install-deps.sh corre como el
# usuario reox y extrae las dependencias a su home (ver
# install_apt_vanillaos en suite/install-deps.sh); en el resto de
# distros va con sudo -S como siempre.
GUEST_ID=$(ssh_guest "grep ^ID= /etc/os-release | cut -d= -f2 | tr -d '\"'" | tr -d '\r')
# Tiny Core no trae bash en la base (solo ash): install-deps.sh y
# run.sh usan #!/usr/bin/env bash, asi que bash.tcz se instala antes
# de correr install-deps.sh (tce-load como reox: rechaza root y llama
# a sudo por dentro, que es NOPASSWD para reox; ver install_tinycore).
if [ "$GUEST_ID" = "tinycore" ]; then
    ssh_guest "tce-load -wi bash" 2>&1 | tail -3
fi
if [ "$GUEST_ID" = "vanilla" ]; then
    ssh_guest "~/distrorl/suite/install-deps.sh" 2>&1 | tail -12
else
    ssh_guest "echo $GUEST_PASS | sudo -S ~/distrorl/suite/install-deps.sh" 2>&1 | tail -12
fi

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
