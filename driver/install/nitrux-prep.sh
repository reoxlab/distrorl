#!/usr/bin/env bash
# prep-nitrux.sh: prepara Nitrux 7.0.0 (Lote 6 DistroRL) para la medicion.
# Nitrux bloquea apt/dpkg (wrapper /usr/bin/nx-pkgmgr-policy) y no trae
# /etc/apt: no hay gestor de paquetes en el sistema. Por eso aqui se
# descargan los .deb de Debian unstable (sid) y se extraen a /usr/local
# (patron endless), y fio se compila desde fuentes (precedente artix).
# Ejecutar como root (sudo bash prep-nitrux.sh). Idempotente: si un
# binario ya existe, se salta su instalacion.
# OJO: el overlay de Nitrux usa un tmpfs como upperdir: todo lo que
# instala este script se pierde al reiniciar. Despues de correrlo hay
# que ejecutar nitrux-persist.sh (en la misma sesion, sin reiniciar),
# que copia lo instalado al lowerdir persistente (/media/root-ro) junto
# con la contrasena demo reoxlab y la MAC fija.
set -u
BASE="https://deb.debian.org/debian"
DEBS_DIR="/tmp/debs"
LOG="/tmp/prep-nitrux.log"

# Imprime un mensaje con marca de tiempo en stdout y en el log.
# Parametros: el mensaje. No devuelve nada util.
log() {
    echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"
}

# Descarga un .deb de sid si no esta ya en /tmp/debs.
# Parametros: ruta del pool (p. ej. pool/main/o/openssh/...) y nombre del
# fichero. Devuelve 0 si el fichero queda en $DEBS_DIR.
descarga_deb() {
    local ruta="$1" fichero="$2"
    mkdir -p "$DEBS_DIR"
    if [ -s "$DEBS_DIR/$fichero" ]; then
        log "deb ya presente: $fichero"
        return 0
    fi
    log "descargando $fichero ..."
    curl -fsSL -o "$DEBS_DIR/$fichero" "$BASE/$ruta/$fichero"
}

# Extrae un .deb a /usr/local (usr/*) y a /etc (etc/*, si lo trae).
# Parametros: nombre del fichero .deb en $DEBS_DIR.
# Usa un staging temporal y copia con cp -a; no toca /usr del sistema
# salvo los enlaces que crea el llamador. Devuelve 0 si extrajo algo.
extrae_deb() {
    local fichero="$1" stage
    stage="$(mktemp -d)"
    (cd "$stage" && ar x "$DEBS_DIR/$fichero" && tar -xf data.tar.*)
    if [ -d "$stage/usr" ]; then
        cp -a "$stage/usr/." /usr/local/
        log "extraido a /usr/local: $fichero"
    fi
    if [ -d "$stage/etc" ]; then
        cp -a "$stage/etc/." /etc/
        log "extraido a /etc: $fichero"
    fi
    rm -rf "$stage"
}

: > "$LOG"
log "=== prep-nitrux: inicio ==="

# --- 1. .deb de OpenSSH 10.6p2-1 (sid) + libwtmpdb0 (unica lib que falta) ---
descarga_deb "pool/main/o/openssh" "openssh-server_10.6p2-1_amd64.deb"
descarga_deb "pool/main/o/openssh" "openssh-client_10.6p2-1_amd64.deb"
descarga_deb "pool/main/o/openssh" "openssh-common_10.6p2-1_amd64.deb"
descarga_deb "pool/main/o/openssh" "openssh-sftp-server_10.6p2-1_amd64.deb"
descarga_deb "pool/main/w/wtmpdb" "libwtmpdb0_0.75.0-6_amd64.deb"

# --- 2. .deb de sysbench 1.0.20 + libluajit (unica lib que le falta) ---
descarga_deb "pool/main/s/sysbench" "sysbench_1.0.20+ds-9_amd64.deb"
descarga_deb "pool/main/l/luajit" "libluajit-5.1-2_2.1.0+openresty20251030-1+b2_amd64.deb"

# --- 3. libaio-dev: solo hacen falta las cabeceras para compilar fio ---
descarga_deb "pool/main/liba/libaio" "libaio-dev_0.3.113-10_amd64.deb"

for deb in openssh-server_10.6p2-1_amd64.deb openssh-client_10.6p2-1_amd64.deb \
            openssh-common_10.6p2-1_amd64.deb openssh-sftp-server_10.6p2-1_amd64.deb \
            libwtmpdb0_0.75.0-6_amd64.deb sysbench_1.0.20+ds-9_amd64.deb \
            libluajit-5.1-2_2.1.0+openresty20251030-1+b2_amd64.deb \
            libaio-dev_0.3.113-10_amd64.deb; do
    extrae_deb "$deb"
done

# Las libs van a /usr/local/lib/x86_64-linux-gnu: registrarla en el cargador.
if [ ! -f /etc/ld.so.conf.d/distrorl-nitrux.conf ]; then
    echo "/usr/local/lib/x86_64-linux-gnu" > /etc/ld.so.conf.d/distrorl-nitrux.conf
    log "ld.so.conf: anadido /usr/local/lib/x86_64-linux-gnu"
