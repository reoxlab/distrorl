#!/usr/bin/env bash
# DistroRL install-deps.sh: instala las dependencias del bench VIA EL GESTOR
# del guest. Detecta el gestor por /etc/os-release. Ejecutar con sudo
# (el driver lo hace con la password del guest). Si un paquete no existe,
# el script NO falla: la prueba correspondiente queda "missing" en el JSON.
# libc6-dev va explicito: en Debian 12 (SpiralLinux, 2026-12-01) el
# metapaquete gcc NO instalo las cabeceras (stdio.h ausente) y las
# pruebas cpu-nbody, mem-latency y cpu-build quedaron missing/invalid.
set -u
ID=$(grep ^ID= /etc/os-release | cut -d= -f2 | tr -d '"' | head -1)
ID_LIKE=$(grep ^ID_LIKE= /etc/os-release | cut -d= -f2 | tr -d '"' | head -1)
echo "distro: $ID (like: $ID_LIKE)"
# El driver ejecuta este script con sudo -S, asi que aqui ya corremos como
# root; en PCLinuxOS root NO esta en sudoers y "sudo dnf install" falla con
# "root is not in the sudoers file" (1.a corrida 2026-12-03, fio y sysbench
# quedaron MISSING). Si ya somos root, sudo se redefine como no-op: el
# comando corre igual como root. Sin root, se usa el sudo real.
if [ "$(id -u)" -eq 0 ]; then
    sudo() { "$@"; }
fi

# Instala las dependencias en Debian/Ubuntu con apt.
# Sin parametros. Hace apt-get update y luego instala gcc, libc6-dev, make,
# p7zip-full, fio, sysbench, openssl, git y python3. Usa sudo; si un paquete
# no existe en esa version, apt falla y el script se detiene (set -u, sin
# set -e: el fallo se ve en la salida y la prueba queda "missing" al correr).
install_apt() {
    sudo apt-get update -qq
    sudo apt-get install -y gcc libc6-dev make p7zip-full fio sysbench openssl git python3
}
# Instala las dependencias en Fedora con dnf.
# Sin parametros. Paquetes: gcc, make, p7zip, fio, sysbench, openssl, git,
# python3. Usa sudo.
install_dnf() {
    # glibc-devel: en OpenMandriva 6.0 el paquete gcc NO trae las cabeceras
    # de la libc (stdio.h ausente) y fallan las compilaciones de la suite
    # (nbody, latmem, c-build); en Fedora/RHEL ya es dependencia de gcc,
    # asi que ahi es un no-op.
    sudo dnf install -y gcc glibc-devel make p7zip fio sysbench openssl git python3
    # 7zip: en Mageia 10 el paquete se llama 7zip (p7zip no existe en sus
    # repos); dnf5 instala el resto y deja 7z ausente. Si 7z sigue sin
    # estar, probar con el nombre 7zip. En Fedora/RHEL/OpenMandriva 7z ya
    # existe tras el intento con p7zip, asi que aqui es un no-op.
    command -v 7z >/dev/null 2>&1 || sudo dnf install -y 7zip
}
# Instala las dependencias en AlmaLinux 10 con dnf + EPEL.
# Sin parametros. AlmaLinux/RHEL 10 no trae p7zip ni sysbench en sus repos
# base: p7zip no existe en EL10 (el paquete se llama 7zip y vive en EPEL) y
# sysbench tambien es de EPEL. Sin EPEL, dnf aborta TODA la transaccion y
# gcc/make/fio/git quedan MISSING (1.a corrida 2026-12-02, abortada).
# EPEL solo anade configuracion de repos; las herramientas medidas son las
# mismas que en las demas distros. Usa sudo.
install_dnf_almalinux() {
    sudo dnf install -y epel-release
    sudo dnf install -y gcc make 7zip fio sysbench openssl git python3
}
# Instala las dependencias en openSUSE con zypper.
# Sin parametros. Paquetes: gcc, make, p7zip, fio, sysbench, openssl, git,
# python3. --non-interactive para no pedir confirmacion. Usa sudo.
install_zypper() {
    sudo zypper --non-interactive install -y gcc make p7zip fio sysbench openssl git python3
}
# Instala las dependencias en Arch/Manjaro con pacman.
# Sin parametros. Paquetes: gcc, make, p7zip, fio, sysbench, openssl, git,
# python (en Arch el paquete se llama "python", no "python3"). -Sy
# sincroniza la base de datos; --noconfirm evita preguntas. Usa sudo.
install_pacman() {
    sudo pacman -Sy --noconfirm gcc make p7zip fio sysbench openssl git python
}

