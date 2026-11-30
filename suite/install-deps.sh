#!/usr/bin/env bash
# DistroRL install-deps.sh: instala las dependencias del bench VIA EL GESTOR
# del guest. Detecta el gestor por /etc/os-release. Ejecutar con sudo
# (el driver lo hace con la password del guest). Si un paquete no existe,
# el script NO falla: la prueba correspondiente queda "missing" en el JSON.
set -u
ID=$(grep ^ID= /etc/os-release | cut -d= -f2 | tr -d '"' | head -1)
ID_LIKE=$(grep ^ID_LIKE= /etc/os-release | cut -d= -f2 | tr -d '"' | head -1)
echo "distro: $ID (like: $ID_LIKE)"

install_apt() {
    sudo apt-get update -qq
    sudo apt-get install -y gcc make p7zip-full fio sysbench openssl git python3
}
install_dnf() {
    sudo dnf install -y gcc make p7zip fio sysbench openssl git python3
}
install_zypper() {
    sudo zypper --non-interactive install -y gcc make p7zip fio sysbench openssl git python3
}
install_pacman() {
    sudo pacman -Sy --noconfirm gcc make p7zip fio sysbench openssl git python
}

case "$ID" in
    debian|ubuntu) install_apt ;;
    fedora) install_dnf ;;
    opensuse*|sles) install_zypper ;;
    arch|manjaro) install_pacman ;;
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