fi
ldconfig
log "ldconfig hecho"

# Enlaces canonicos para que sshd encuentre sus ayudantes (las rutas van
# compiladas: /usr/lib/openssh) y para que /usr/sbin/sshd exista.
ln -sfn /usr/local/lib/openssh /usr/lib/openssh
ln -sfn /usr/local/sbin/sshd /usr/sbin/sshd
ln -sfn /usr/local/bin/ssh-keygen /usr/bin/ssh-keygen
log "enlaces sshd creados"

# --- 4. Usuario de separacion de privilegios y claves de host ---
if ! getent group sshd >/dev/null 2>&1; then
    groupadd -r sshd
    log "grupo sshd creado"
fi
if ! id sshd >/dev/null 2>&1; then
    useradd -r -g sshd -d /run/sshd -s /usr/sbin/nologin sshd
    log "usuario sshd creado"
fi
mkdir -p /run/sshd /var/empty
chmod 755 /run/sshd
if [ ! -f /etc/ssh/ssh_host_ed25519_key ]; then
    /usr/local/bin/ssh-keygen -A
    log "claves de host generadas"
fi

# --- 5. sshd_config minimo (sin PAM: la autenticacion va contra /etc/shadow) ---
cat > /etc/ssh/sshd_config <<'EOF'
# sshd_config minimo para la VM de medicion DistroRL (Nitrux 7.0.0).
Port 22
HostKey /etc/ssh/ssh_host_rsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key
PidFile /run/sshd/sshd.pid
PermitRootLogin no
PasswordAuthentication yes
KbdInteractiveAuthentication no
UsePAM no
PrintMotd no
Subsystem sftp /usr/local/lib/openssh/sftp-server
EOF
log "sshd_config escrito"

# --- 6. Servicio OpenRC para sshd ---
cat > /etc/init.d/sshd <<'EOF'
#!/sbin/openrc-run
# Servicio OpenRC para sshd en Nitrux (OpenSSH 10.6 de Debian sid,
# extraido a /usr/local; ver prep-nitrux.sh).
command="/usr/local/sbin/sshd"
pidfile="/run/sshd/sshd.pid"
command_args="-E /var/log/sshd.log"

depend() {
    # «use net» (no «need»): sshd escucha en 0.0.0.0 y arranca aunque la
    # red aun no este levantada; con «need net» OpenRC no lo arrancaba si
    # ningun servicio proveia «net» en este runlevel.
    use net
    after firewall
}

start_pre() {
    checkpath -d -m 0755 -o root:root /run/sshd
    if [ ! -f /etc/ssh/ssh_host_ed25519_key ]; then
        /usr/local/bin/ssh-keygen -A
    fi
}
EOF
chmod 755 /etc/init.d/sshd
rc-update add sshd default
log "servicio OpenRC sshd creado y activado"

# --- 7. Pruebas de humo: sshd, sysbench (rutas absolutas: el PATH del
# sudo no siempre trae /usr/local/bin en esta sesion) ---
/usr/local/sbin/sshd -t && log "sshd -t: configuracion OK"
/usr/local/bin/sysbench --version && log "sysbench OK"
if ldd /usr/local/bin/sysbench 2>&1 | grep -qi "not found"; then
    log "AVISO: sysbench con libs ausentes"
else
    log "sysbench: libs completas"
fi

# --- 8. fio 3.43 desde fuentes (precedente artix) ---
if command -v fio >/dev/null 2>&1; then
    log "fio ya instalado: $(fio --version)"
else
    cd /tmp
    if [ ! -s fio-3.43.tar.gz ]; then
        log "descargando fio-3.43 ..."
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
    fi
    rm -rf fio-3.43
    tar xzf fio-3.43.tar.gz
    cd fio-3.43
    # libaio.h y libaio.so vienen del .deb libaio-dev extraido a /usr/local.
    CFLAGS="-I/usr/local/include" LDFLAGS="-L/usr/local/lib/x86_64-linux-gnu" \
        ./configure --prefix=/usr/local --disable-native >>"$LOG" 2>&1
    make -j"$(nproc)" >>"$LOG" 2>&1
    make install >>"$LOG" 2>&1
    cd /
    log "fio compilado: $(/usr/local/bin/fio --version)"
    # Prueba real del motor libaio (fio no tiene opcion «--engines»):
    # una lectura libaio de 10M debe producir JSON valido.
    if /usr/local/bin/fio --name=t --rw=read --bs=4k --size=10M --direct=1 \
            --numjobs=1 --ioengine=libaio --iodepth=8 --filename=/tmp/fio-smoke \
            --output-format=json --output=/tmp/fio-smoke.json >/dev/null 2>&1 \
            && [ -s /tmp/fio-smoke.json ]; then
        log "fio: motor libaio disponible"
    else
        log "AVISO: fio sin motor libaio"
    fi
    rm -f /tmp/fio-smoke /tmp/fio-smoke.json
fi

log "=== prep-nitrux: fin ==="
echo "PREP-OK"