# Instala las dependencias en Artix Linux: pacman + fio desde fuentes.
# Sin parametros. Artix (ID=artix, sin ID_LIKE) NO trae fio en ninguno
# de sus repos (system/world/galaxy/lib32; verificado 2026-12-03 con
# pacman -Ss fio, sin resultados) y un pacman -Sy conjunto aborta TODA
# la transaccion si un objetivo no existe (2.a corrida 2026-12-03:
# gcc/make/7z/sysbench quedaron MISSING por el fio ausente). Por eso
# aqui fio va aparte: se compila la 3.43 (misma version que trae Arch
# extra en las demas distros Arch de la campana) desde el tarball
# oficial de brick.kernel.dk, con --disable-native para no sesgar el
# harness con -march=native; libaio (en el sistema base) da el motor
# que usa la suite. Si fio ya esta instalado, no se recompila.
install_pacman_artix() {
    sudo pacman -Sy --noconfirm gcc make p7zip sysbench openssl git python
    if command -v fio >/dev/null 2>&1; then
        return 0
    fi
    cd /tmp
    curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
    tar xzf fio-3.43.tar.gz
    cd fio-3.43
    ./configure --prefix=/usr/local --disable-native >/dev/null
    make -j"$(nproc)" >/dev/null
    sudo make install >/dev/null
    cd /
}

case "$ID" in
    # PureOS 11 (Crimson): su os-release trae ID=pureos SIN ID_LIKE, asi que el fallback por ID_LIKE no la detecta; va directa a apt (es Debian 12).
    debian|ubuntu|pureos|peppermint|linuxmint|zorin|elementary|neon) install_apt ;;
    # Nobara 44: ID=nobara, ID_LIKE trae rhel/centos/fedora (el fallback ya
    # la cubriria); explicita por seguridad, como se hizo en el lote 3 con
    # peppermint, linuxmint, zorin, elementary y neon.
    # Ultramarine 44: ID=ultramarine, ID_LIKE=rhel fedora (mismo caso).
    # AlmaLinux 10.3: ID=almalinux, ID_LIKE=rhel centos fedora; NO cae a
    # install_dnf: necesita EPEL (7zip/sysbench) — ver install_dnf_almalinux.
    # Rocky Linux 10.3: ID=rocky, ID_LIKE=rhel centos fedora (mismo caso:
    # RHEL 10 base sin p7zip ni sysbench; EPEL para 7zip/sysbench).
    # CentOS Stream 10: ID=centos, ID_LIKE=rhel fedora (mismo caso RHEL 10;
    # sin el caso explicito caeria al fallback ID_LIKE -> install_dnf y
    # dnf abortaria toda la transaccion, como la 1.a corrida de almalinux).
    # OpenMandriva 6.0 y Mageia 10: ID=openmandriva|mageia,
    # ID_LIKE=mandriva (no cae al fallback *rhel*/*fedora*; sin caso
    # explicito saldria «gestor desconocido»). Gestor dnf (RPM), mismos
    # paquetes que Fedora.
    # PCLinuxOS 2026: ID=pclinuxos, ID_LIKE=mandriva (no cae al fallback
    # *rhel*/*fedora*). Gestor DNF5 (dnf/dnf5; apt NO existe en el sistema
    # instalado, ni synaptic ni urpmi). Mismos paquetes RPM que Fedora
    # (gcc, glibc-devel, make, p7zip, fio, sysbench, openssl, git,
    # python3); p7zip existe (17.06) y provee 7z. Sin systemd (SysV init);
    # openssh-server NO viene instalado: se instala con dnf y se arranca
    # con service sshd start (chkconfig sshd on).
    fedora|nobara|ultramarine|openmandriva|mageia|pclinuxos) install_dnf ;;
    almalinux|rocky|centos) install_dnf_almalinux ;;
    opensuse*|sles) install_zypper ;;
    # Artix Linux: ID=artix SIN ID_LIKE (1.a corrida 2026-12-03:
    # sin caso explicito salia "gestor desconocido" y las
    # dependencias quedaban sin instalar). Gestor pacman, pero con
    # fio desde fuentes (no existe en sus repos; ver
    # install_pacman_artix).
    arch|manjaro) install_pacman ;;
    artix) install_pacman_artix ;;
    *)
        case "$ID_LIKE" in
            *debian*) install_apt ;;
            *rhel*|*fedora*) install_dnf ;;
            *suse*) install_zypper ;;
            *arch*) install_pacman ;;
            *) echo "gestor desconocido para ID=$ID ID_LIKE=$ID_LIKE" >&2; exit 1 ;;
        esac
        ;;
esac
echo "--- herramientas tras instalar ---"
for t in gcc make 7z fio sysbench openssl python3 git; do
    printf "%s: " "$t"; command -v "$t" || echo MISSING
done
