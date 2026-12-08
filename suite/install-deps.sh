#!/usr/bin/env bash
# DistroRL install-deps.sh: instala las dependencias del bench VIA EL GESTOR
# del guest. Detecta el gestor por /etc/os-release. Ejecutar con sudo
# (el driver lo hace con la password del guest). Si un paquete no existe,
# el script NO falla: la prueba correspondiente queda "missing" en el JSON.
# libc6-dev va explicito: en Debian 12 (SpiralLinux, 2026-12-01) el
# metapaquete gcc NO instalo las cabeceras (stdio.h ausente) y las
# pruebas cpu-nbody, mem-latency y cpu-build quedaron missing/invalid.
set -u
ID=$(grep ^ID= /etc/os-release | cut -d= -f2 | tr -d "\"'" | head -1)
ID_LIKE=$(grep ^ID_LIKE= /etc/os-release | cut -d= -f2 | tr -d "\"'" | head -1)
# SliTaz NO trae /etc/os-release de fabrica (usa /etc/slitaz-release):
# sin este respaldo ID quedaria vacio y el caso slitaz no casaria
# (1.a corrida 2026-12-07: «gestor desconocido»). El sistema instalado
# lleva ya un /etc/os-release creado a mano, pero el respaldo cubre un
# live o una reinstalacion sin el.
if [ -z "$ID" ] && [ -f /etc/slitaz-release ]; then
    ID="slitaz"
fi
# Gentoo usa comillas SIMPLES en os-release (ID='gentoo'); por eso
# arriba se quitan comillas simples y dobles (antes solo dobles y el
# caso gentoo no casaba: 1.a corrida 2026-12-07, 7 pruebas missing).
echo "distro: $ID (like: $ID_LIKE)"
# El driver ejecuta este script con sudo -S, asi que aqui ya corremos como
# root; en PCLinuxOS root NO esta en sudoers y "sudo dnf install" falla con
# "root is not in the sudoers file" (1.a corrida 2026-12-03, fio y sysbench
# quedaron MISSING). Si ya somos root, sudo se redefine como no-op: el
# comando corre igual como root. Sin root, se usa el sudo real.
if [ "$(id -u)" -eq 0 ]; then
    sudo() { "$@"; }
fi
# El PATH de root por sudo -S en sesion no interactiva es minimo
# (/usr/sbin:/usr/bin:/sbin:/bin) y NO trae /usr/local/bin: en Nitrux
# (2026-12-06) eso hacia que «command -v fio/sysbench» dijera MISSING
# aunque los binarios estaban en /usr/local/bin y funcionaban como
# reox. Se anade /usr/local al PATH para que las comprobaciones y la
# idempotencia de las funciones vean lo instalado ahi.
export PATH="/usr/local/sbin:/usr/local/bin:$PATH"

# Instala las dependencias en Debian/Ubuntu con apt.
# Sin parametros. Hace apt-get update y luego instala gcc, libc6-dev, make,
# p7zip-full, fio, sysbench, openssl, git y python3. Usa sudo; si un paquete
# no existe en esa version, apt falla y el script se detiene (set -u, sin
# set -e: el fallo se ve en la salida y la prueba queda "missing" al correr).
install_apt() {
    sudo apt-get update -qq
    sudo apt-get install -y gcc libc6-dev make p7zip-full fio sysbench openssl git python3
}

# Instala las dependencias en Puppy Linux (BookwormPup64 10.0.12, base
# Debian 12, ID=debian, NAME=Puppy).
# Sin parametros. Puppy retiene casi todo el sistema base (apt-mark
# showhold lista cientos de paquetes, entre ellos libc6 y libc6-dev);
# install_apt aborta con «held broken packages» al pedir libc6-dev
# (1.a corrida 2026-12-07: fio, sysbench y git quedaron MISSING).
# El flag solo NO basta (verificado 2026-12-07: la transaccion seguia
# abortando con «held broken packages»): hay que des-retener antes los
# tres paquetes de la familia libc6 (libc6, libc-dev-bin y libc6-dev,
# retenidos en 2.36-9+deb12u13 mientras el repo trae u14). El resto del
# sistema sigue retenido; apt solo actualiza lo necesario para la
# transaccion (libc6 2.36-9+deb12u13 -> u14). Los paquetes son los
# mismos de install_apt.
install_apt_puppy() {
    sudo apt-mark unhold libc6 libc-dev-bin libc6-dev
    sudo apt-get update -qq
    sudo apt-get install -y --allow-change-held-packages gcc libc6-dev make p7zip-full fio sysbench openssl git python3
}

# Instala las dependencias en deepin 25 (Crimson, Debian 12).
# Sin parametros. deepin trae ID=deepin SIN ID_LIKE, asi que sin caso
# explicito el fallback saldria con «gestor desconocido» (mismo caso que
# PureOS). Ademas sus repos NO traen sysbench (sin candidato) y una sola
# transaccion apt con sysbench aborta TODA la instalacion (1.a corrida
# 2026-12-06: fio y git quedaron MISSING y 5 pruebas missing). Por eso
# van en dos pasos: apt sin sysbench, y sysbench 1.0.20 compilado desde
# el tarball oficial de GitHub (misma version que trae Debian 12
# bookworm y Arch extra en las demas distros de la campana), con
# --without-mysql/--without-pgsql (la suite solo usa «sysbench memory»,
# no necesita drivers de bases de datos) y libaio-dev para el soporte
# fileio completo. Si sysbench ya esta instalado, no se recompila.
install_apt_deepin() {
    sudo apt-get update -qq
    sudo apt-get install -y gcc libc6-dev make p7zip-full fio openssl git python3 automake libtool pkg-config libaio-dev
    if command -v sysbench >/dev/null 2>&1; then
        return 0
    fi
    cd /tmp
    curl -fsSL -o sysbench-1.0.20.tar.gz https://github.com/akopytov/sysbench/archive/refs/tags/1.0.20.tar.gz
    tar xzf sysbench-1.0.20.tar.gz
    cd sysbench-1.0.20
    ./autogen.sh >/dev/null
    ./configure --without-mysql --without-pgsql >/dev/null
    make -j"$(nproc)" >/dev/null
    sudo make install >/dev/null
    cd /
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

# Instala las dependencias en RebornOS 2026.01.22: pacman (solo uasm) +
# fio y 7zip desde fuentes.
# Sin parametros. La ISO es de enero de 2026 (gcc 15.2.1, openssl 3.6.0)
# y los repos ya van por gcc 16 (libs partidas: libgcc, libstdc++...).
# El gcc-libs 16 nuevo es un metapaquete SIN Conflicts/Replaces contra el
# gcc-libs 15 instalado, asi que CUALQUIER instalacion que tire de las
# libs nuevas (p. ej. `pacman -Sy 7zip fio`, porque 7zip depende de
# libgcc/libstdc++) aborta con "conflicting files ... owned by gcc-libs"
# (1.a corrida 2026-12-03: 7z y fio quedaron MISSING, 6 pruebas missing).
# Un `pacman -Syu` completo lo resolveria, pero actualizaria todo el
# sistema (kernel, gcc, openssl) y ya no se mediria la distro tal como
# se instala. Por eso, como en Artix, se compila desde fuentes solo lo
# que falta: fio 3.43 (misma version que trae Arch extra) y 7zip 26.06
# (misma version que el paquete 7zip de Arch, compilado con los mismos
# componentes y flags del PKGBUILD: PLATFORM=x64 IS_X64=1 MY_ASM=uasm
# USE_ASM=1; uasm SI instala limpio del repo porque solo depende de
# glibc/sh/sed). El fio del repo NO sirve: enlaza libcrypto.so.4
# (OpenSSL 4) y el sistema trae OpenSSL 3.6.0 (verificado 2026-12-03).
# El resto de dependencias (gcc, make, sysbench, openssl, git, python)
# ya viene en la instalacion base y NO se toca: actualizarlas cambiaria
# la toolchain medida. Si 7z/fio ya estan instalados, no se recompilan.
install_pacman_rebornos() {
    sudo pacman -Sy --noconfirm uasm
    if ! command -v fio >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    if ! command -v 7z >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o 7z2606-src.tar.xz https://github.com/ip7z/7zip/releases/download/26.06/7z2606-src.tar.xz
        tar xf 7z2606-src.tar.xz
        for c in Bundles/Alone Bundles/Alone7z Bundles/Format7zF Bundles/SFXCon UI/Console; do
            make -C "CPP/7zip/$c" -f ../../cmpl_gcc.mak PLATFORM=x64 IS_X64=1 MY_ASM=uasm USE_ASM=1 LFLAGS_STRIP= CC=cc CXX=g++ -j"$(nproc)" >/dev/null
        done
        sudo mkdir -p /usr/local/lib/7zip
        sudo install -m755 CPP/7zip/Bundles/Alone/b/g/7za CPP/7zip/Bundles/Alone7z/b/g/7zr CPP/7zip/Bundles/Format7zF/b/g/7z.so CPP/7zip/UI/Console/b/g/7z /usr/local/lib/7zip/
        sudo install -m755 CPP/7zip/Bundles/SFXCon/b/g/7zCon /usr/local/lib/7zip/7zCon.sfx
        for p in 7za 7zr 7z; do
            printf '#!/bin/sh\nexec /usr/local/lib/7zip/%s "$@"\n' "$p" | sudo tee "/usr/local/bin/$p" >/dev/null
            sudo chmod 755 "/usr/local/bin/$p"
        done
        cd /
    fi
    command -v fio >/dev/null 2>&1 || echo "AVISO: fio no se pudo instalar" >&2
    command -v 7z >/dev/null 2>&1 || echo "AVISO: 7z no se pudo instalar" >&2
}

# Instala las dependencias en blendOS 2026.10.01: pacman --root + copia a
# /usr/local.
# Sin parametros. blendOS es inmutable: /usr y /var/lib/pacman son overlays
# de solo lectura (el remontaje rw lo rechaza el kernel: "No changes allowed
# in reconfigure") y pacman -Sy/-S no puede ni sincronizar la base de datos
# ni bloquearla; ademas p7zip no existe en los repos de Arch (el paquete es
# 7zip 26.06). Por eso no se instala en el sistema: se instala 7zip, fio y
# sysbench con pacman --root en /tmp/pacroot (base de datos y cache en /tmp,
# escribible) y se copian los binarios a /usr/local (overlay de escritura):
# 7z/7za/7zr + 7z.so a /usr/local/lib/7zip con envoltorios en /usr/local/bin
# (como en RebornOS), fio y sysbench a /usr/local/bin, y las bibliotecas que
# el sistema base no trae (libaio, libgfapi y sus transitivas, libmariadb,
# libpq, libluajit) a /usr/local/lib con su entrada en /etc/ld.so.conf.d
# (en Arch /usr/local/lib no entra en la ruta del cargador por defecto).
# Las versiones son las mismas que trae Arch extra (fio 3.43, 7zip 26.06,
# sysbench 1.0.20), asi que la medicion es comparable con el resto del lote.
# Si las 3 herramientas ya funcionan, no se hace nada.
install_pacman_blendos() {
    if 7z i >/dev/null 2>&1 && fio --version >/dev/null 2>&1 && sysbench --version >/dev/null 2>&1; then
        echo "blendOS: 7z/fio/sysbench ya funcionan en /usr/local; sin instalar"
        return 0
    fi
    rm -rf /tmp/pacroot
    mkdir -p /tmp/pacroot/var/lib/pacman /tmp/pacroot/var/cache/pacman/pkg
    pacman --root /tmp/pacroot --dbpath /tmp/pacroot/var/lib/pacman --cachedir /tmp/pacroot/var/cache/pacman/pkg -Sy --noconfirm
    pacman --root /tmp/pacroot --dbpath /tmp/pacroot/var/lib/pacman --cachedir /tmp/pacroot/var/cache/pacman/pkg -S --noconfirm 7zip fio sysbench
    mkdir -p /usr/local/lib/7zip
    # OJO: los de /usr/bin son envoltorios con la ruta /usr/lib/7zip cableada
    # (en blendOS /usr/lib/7zip no existe); los binarios reales estan en
    # /usr/lib/7zip del paquete, y son los que se copian.
    cp /tmp/pacroot/usr/lib/7zip/7z /tmp/pacroot/usr/lib/7zip/7za /tmp/pacroot/usr/lib/7zip/7zr /tmp/pacroot/usr/lib/7zip/7z.so /tmp/pacroot/usr/lib/7zip/7zCon.sfx /usr/local/lib/7zip/
    for p in 7za 7zr 7z; do
        printf '#!/bin/sh\nexec /usr/local/lib/7zip/%s "$@"\n' "$p" > "/usr/local/bin/$p"
        chmod 755 "/usr/local/bin/$p"
    done
    cp /tmp/pacroot/usr/bin/fio /tmp/pacroot/usr/bin/sysbench /usr/local/bin/
    echo /usr/local/lib > /etc/ld.so.conf.d/usrlocal.conf
    ldconfig
    copiar_libs_faltantes_blendos
    ldconfig
}

# Copia a /usr/local/lib las bibliotecas que los binarios de /usr/local
# necesitan y que no estan en el sistema base. Sin parametros. Hace hasta 5
# pasadas de ldd: cada pasada descubre las dependencias transitivas de la
# anterior (p. ej. libgfapi trae libglusterfs, libgfrpc y libgfxdr) y tras
# cada pasada corre ldconfig. Copia el archivo real y sus enlaces
# simbolicos. Si tras 5 pasadas sigue faltando algo, avisa por stderr.
copiar_libs_faltantes_blendos() {
    local i bin faltan lib f l
    for i in 1 2 3 4 5; do
        faltan=$(for bin in /usr/local/lib/7zip/7z /usr/local/bin/fio /usr/local/bin/sysbench; do ldd "$bin" 2>/dev/null; done | awk '/not found/ {print $1}' | sort -u)
        [ -z "$faltan" ] && return 0
        for lib in $faltan; do
            f=$(find /tmp/pacroot/usr/lib -name "${lib}*" -type f | head -1)
            [ -n "$f" ] && cp -a "$f" /usr/local/lib/
            find /tmp/pacroot/usr/lib -maxdepth 1 -name "${lib}*" -type l | while read -r l; do cp -a "$l" /usr/local/lib/; done
        done
        ldconfig
    done
    echo "AVISO: tras 5 pasadas siguen faltando bibliotecas en /usr/local/lib" >&2
    return 0
}

# Instala las dependencias en SDesk 2025.10.17 quartz: pacman --root + copia a
# /usr/local.
# Sin parametros. SDesk es Arch con la ISO de octubre de 2025 (gcc-libs
# 15.2.1 monolitico) y los repos ya van por gcc 16 con las bibliotecas
# partidas (libgcc, libstdc++, libasan, liblsan, libtsan, libubsan): un
# `pacman -Sy p7zip fio sysbench` aborta con «conflicting files» porque
# los paquetes nuevos quieren archivos que posee gcc-libs 15 (mismo
# patron que RebornOS 2026.01.22, ver install_pacman_rebornos) y un
# `pacman -Syu` completo actualizaria kernel, glibc y openssl, con lo
# que ya no se mediria la distro tal como se instala. Por eso, como en
# blendOS, se instalan 7zip, fio y sysbench con pacman --root en
# /tmp/pacroot (base de datos y cache en /tmp) y se copian los binarios a
# /usr/local: 7z/7za/7zr + 7z.so a /usr/local/lib/7zip con envoltorios en
# /usr/local/bin, fio y sysbench a /usr/local/bin, y las bibliotecas que
# el sistema base no trae (libaio, libmariadb, libpq, libluajit) a
# /usr/local/lib con su entrada en /etc/ld.so.conf.d (en Arch
# /usr/local/lib no entra en la ruta del cargador por defecto), con el
# ayudante copiar_libs_faltantes_blendos. Las versiones son las mismas
# que trae Arch extra (fio 3.43, 7zip 26.06, sysbench 1.0.20), asi que la
# medicion es comparable con el resto del lote. gcc, make, openssl, git y
# python ya vienen en la instalacion base de SDesk y no se tocan. Si las
# 3 herramientas ya funcionan, no se hace nada. La raiz nueva trae el
# llavero vacio: se copia el llavero inicializado del sistema antes de
# instalar (sin el, pacman rechaza las firmas con «unknown trust»;
# pacman-key no tiene --root, por eso no vale --populate).
install_pacman_sdesk() {
    if 7z i >/dev/null 2>&1 && fio --version >/dev/null 2>&1 && sysbench --version >/dev/null 2>&1; then
        echo "sdesk: 7z/fio/sysbench ya funcionan; sin instalar"
        return 0
    fi
    # El llavero de la ISO (20251012) no confia en las firmas actuales
    # de los paquetes (2.o intento: fuse3/libunwind/pcre2 «unknown
    # trust» aun con el llavero copiado); se actualiza solo el llavero
    # en el sistema vivo antes de copiarlo (no es un componente medido
    # y su instalacion no toca gcc-libs).
    pacman -Sy --noconfirm archlinux-keyring >/dev/null 2>&1
    rm -rf /tmp/pacroot
    mkdir -p /tmp/pacroot/var/lib/pacman /tmp/pacroot/var/cache/pacman/pkg
    # La raiz nueva trae el llavero vacio: sin el, pacman rechaza los
    # paquetes con «signature ... is unknown trust» y la transaccion
    # aborta (1.a y 2.o intento 2026-12-07). pacman-key NO tiene --root,
    # asi que se copia el llavero ya inicializado del sistema a la raiz
    # nueva (el archlinux-keyring del sistema se actualizo a 20261204-1
    # antes, solo el llavero, sin tocar lo medido).
    mkdir -p /tmp/pacroot/etc/pacman.d
    cp -a /etc/pacman.d/gnupg /tmp/pacroot/etc/pacman.d/gnupg
    pacman --root /tmp/pacroot --dbpath /tmp/pacroot/var/lib/pacman --cachedir /tmp/pacroot/var/cache/pacman/pkg -Sy --noconfirm
    pacman --root /tmp/pacroot --dbpath /tmp/pacroot/var/lib/pacman --cachedir /tmp/pacroot/var/cache/pacman/pkg -S --noconfirm 7zip fio sysbench
    # Si la transaccion fallo no se dejan envoltorios colgando (1.a
    # intento: /usr/local/bin/7z existia sin binario detras y el chequeo
    # final lo daba por bueno).
    if [ ! -x /tmp/pacroot/usr/bin/fio ] || [ ! -x /tmp/pacroot/usr/bin/sysbench ] || [ ! -x /tmp/pacroot/usr/lib/7zip/7z ]; then
        echo "AVISO: la instalacion en /tmp/pacroot fallo; 7z/fio/sysbench quedan MISSING" >&2
        rm -f /usr/local/bin/7z /usr/local/bin/7za /usr/local/bin/7zr
        return 1
    fi
    mkdir -p /usr/local/lib/7zip
    cp /tmp/pacroot/usr/lib/7zip/7z /tmp/pacroot/usr/lib/7zip/7za /tmp/pacroot/usr/lib/7zip/7zr /tmp/pacroot/usr/lib/7zip/7z.so /tmp/pacroot/usr/lib/7zip/7zCon.sfx /usr/local/lib/7zip/
    for p in 7za 7zr 7z; do
        printf '#!/bin/sh\nexec /usr/local/lib/7zip/%s "$@"\n' "$p" > "/usr/local/bin/$p"
        chmod 755 "/usr/local/bin/$p"
    done
    cp /tmp/pacroot/usr/bin/fio /tmp/pacroot/usr/bin/sysbench /usr/local/bin/
    echo /usr/local/lib > /etc/ld.so.conf.d/usrlocal.conf
    ldconfig
    copiar_libs_faltantes_blendos
    ldconfig
}

# Instala las dependencias en Endless OS 6.0.13: apt --download-only +
# extraccion a /usr/local.
# Sin parametros. Endless es inmutable (OSTree): /usr es de solo lectura y
# un apt-get install directo falla; pero /usr/local es un enlace a
# /var/local (escribible) y apt SI existe con los repos de Debian bookworm
# (el sistema trae las listas). Por eso se descargan los .deb con
# apt-get install --download-only (apt resuelve el arbol de dependencias:
# gcc, binutils, libc6-dev, linux-libc-dev, libmpfr, libmpc, libgmp,
# libisl, libzstd, libaio1...) y se extraen con dpkg-deb -x a un area
# temporal, copiando luego el arbol usr/ a /usr/local (bin a
# /usr/local/bin, bibliotecas a /usr/local/lib/x86_64-linux-gnu, cabeceras
# a /usr/local/include, libexec de gcc a /usr/local/libexec). gcc encuentra
# cc1/as/ld por su propia ruta (prefijo /usr/local derivado de argv[0]) y
# por PATH; las bibliotecas se registran con ldconfig tras anadir
# /usr/local/lib y /usr/local/lib/x86_64-linux-gnu a
# /etc/ld.so.conf.d/endless-local.conf (en Debian /usr/local/lib ya entra
# por libc.conf, pero el multiarch no). Las versiones son las de Debian 12
# bookworm (gcc 12.2.0, fio 3.33, sysbench 1.0.20), las mismas que en el
# resto del lote Debian, asi que la medicion es comparable. Si gcc/make/
# fio/sysbench ya funcionan, no se hace nada. p7zip-full, openssl, git y
# python3 ya vienen en la instalacion base de Endless y no se tocan.
install_apt_endless() {
    # Ni gcc --version ni -print-prog-name=cc1 bastan como prueba: el
    # primero funciona aunque falte cc1 y el segundo aunque el enlazador
    # no encuentre libc_nonshared.a; se comprueba compilando y enlazando
    # un programa trivial de verdad.
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null && make --version >/dev/null 2>&1 && fio --version >/dev/null 2>&1 && sysbench --version >/dev/null 2>&1; then
        echo "endless: gcc/make/fio/sysbench ya funcionan en /usr/local; sin instalar"
        return 0
    fi
    sudo apt-get update -qq
    sudo apt-get install --download-only -y gcc libc6-dev make fio sysbench
    # cpp-12 ya viene instalado en la imagen base (aporta cc1) y por eso
    # apt no lo descarga con --download-only; se baja aparte con
    # apt-get download para extraerlo tambien a /usr/local (sin el, gcc
    # no encuentra cc1 y toda compilacion falla).
    (cd /var/cache/apt/archives && sudo apt-get download cpp-12)
    sudo rm -rf /tmp/deb-stage
    sudo mkdir -p /tmp/deb-stage
    for d in /var/cache/apt/archives/*.deb; do
        sudo dpkg-deb -x "$d" /tmp/deb-stage
    done
    sudo cp -a /tmp/deb-stage/usr/. /usr/local/
    sudo rm -rf /tmp/deb-stage
    # libceph-common.so.2 vive en el subdirectorio ceph/ de librados2 (es
    # una ruta absoluta de compilacion que no existe en /usr/local); se
    # anade el subdirectorio al cargador para que fio arranque.
    printf '/usr/local/lib\n/usr/local/lib/x86_64-linux-gnu\n/usr/local/lib/x86_64-linux-gnu/ceph\n' | sudo tee /etc/ld.so.conf.d/endless-local.conf >/dev/null
    sudo ldconfig
    # Los .so de libc6-dev son scripts del enlazador con rutas absolutas a
    # /usr/lib/x86_64-linux-gnu/...; los archivos que solo existen en
    # /usr/local (p. ej. libc_nonshared.a) se reescriben a su ruta en
    # /usr/local, o el enlazador no los encuentra y toda compilacion
    # falla (verificado: ld no encontraba libc_nonshared.a).
    for s in /usr/local/lib/x86_64-linux-gnu/*.so; do
        grep -Iq 'GROUP' "$s" 2>/dev/null || continue
        for ref in $(grep -o '/usr/lib/x86_64-linux-gnu/[A-Za-z0-9._-]*' "$s" | sort -u); do
            base=${ref#/usr/lib/x86_64-linux-gnu/}
            if [ ! -e "$ref" ] && [ -e "/usr/local/lib/x86_64-linux-gnu/$base" ]; then
                sudo sed -i "s|$ref|/usr/local/lib/x86_64-linux-gnu/$base|g" "$s"
            fi
        done
    done
}

# Instala las dependencias en Nitrux 7.0.0 (contemporary, Cachy Mesa).
# Sin parametros. Nitrux trae ID=nitrux con ID_LIKE=linux, asi que sin
# caso explicito saldria «gestor desconocido». Es inmutable con overlay
# efimero: / es un overlay con el upperdir en tmpfs, asi que todo lo
# escrito en / (incluidos /etc, /usr/local y la contrasena) se pierde al
# reiniciar; el lowerdir (/media/root-ro, XFS) es lo unico persistente
# junto a /home. apt/dpkg/dpkg-deb son enlaces a nx-pkgmgr-policy y se
# niegan («Usage of apt-get is not supported on the host system»): las
# dependencias se bajan como .deb de Debian sid con curl y se extraen con
# ar+tar a /usr/local (mismo patron que install_apt_endless). gcc, make,
# 7z, openssl, git, python3 y las cabeceras ya vienen en la base, asi que
# solo hacen falta fio y sysbench. fio no se puede extraer del .deb: su
# cadena de dependencias (Ceph: libnfs, libgfapi, libnbd, librados,
# librbd) es enorme; se compila fio 3.43 desde fuentes (misma version que
# en las distros Arch de la campana) con las cabeceras de libaio-dev.
# sysbench 1.0.20+ds-9 solo echa en falta libluajit-5.1.so.2, que se
# extrae del .deb de libluajit-5.1-2. sshd NO se instala aqui: el driver
# necesita SSH antes de poder copiar la suite, asi que sshd, la
# contrasena demo reoxlab y la MAC fija van en la preparacion de una sola
# vez (driver/install/nitrux-prep.sh), copiada al lowerdir para que
# sobreviva a los reinicios. Si gcc/make/fio/sysbench ya funcionan (con
# motor libaio en fio), no se hace nada.
install_apt_nitrux() {
    # Prueba real: compilar+enlazar un programa trivial, fio con motor
    # libaio (una lectura de 10M) y sysbench --version. Ni «fio --version»
    # ni «command -v» bastan: fio compila sin libaio si faltan las
    # cabeceras y sysbench arranca aunque le falte libluajit.
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=t --rw=read --bs=4k --size=10M --direct=1 --numjobs=1 \
            --ioengine=libaio --iodepth=8 --filename=/tmp/distrorl-fio-check \
            --output-format=json --output=/tmp/distrorl-fio-check.json >/dev/null 2>&1 \
        && [ -s /tmp/distrorl-fio-check.json ]; then
        echo "nitrux: gcc/make/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/distrorl-fio-check /tmp/distrorl-fio-check.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/distrorl-fio-check /tmp/distrorl-fio-check.json /tmp/distrorl-gcc-check
    local base="https://deb.debian.org/debian"
    local debs="/tmp/distrorl-nitrux-debs"
    local stage
    mkdir -p "$debs"
    # Descarga los .deb de sid (sysbench + su unica lib ausente, y las
    # cabeceras de libaio para compilar fio). Sin apt: curl directo.
    curl -fsSL -o "$debs/sysbench_1.0.20+ds-9_amd64.deb" "$base/pool/main/s/sysbench/sysbench_1.0.20+ds-9_amd64.deb"
    curl -fsSL -o "$debs/libluajit-5.1-2_2.1.0+openresty20251030-1+b2_amd64.deb" "$base/pool/main/l/luajit/libluajit-5.1-2_2.1.0+openresty20251030-1+b2_amd64.deb"
    curl -fsSL -o "$debs/libaio-dev_0.3.113-10_amd64.deb" "$base/pool/main/liba/libaio/libaio-dev_0.3.113-10_amd64.deb"
    # Extrae cada .deb a /usr/local con ar+tar (dpkg-deb esta bloqueado
    # por nx-pkgmgr-policy, igual que apt).
    for d in "$debs"/*.deb; do
        stage="$(mktemp -d)"
        (cd "$stage" && ar x "$d" && tar -xf data.tar.*)
        [ -d "$stage/usr" ] && cp -a "$stage/usr/." /usr/local/
        rm -rf "$stage"
    done
    # Registra /usr/local/lib/x86_64-linux-gnu en el cargador (ahi caen
    # libluajit y libaio) y actualiza la cache.
    if [ ! -f /etc/ld.so.conf.d/distrorl-nitrux.conf ]; then
        echo "/usr/local/lib/x86_64-linux-gnu" > /etc/ld.so.conf.d/distrorl-nitrux.conf
    fi
    ldconfig
    # Compila fio 3.43 desde fuentes con soporte libaio (el .deb de sid
    # exige la cadena Ceph completa, que no esta en la base).
    cd /tmp
    curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
    tar xzf fio-3.43.tar.gz
    cd fio-3.43
    ./configure --prefix=/usr/local --disable-native >/dev/null
    make -j"$(nproc)" >/dev/null
    make install >/dev/null
    cd /
}

# Instala las dependencias en Vanilla OS 3.0 (Reunion).
# Sin parametros. Vanilla OS es inmutable (ABRoot): / es btrfs de solo
# lectura, /usr/local es un enlace a /var/usrlocal (de root) y el sistema
# NO trae sudo, ni apt, ni dpkg («sudo: command not found», verificado
# 2026-12-06 en HAL; abroot exige root y la cuenta root no tiene
# contrasena conocida). Por eso no se instala nada en el sistema: se
# descargan los .deb de Debian Sid con suite/vanillaos-fetch-deps.py
# (resuelve el cierre de dependencias desde Packages.gz y los extrae con
# ar+tar a $HOME/distrorl/deps, con el nivel usr/ quitado para que el
# prefijo sea valido para gcc) y se compila fio 3.43 desde fuentes (como
# en nitrux: el .deb de Sid exige la cadena Ceph completa). sysbench
# 1.0.20+ds viene del .deb de Sid (misma version que Debian 12 y Arch).
# Las bibliotecas van por LD_LIBRARY_PATH (no hay ldconfig sin root) y
# el entorno queda en $HOME/distrorl/deps-env.sh, que suite/run.sh carga
# si existe. Todo vive en /home (enlace a /var/home, persistente entre
# reinicios). Si gcc/make/7z/fio/sysbench ya funcionan, no se hace nada.
install_apt_vanillaos() {
    local prefix="$HOME/distrorl/deps"
    local envfile="$HOME/distrorl/deps-env.sh"
    local suite_dir
    suite_dir="$(cd "$(dirname "$0")" && pwd)"
    # Prueba real (como en endless/nitrux): compilar+enlazar un programa
    # trivial, fio con motor libaio (una lectura de 10M) y
    # sysbench --version. Ni «fio --version» ni «command -v» bastan: fio
    # compila sin libaio si faltan las cabeceras y sysbench arranca
    # aunque le falte libluajit.
    if [ -f "$envfile" ]; then
        # shellcheck disable=SC1090
        . "$envfile"
    fi
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=t --rw=read --bs=4k --size=10M --direct=1 --numjobs=1 \
            --ioengine=libaio --iodepth=8 --filename=/tmp/distrorl-fio-check \
            --output-format=json --output=/tmp/distrorl-fio-check.json >/dev/null 2>&1 \
        && [ -s /tmp/distrorl-fio-check.json ]; then
        echo "vanillaos: gcc/make/7z/fio/sysbench ya funcionan en $prefix; sin instalar"
        rm -f /tmp/distrorl-fio-check /tmp/distrorl-fio-check.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/distrorl-fio-check /tmp/distrorl-fio-check.json /tmp/distrorl-gcc-check
    # 1) .deb de Sid (gcc, libc6-dev, make, p7zip-full, sysbench y el
    # cierre de dependencias) extraidos al prefijo de usuario.
    python3 "$suite_dir/vanillaos-fetch-debs.py" --prefijo "$prefix"
    # shellcheck disable=SC1090
    . "$envfile"
    # 2) fio 3.43 desde fuentes (misma version que en las distros Arch de
    # la campana). Solo se necesita el motor libaio que usa la suite;
    # las cabeceras de libaio vienen del .deb libaio-dev extraido arriba
    # (CFLAGS/LDFLAGS apuntan al prefijo).
    if ! command -v fio >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        CFLAGS="-I$prefix/include" LDFLAGS="-L$prefix/lib/x86_64-linux-gnu -L$prefix/lib" \
            ./configure --prefix="$prefix" --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        make install >/dev/null
        cd /
    fi
    # 3) sysbench ya viene del .deb de Sid (1.0.20+ds); si faltara, avisar.
    command -v sysbench >/dev/null 2>&1 || echo "AVISO: sysbench no se pudo instalar" >&2
    command -v fio >/dev/null 2>&1 || echo "AVISO: fio no se pudo instalar" >&2
}

# Instala las dependencias en Gentoo con emerge (portage) + fio desde fuentes.
# Sin parametros. Gentoo (ID=gentoo, sin ID_LIKE): el make.conf del
# sistema instalado ya trae FEATURES="getbinpkg" y
# EMERGE_DEFAULT_OPTS="--getbinpkg", asi que emerge tira de los
# binarios del binhost oficial cuando existen y solo compila lo que
# no tiene binpkg. gcc y make vienen en el stage3 desktop; se piden
# explicitos por si acaso. dev-libs/openssl aporta el CLI openssl;
# app-arch/7zip aporta 7z (p7zip ya no existe en Gentoo: el paquete
# se renombro a 7zip; 2.a corrida 2026-12-07: el emerge conjunto
# aborto por app-arch/p7zip y 7 pruebas quedaron missing).
# fio NO existe en Gentoo (verificado 2026-12-07: emerge -s fio solo
# trae afio): se compila la 3.43 desde el tarball oficial, mismo
# patron que install_pacman_artix, con libaio del repo (binario) para
# el motor que usa la suite. dev-lang/python es el paquete python3
# make vive en dev-build/make, no en sys-devel/make (el arbol lo movio
# de categoria; 3.a corrida 2026-12-07: el emerge aborto por
# sys-devel/make y 7z/sysbench quedaron MISSING). Usa sudo (no-op como
# root: el driver corre el script
# con sudo -S).
install_portage() {
    sudo emerge --sync --quiet || true
    sudo emerge sys-devel/gcc dev-build/make app-arch/7zip app-benchmarks/sysbench dev-libs/openssl dev-vcs/git dev-lang/python dev-libs/libaio
    # fio ya instalado pero SIN motor libaio no sirve: la suite usa
    # --ioengine=libaio y el test queda invalid (4.a corrida 2026-12-07:
    # el fio se compilo en la 3.a corrida, cuando el emerge habia
    # abortado y libaio aun no estaba instalado, y el return de abajo
    # lo dio por bueno). Se prueba el motor con un trabajo minimo
    # (1 MiB); si falla, se recompila con libaio ya presente.
    if command -v fio >/dev/null 2>&1; then
        if fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1; then
            rm -f /tmp/fio-probe
            return 0
        fi
        rm -f /tmp/fio-probe /tmp/fio-probe.json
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

# Instala las dependencias en NixOS con configuration.nix + nixos-rebuild.
# Sin parametros. NixOS (ID=nixos, sin ID_LIKE): no hay apt/dnf/pacman ni
# instalacion imperativa al sistema; los paquetes se declaran en un modulo
# aparte (/etc/nixos/distrorl-bench.nix) que anade environment.systemPackages
# y se activan con nixos-rebuild switch, que los deja en
# /run/current-system/sw/bin para todos los usuarios. Paquetes: gcc (con
# las cabeceras de glibc), gnumake (make), p7zip (7z), fio, sysbench,
# openssl, git y python3. Si las herramientas ya funcionan (con motor
# libaio en fio), no se hace nada. Usa sudo (no-op como root: el driver
# corre el script con sudo -S).
install_nix() {
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "nixos: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    # Modulo con las herramientas del bench (idempotente: si ya existe no
    # se reescribe).
    if [ ! -f /etc/nixos/distrorl-bench.nix ]; then
        cat > /etc/nixos/distrorl-bench.nix <<'EOF'
# Modulo DistroRL: herramientas del bench como paquetes del sistema.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    gcc
    gnumake
    p7zip
    fio
    sysbench
    openssl
    git
    python3
  ];
}
EOF
    fi
    # Anade el modulo a los imports de configuration.nix (idempotente:
    # si ya esta importado no se toca nada).
    if ! grep -q distrorl-bench.nix /etc/nixos/configuration.nix; then
        sed -i 's|\(./hardware-configuration.nix\)|\1\n      ./distrorl-bench.nix|' /etc/nixos/configuration.nix
    fi
    sudo nixos-rebuild switch
}

# Instala las dependencias en Alpine Linux con apk.
# Sin parametros. Alpine 3.24 (ID=alpine, sin ID_LIKE): sysbench vive en
# el repo community, que setup-alpine deja comentado, asi que se activa
# antes de instalar (idempotente: si ya esta activo el sed no cambia
# nada). build-base trae gcc, make y las cabeceras de musl (musl-dev);
# p7zip aporta 7z; fio, sysbench, openssl, git y python3 van por su
# nombre. bash va explicito: la suite usa env bash y Alpine solo trae
# busybox ash (1.a corrida 2026-12-06: install-deps.sh y run.sh murieron
# con el error de bash ausente y no hubo JSON). coreutils va explicito:
# el date de busybox no soporta %N (imprime el punto sin decimales) y
# t-cpu-build.sh mide 0.0 en las 3 reps (1.a corrida 2026-12-06); con
# GNU date el temporizador funciona como en el resto de distros. Usa
# sudo (el driver corre el script con sudo -S como reox).
install_apk() {
    grep -q '^http.*community' /etc/apk/repositories || sed -i 's|^#\(.*community\)|\1|' /etc/apk/repositories
    sudo apk update
    sudo apk add bash coreutils build-base p7zip fio sysbench openssl git python3
}

# Instala las dependencias en Slackware 15.0 con fuentes (slackpkg no hace
# falta: lo necesario ya viene instalado).
# Sin parametros. Slackware 15.0 (ID=slackware, sin ID_LIKE): el arbol
# oficial NO trae p7zip, fio ni sysbench (verificado 2026-12-07 en el
# PACKAGES.TXT del DVD); gcc, make, openssl, git, python3 y sudo vienen
# en la instalacion completa, y libaio (con sus cabeceras) tambien, asi
# que fio se puede compilar con el motor libaio que usa la suite. p7zip
# 16.02 se compila desde el tarball oficial de SourceForge (misma
# version que el p7zip-full de Debian en las demas distros de la
# campana, y el parser de la suite espera su formato de salida Avr:);
# con gcc 11.2 la compilacion muere en CPP/Windows/ErrorMsg.cpp
# (narrowing en los case E_* del switch sobre DWORD: -fpermissive NO lo
# arregla, hay que pasar -Wno-narrowing en OPTFLAGS) y el install.sh
# instala 7za pero no crea el enlace 7z que usa la suite (se crea a
# mano); fio 3.43 desde el tarball oficial (mismo patron que
# install_pacman_artix); sysbench 1.0.20 desde el tarball de GitHub
# (mismo patron que install_apt_deepin, con --without-mysql
# --without-pgsql; el tarball trae su propio luajit en third_party, que
# es lo que usa al no haber lua en el sistema). Si las herramientas ya
# funcionan (con motor libaio en fio), no se hace nada. Usa sudo (no-op
# como root: el driver corre el script con sudo -S).
install_slackware() {
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "slackware: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    # p7zip 16.02 desde fuentes (no esta en el arbol de Slackware 15.0).
    if ! command -v 7z >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o p7zip_16.02_src_all.tar.bz2 https://sourceforge.net/projects/p7zip/files/p7zip/16.02/p7zip_16.02_src_all.tar.bz2
        tar xjf p7zip_16.02_src_all.tar.bz2
        cd p7zip_16.02
        make -j"$(nproc)" OPTFLAGS="-O -s -Wno-narrowing" >/dev/null
        sudo make install >/dev/null
        # install.sh instala 7za pero no crea el enlace 7z que usa la
        # suite (verificado 2026-12-07: /usr/local/bin/7z ausente tras
        # el install); se crea a mano.
        sudo ln -sf 7za /usr/local/bin/7z
        cd /
    fi
    # fio 3.43 desde fuentes (misma version que en las distros Arch de
    # la campana). libaio y sus cabeceras ya vienen en Slackware 15.0.
    if ! command -v fio >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # sysbench 1.0.20 desde fuentes (misma version que Debian 12 y
    # Arch). autogen.sh necesita automake/autoconf/libtool, que vienen
    # en la instalacion completa; el tarball trae luajit en third_party.
    if ! command -v sysbench >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o sysbench-1.0.20.tar.gz https://github.com/akopytov/sysbench/archive/refs/tags/1.0.20.tar.gz
        tar xzf sysbench-1.0.20.tar.gz
        cd sysbench-1.0.20
        ./autogen.sh >/dev/null 2>&1
        ./configure --prefix=/usr/local --without-mysql --without-pgsql >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
}



# Instala las dependencias en Porteus 5.01 (base Slackware 15.0) con
# slackpkg + fuentes.
# Sin parametros. Porteus (ID=porteus, ID_LIKE=slackware; el os-release
# de fabrica trae ID=slackware, asi que el sistema instalado lleva un
# /etc/os-release reescrito a mano con ID=porteus, como hizo SliTaz, para
# que el JSON no salga como slackware): la base NO trae gcc, git, fio ni
# sysbench (si trae make, python3, openssl, curl y 7z 17.04, que se usa
# tal cual: el parser de la suite espera su formato de salida Avr: y la
# campana ya mezcla versiones de 7z entre distros). slackpkg instala la
# toolchain del arbol de Slackware 15.0 (gcc 11.2.0, gcc-g++, binutils,
# kernel-headers, git, libaio con sus cabeceras, automake, autoconf,
# libtool, pkg-config, m4, make real con guile+gc, perl para los
# autotools); fio 3.43 y sysbench
# 1.0.20 se compilan desde los
# tarballs oficiales (mismo patron que install_slackware: el arbol no
# trae ni fio ni sysbench). OJO: /usr/bin/make de la base es un script
# senor de Porteus que avisa de que falta el modulo devel y espera un
# Enter (001-core.xzm lo trae como interim); el `make` del arbol lo
# sustituye por el GNU Make real, que a su vez exige guile y gc en
# ejecucion. El espejo por defecto ya viene activo en
# /etc/slackpkg/mirrors; si las listas del repo no existen se importan
# antes la llave GPG y las listas (`slackpkg update gpg` + `slackpkg
# update`). Si las herramientas ya funcionan (con motor libaio en fio),
# no se hace nada. Usa sudo (no-op como root: el driver corre el script
# con sudo -S). OJO: los flags de slackpkg usan guion bajo
# (-default_answer=yes); con guion (-default-answer) imprime el uso y no
# instala (verificado 2026-12-07). Y si una corrida anterior murio a
# medias puede quedar un bloqueo huerfano en /var/lock/slackpkg.*: solo
# se borra si ningun slackpkg esta corriendo.
install_porteus() {
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "porteus: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    export TERM="${TERM:-xterm}"
    # Espejo: si ninguno esta activo, se activa el de slackware.com.
    if ! grep -Eq '^https?://[^#]*slackware64-15.0' /etc/slackpkg/mirrors; then
        sed -i 's|^#\(https://mirrors.slackware.com/slackware/slackware64-15.0/\)|\1|' /etc/slackpkg/mirrors
    fi
    # Listas del repo: si faltan, se importan la llave GPG y las listas.
    if [ ! -s /var/lib/slackpkg/PACKAGES.TXT ]; then
        slackpkg update gpg >/dev/null 2>&1
        slackpkg update >/dev/null 2>&1
    fi
    # Bloqueo huerfano de una corrida anterior muerta a medias.
    if ls /var/lock/slackpkg.* >/dev/null 2>&1 && ! pgrep -x slackpkg >/dev/null 2>&1; then
        rm -f /var/lock/slackpkg.*
    fi
    # Toolchain y herramientas de compilacion del arbol de Slackware 15.0.
    # OJO: el paquete de pkg-config se llama `pkg-config`, no `pkgconf`
    # (verificado 2026-12-07: `slackpkg search pkgconf` no casa nada).
    if ! command -v gcc >/dev/null 2>&1 || ! command -v git >/dev/null 2>&1 \
        || ! command -v pkg-config >/dev/null 2>&1 \
        || [ ! -f /usr/include/libaio.h ]; then
        sudo slackpkg -batch=on -default_answer=yes -dialog=off install gcc gcc-g++ binutils kernel-headers git libaio automake autoconf libtool pkg-config m4 make guile gc perl
    fi
    # La cabecera libaio.h: el paquete libaio la trae, pero en la 1.a
    # instalacion (2026-12-07) el resto del paquete si estaba y la
    # cabecera no; sin ella fio se compila sin motor libaio. Si falta
    # y el paquete esta instalado, se reinstala.
    if [ ! -f /usr/include/libaio.h ] && ls /var/log/packages/libaio-* >/dev/null 2>&1; then
        sudo slackpkg -batch=on -default_answer=yes -dialog=off reinstall libaio
    fi
    # libc_nonshared.a + cabeceras de la glibc: la base de Porteus trae
    # la glibc 2.35 sin los .a ni las cabeceras (Porteus los recorta al
    # construir 001-core.xzm) y el script enlazador /usr/lib64/libc.so
    # exige libc_nonshared.a para enlazar CUALQUIER programa (sin el, ni
    # un main vacio compila: ld "cannot find /usr/lib64/libc_nonshared.a",
    # verificado 2026-12-07; sin las cabeceras, ni stdio.h existe y fio
    # muere en `#include_next <limits.h>`). El arbol 15.0 trae glibc
    # 2.33, MAS VIEJA que la instalada (2.35): NO se reinstala glibc
    # (seria un downgrade). Solo se extraen esos archivos del .txz de
    # parches 2.33: el .a solo satisface al enlazador y no se enlaza nada
    # de el si ningun simbolo queda sin definir (es el caso de las
    # cargas de la suite), y las cabeceras 2.33 declaran las mismas APIs.
    if [ ! -f /usr/lib64/libc_nonshared.a ] || [ ! -f /usr/include/stdio.h ]; then
        cd /tmp
        curl -fsSL -o glibc-2.33.txz https://mirrors.slackware.com/slackware/slackware64-15.0/patches/packages/glibc-2.33-x86_64-9_slack15.0.txz
        tar xJf glibc-2.33.txz usr/lib64/libc_nonshared.a usr/include
        sudo cp usr/lib64/libc_nonshared.a /usr/lib64/libc_nonshared.a
        sudo cp -a usr/include/. /usr/include/
        cd /
    fi
    # Scripts de enlace -lpthread/-ldl/-lrt/-lutil: la base tampoco trae
    # /usr/lib64/libpthread.so, libdl.so, librt.so ni libutil.so (ni el
    # .txz 2.33 los trae: solo trae libc.so y libm.so), asi que `ld`
    # rechaza "-lpthread" y "-ldl" al enlazar fio. Se crean los 4 scripts
    # apuntando a las bibliotecas de ejecucion 2.35 que SI existen en
    # /lib64 (libpthread.so.0, libdl.so.2, librt.so.1, libutil.so.1):
    # el script solo dice al enlazador que .so registrar como NEEDED y
    # los simbolos se resuelven en ejecucion contra la 2.35 instalada.
    # En 2.35 libpthread_nonshared.a ya no existe (pthread vive en libc),
    # asi que el script de pthread NO lo referencia.
    for spec in "pthread libpthread.so.0" "dl libdl.so.2" "rt librt.so.1" "util libutil.so.1"; do
        lib=${spec%% *}; soname=${spec##* }
        if [ ! -f "/usr/lib64/lib${lib}.so" ]; then
            printf '/* GNU ld script */\nOUTPUT_FORMAT(elf64-x86-64)\nGROUP ( /lib64/%s )\n' "$soname" | sudo tee "/usr/lib64/lib${lib}.so" >/dev/null
        fi
    done
    # fio 3.43 desde fuentes (misma version que en las distros Arch de
    # la campana). libaio y sus cabeceras vienen del arbol (ver arriba).
    if ! command -v fio >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # sysbench 1.0.20 desde fuentes (misma version que Debian 12 y
    # Arch). autogen.sh necesita automake/autoconf/libtool, que vienen
    # del arbol (ver arriba); el tarball trae luajit en third_party.
    if ! command -v sysbench >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o sysbench-1.0.20.tar.gz https://github.com/akopytov/sysbench/archive/refs/tags/1.0.20.tar.gz
        tar xzf sysbench-1.0.20.tar.gz
        cd sysbench-1.0.20
        ./autogen.sh >/dev/null 2>&1
        ./configure --prefix=/usr/local --without-mysql --without-pgsql >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
}

# Instala las dependencias en Void Linux con xbps.
# Sin parametros. Void (ID=void, sin ID_LIKE): todos los paquetes del
# bench estan en los repos oficiales (verificado 2026-12-07 con
# xbps-query -R): gcc, make, p7zip (aporta 7z), fio, sysbench, openssl,
# git, python3 y curl. bash y coreutils ya vienen en la base (la suite
# usa env bash y el date de GNU para el temporizador de cpu-build).
# xbps-install -S solo sincroniza el indice (como apk update); no se
# actualiza el sistema entero para no cambiar la toolchain medida. Si el
# fio del repo no trajera el motor libaio que usa la suite, se compila
# fio 3.43 desde fuentes (mismo patron que install_pacman_artix).
# Si las herramientas ya funcionan (con motor libaio en fio), no se hace
# nada. Usa sudo (no-op como root: el driver corre el script con
# sudo -S).
install_xbps() {
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "void: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    # La ISO es de 2025-02 y su xbps es anterior al que exige el indice
    # actual del repo (1.a corrida 2026-12-07: toda operacion aborta con
    # "The 'xbps' package must be updated" y codigo 16, y 10 pruebas
    # quedaron missing). Se actualiza solo el gestor, sin -Syu del
    # sistema, para no cambiar la toolchain medida.
    sudo xbps-install -y -u xbps
    sudo xbps-install -S
    sudo xbps-install -y gcc make p7zip fio sysbench openssl git python3 curl
    # El curl 8.23 del repo exige libssh2 con el simbolo
    # libssh2_session_callback_set2 (libssh2 >= 1.11.1), pero la ISO trae
    # libssh2 1.11.0_2 y xbps no lo actualiza solo (la dependencia de curl
    # se conforma con >= 1.11.0). Con el libcurl nuevo y el libssh2 viejo,
    # NetworkManager muere al arrancar con "symbol lookup error" y la VM
    # se queda sin red en el siguiente arranque (3.a corrida 2026-12-07:
    # el driver no encontro IP con SSH). Se actualiza solo libssh2.
    sudo xbps-install -y -u libssh2
    # fio del repo sin motor libaio no sirve: la suite usa
    # --ioengine=libaio y el test quedaria invalid (mismo fallo que en
    # Gentoo 2026-12-07). Se prueba el motor y, si falla, se recompila
    # fio 3.43 desde fuentes con libaio del repo.
    if ! fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1; then
        rm -f /tmp/fio-probe /tmp/fio-probe.json
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json
}

# Instala las dependencias en Solus 4.9 con eopkg.
# Sin parametros. Solus trae ID=solus SIN ID_LIKE (sin el caso explicito
# caeria al fallback ID_LIKE -> gestor desconocido y el script saldria
# con error; ver install_xbps). Paquetes: gcc, glibc-devel (las cabeceras
# de la libc: en Solus gcc NO las trae, como en OpenMandriva), make,
# binutils, 7zip (el paquete se llama 7zip, no p7zip: eopkg info p7zip
# dice "not found" y aborta toda la transaccion; verificado 2026-12-07),
# existen en el repo Solus (verificado 2026-12-07 por eopkg info).
# OJO: instalar openssh-server (necesario para el driver: la ISO no trae
# el servidor ni la unidad sshd) arrastro 643 paquetes de actualizacion
# de la base (la ISO es de abril 2026 y el repo va por diciembre): el
# sistema medido lleva la toolchain actualizada del repo, no la de la ISO.
# El probe inicial hace el script idempotente entre corridas del driver.
install_eopkg() {
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "solus: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    sudo eopkg install -y gcc glibc-devel make binutils 7zip fio sysbench openssl git python3 curl
    # 7zip instala 7z directamente; si por algun motivo solo quedara 7za,
    # se crea el enlace que usa la suite (mismo caso que en
    # Slackware 15.0, 2026-12-07).
    if ! command -v 7z >/dev/null 2>&1 && command -v 7za >/dev/null 2>&1; then
        sudo ln -sf 7za /usr/local/bin/7z
    fi
    # fio del repo sin motor libaio no sirve: la suite usa
    # --ioengine=libaio y el test quedaria invalid (mismo fallo que en
    # Gentoo y Void 2026-12-07). Se prueba el motor y, si falla, se
    # recompila fio 3.43 desde fuentes con libaio-devel del repo.
    if ! fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1; then
        rm -f /tmp/fio-probe /tmp/fio-probe.json
        sudo eopkg install -y libaio-devel
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json
}

# Instala las dependencias en Chimera Linux con apk (cports).
# Sin parametros. Chimera (ID=chimera, SIN ID_LIKE): su compilador de
# sistema es Clang/LLVM, NO GCC (el repo no trae paquete gcc: solo
# cross-compilers; verificado 2026-12-07 con apk search). La suite
# compila con `gcc -O2` (run.sh, t-cpu-build.sh y el Makefile de
# c-build lo fijan), asi que se instala llvm-clang y se enlaza
# /usr/bin/gcc -> clang (y cc -> clang): la toolchain medida sigue
# siendo la de Chimera, solo invocada con el nombre que espera la
# suite; env.py registra «clang version 23.1.6» en el JSON. GNU make
# viene en el paquete gmake, que YA instala /usr/bin/make real (su
# /usr/bin/gmake es un enlace a make: NO enlazar make -> gmake, que
# crea un bucle; 1.a prueba 2026-12-07). Paquetes del repo: 7zip 26.06
# (aporta 7z), fio 3.40 (con motor libaio, probado), git, curl,
# openssl3 y python (ya vienen), musl-devel (cabeceras libc) y
# linux-headers. sysbench NO esta en el repo: se compila 1.0.20 desde
# el tarball de GitHub con CC=clang (mismo patron que
# install_apt_deepin/install_slackware, con --without-mysql
# --without-pgsql; autoconf/automake/libtool/pkgconf del repo) y se
# enlaza a /usr/bin/sysbench porque /usr/local/bin NO esta en el PATH
# de reox por SSH (el PATH es /bin:/usr/bin:/sbin:/usr/sbin).
# Chimera NO empaqueta sudo (usa opendoas): el driver corre
# install-deps.sh con `sudo -S`, asi que se instala un shim
# /usr/bin/sudo -> doas (traduce -S/-n/-E/-H/-u/--) y se pone
# `permit nopass :wheel` en /etc/doas.conf (la linea de serie es
# `permit persist :wheel`, que pediria contrasena por tty y el driver
# no interactivo fallaria). El shim y el nopass se aseguran aqui de
# forma idempotente (en la instalacion ya se crearon desde el chroot
# del live antes del primer arranque). El sed es BSD (Chimera): -i
# exige extension, por eso `-i ""`. Si las herramientas ya funcionan
# (con motor libaio en fio), no se hace nada. Usa sudo (no-op como
# root: el driver corre el script con sudo -S).
install_chimera() {
    # Shim sudo -> doas (idempotente; ver cabecera).
    if [ ! -x /usr/bin/sudo ]; then
        cat > /usr/bin/sudo <<'SUDO_SHIM_EOF'
#!/bin/sh
# Shim sudo -> doas para Chimera (sin paquete sudo; ver install_chimera).
# Traduce las llamadas del driver (sudo -S <cmd>) a doas; doas.conf da
# nopass a :wheel, asi que no pide contrasena por tty.
while [ $# -gt 0 ]; do
    case "$1" in
        -S|-n|-E|-H) shift ;;
        -u) shift 2 ;;
        --) shift; break ;;
        -*) shift ;;
        *) break ;;
    esac
done
exec /usr/bin/doas "$@"
SUDO_SHIM_EOF
        chmod 755 /usr/bin/sudo
    fi
    if grep -q "^permit persist :wheel" /etc/doas.conf 2>/dev/null; then
        sed -i "" "s/^permit persist :wheel/permit nopass :wheel/" /etc/doas.conf
    fi
    # gcc/cc -> clang (idempotente; ver cabecera). NO tocar make: el
    # paquete gmake ya instala /usr/bin/make real.
    [ -e /usr/bin/clang ] && ln -sf clang /usr/bin/gcc && ln -sf clang /usr/bin/cc
    # Enlace visible para reox (su PATH no trae /usr/local/*): se
    # asegura siempre, tambien cuando sysbench ya estaba instalado y
    # el bloque anterior se salto (la comprobacion `command -v` se
    # hace como root, que si trae /usr/local/sbin en el PATH).
    if [ -x /usr/local/bin/sysbench ]; then
        ln -sf /usr/local/bin/sysbench /usr/bin/sysbench
    elif [ -x /usr/local/sbin/sysbench ]; then
        ln -sf /usr/local/sbin/sysbench /usr/bin/sysbench
    fi
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "chimera: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    apk update
    apk add llvm-clang binutils gmake musl-devel linux-headers 7zip fio git curl autoconf automake libtool pkgconf
    ln -sf clang /usr/bin/gcc
    ln -sf clang /usr/bin/cc
    # sysbench 1.0.20 desde fuentes (no esta en el repo de Chimera).
    if ! command -v sysbench >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o sysbench-1.0.20.tar.gz https://github.com/akopytov/sysbench/archive/refs/tags/1.0.20.tar.gz
        tar xzf sysbench-1.0.20.tar.gz
        cd sysbench-1.0.20
        ./autogen.sh >/dev/null 2>&1
        CC=clang ./configure --prefix=/usr/local --without-mysql --without-pgsql >/dev/null
        make -j"$(nproc)" >/dev/null
        make install >/dev/null
        cd /
        # /usr/local/bin no esta en el PATH de reox por SSH: se enlaza
        # a /usr/bin para que la suite lo encuentre (como gcc).
        ln -sf /usr/local/bin/sysbench /usr/bin/sysbench
    fi
    # fio del repo sin motor libaio no sirve: la suite usa
    # --ioengine=libaio y el test quedaria invalid (mismo fallo que en
    # Gentoo y Void 2026-12-07). Se prueba el motor y, si falla, se
    # recompila fio 3.43 desde fuentes con libaio del repo.
    if ! fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1; then
        rm -f /tmp/fio-probe /tmp/fio-probe.json
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        CC=clang ./configure --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        make install >/dev/null
        cd /
        ln -sf /usr/local/bin/fio /usr/bin/fio
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json
}

# Instala las dependencias en Bazzite (Fedora Atomic, ostree).
# Sin parametros. Bazzite trae ID=bazzite con ID_LIKE=fedora; sin caso
# explicito caeria al fallback ID_LIKE -> install_dnf y dnf no existe
# (ni /usr escribible) en un sistema ostree. La base ya trae gcc, make,
# 7z, openssl, git y python3; solo faltan fio y sysbench, que se anaden
# como paquetes en capas con rpm-ostree install (repos de Fedora 45:
# fio 3.42, sysbench 1.0.20). La capa solo se aplica en el siguiente
# arranque: este script NO reinicia (el driver no sobrevive a un
# reinicio a mitad de corrida); si falta algo, lo instala en capa y
# avisa de que hace falta reiniciar antes de medir. La preparacion
# (rpm-ostree install + reinicio) se hace una sola vez antes de la
# corrida, como sshd en nitrux-prep.sh. Si gcc/make/7z/fio/sysbench ya
# funcionan (fio con motor libaio), no se hace nada.
install_bazzite() {
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=t --rw=read --bs=4k --size=10M --direct=1 --numjobs=1 \
            --ioengine=libaio --iodepth=8 --filename=/tmp/distrorl-fio-check \
            --output-format=json --output=/tmp/distrorl-fio-check.json >/dev/null 2>&1 \
        && [ -s /tmp/distrorl-fio-check.json ]; then
        echo "bazzite: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/distrorl-fio-check /tmp/distrorl-fio-check.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/distrorl-fio-check /tmp/distrorl-fio-check.json /tmp/distrorl-gcc-check
    sudo rpm-ostree install fio sysbench
    echo "AVISO bazzite: fio/sysbench en capa; reinicia (systemctl reboot) y vuelve a correr install-deps.sh antes de medir" >&2
}

# Instala las dependencias en HoloISO (SteamOS 1.3, ID=steamos,
# ID_LIKE=arch): pacman en el sistema base NO sirve.
# Sin parametros. El sistema instalado se identifica como SteamOS
# (ID=steamos, no holoiso) y es inmutable al estilo SteamOS: /usr es
# de solo lectura (steamos-readonly) y los repos de HoloISO
# (cd2.holoiso.ru.eu.org, ossupport) ya no responden; los demas
# apuntan al espejo de SteamOS, de junio de 2024, incompatible con
# la toolchain actual sin actualizar todo el sistema. Por eso, como
# en blendOS, no se instala nada en el sistema: gcc, make, openssl,
# git, python3, curl, autoconf, automake, libtool y las cabeceras de
# libaio y lua 5.4 YA vienen en la base (gcc 13.2.1, python 3.11.7)
# y solo faltan 7z, fio y sysbench, que se compilan desde fuentes a
# /usr/local (ext4 aparte, escribible y persistente, como en
# endless/nitrux/blendos): fio 3.43 (misma version que trae Arch
# extra) con motor libaio, sysbench 1.0.20 (misma version que Debian
# 12 y Arch) con lua 5.4 del sistema y 7zip 26.06 (misma version que
# el paquete 7zip de Arch) con uasm, que se baja con pacman --root
# a /tmp/pacroot usando solo core/extra del espejo geo de Arch
# (el pacman.conf del sistema trae los repos muertos de HoloISO y
# su sync aborta; la mirrorlist completa del sistema tarda minutos
# probando espejos muertos, por eso se fija un solo espejo).
# Si 7z/fio/sysbench ya funcionan, no se hace nada.
install_steamos() {
    # Prueba real (como en nitrux): 7z responde, fio con motor libaio
    # (una lectura de 10M) y sysbench --version. Ni «fio --version» ni
    # «command -v» bastan: fio compila sin libaio si faltan las
    # cabeceras y sysbench arranca aunque le falte lua.
    if 7z i >/dev/null 2>&1 \
        && fio --name=t --rw=read --bs=4k --size=10M --direct=1 --numjobs=1 \
            --ioengine=libaio --iodepth=8 --filename=/tmp/distrorl-fio-check \
            --output-format=json --output=/tmp/distrorl-fio-check.json >/dev/null 2>&1 \
        && [ -s /tmp/distrorl-fio-check.json ] \
        && sysbench --version >/dev/null 2>&1; then
        echo "steamos: 7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/distrorl-fio-check /tmp/distrorl-fio-check.json
        return 0
    fi
    rm -f /tmp/distrorl-fio-check /tmp/distrorl-fio-check.json
    # /usr/local/lib no entra en la ruta del cargador en Arch (verificado
    # 2026-12-07: ldconfig -p no lista nada de /usr/local/lib); se
    # registra como en blendOS para los binarios que se instalan ahi.
    if [ ! -f /etc/ld.so.conf.d/usrlocal.conf ]; then
        echo "/usr/local/lib" > /etc/ld.so.conf.d/usrlocal.conf
        ldconfig
    fi
    # uasm: ensamblador que necesita 7zip para sus rutinas ASM (sin el,
    # 7z compila sin ASM y el bench de compresion sale mucho mas lento
    # que en las demas distros). Se baja con pacman --root a /tmp
    # (base de datos y cache en /tmp, escribible) con un pacman.conf
    # minimo que solo usa core/extra del espejo geo de Arch; el
    # pacman.conf del sistema apunta a los repos muertos de HoloISO.
    # Se copia a /usr/local/bin para que sobreviva a la limpieza de
    # /tmp y quede en el PATH de la compilacion de 7zip.
    if ! command -v uasm >/dev/null 2>&1; then
        printf '[options]\nArchitecture = auto\nSigLevel = Never\n[core]\nServer = https://geo.mirror.pkgbuild.com/$repo/os/$arch\n[extra]\nServer = https://geo.mirror.pkgbuild.com/$repo/os/$arch\n' > /tmp/arch-pacman.conf
        rm -rf /tmp/pacroot
        mkdir -p /tmp/pacroot/var/lib/pacman /tmp/pacroot/var/cache/pacman/pkg
        sudo pacman --config /tmp/arch-pacman.conf --root /tmp/pacroot --dbpath /tmp/pacroot/var/lib/pacman --cachedir /tmp/pacroot/var/cache/pacman/pkg -Sy --noconfirm uasm
        cp /tmp/pacroot/usr/bin/uasm /usr/local/bin/
    fi
    if ! command -v fio >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    if ! command -v sysbench >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o sysbench-1.0.20.tar.gz https://github.com/akopytov/sysbench/archive/refs/tags/1.0.20.tar.gz
        tar xzf sysbench-1.0.20.tar.gz
        cd sysbench-1.0.20
        ./autogen.sh >/dev/null
        ./configure --without-mysql --without-pgsql >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    if ! command -v 7z >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o 7z2606-src.tar.xz https://github.com/ip7z/7zip/releases/download/26.06/7z2606-src.tar.xz
        tar xf 7z2606-src.tar.xz
        for c in Bundles/Alone Bundles/Alone7z Bundles/Format7zF Bundles/SFXCon UI/Console; do
            make -C "CPP/7zip/$c" -f ../../cmpl_gcc.mak PLATFORM=x64 IS_X64=1 MY_ASM=uasm USE_ASM=1 LFLAGS_STRIP= CC=cc CXX=g++ -j"$(nproc)" >/dev/null
        done
        sudo mkdir -p /usr/local/lib/7zip
        sudo install -m755 CPP/7zip/Bundles/Alone/b/g/7za CPP/7zip/Bundles/Alone7z/b/g/7zr CPP/7zip/Bundles/Format7zF/b/g/7z.so CPP/7zip/UI/Console/b/g/7z /usr/local/lib/7zip/
        sudo install -m755 CPP/7zip/Bundles/SFXCon/b/g/7zCon /usr/local/lib/7zip/7zCon.sfx
        for p in 7za 7zr 7z; do
            printf '#!/bin/sh\nexec /usr/local/lib/7zip/%s "$@"\n' "$p" | sudo tee "/usr/local/bin/$p" >/dev/null
            sudo chmod 755 "/usr/local/bin/$p"
        done
        cd /
    fi
    command -v fio >/dev/null 2>&1 || echo "AVISO: fio no se pudo instalar" >&2
    command -v sysbench >/dev/null 2>&1 || echo "AVISO: sysbench no se pudo instalar" >&2
    command -v 7z >/dev/null 2>&1 || echo "AVISO: 7z no se pudo instalar" >&2
}

# Instala las dependencias en SliTaz cooking (core x86_64) con tazpkg +
# fio y sysbench desde fuentes.
# Sin parametros. SliTaz (ID=slitaz, sin /etc/os-release de fabrica: se
# crea uno en el sistema instalado; ver el respaldo de ID arriba): el
# repo cooking trae gcc 6.3.0, make, binutils, glibc-dev (cabeceras),
# p7zip-full 16.02 (provee 7z), python3 3.8.3 (con sqlite3), git, curl,
# libaio-dev, automake, autoconf, libtool y pkg-config, pero NO trae fio
# ni sysbench (verificado 2026-12-07 en packages.list): esos dos se
# compilan desde los tarballs oficiales, mismo patron que
# install_slackware (fio 3.43 con el motor libaio que usa la suite;
# sysbench 1.0.20 con --without-mysql --without-pgsql). El sudo de la
# base es solo un envoltorio de su (no acepta -S ni lee /etc/sudoers):
# hay que instalar el sudo real (tazpkg get-install sudo) y un
# /etc/sudoers con %wheel, o el driver no puede correr este script
# (verificado 2026-12-07: el envoltorio ejecutaba "-S ..." como
# comando). La recarga del repo (tazpkg recharge) se hace siempre: la
# base instalada no trae la lista de paquetes. Usa sudo (no-op como
# root: el driver corre el script con sudo -S).
install_slitaz() {
    # fio/sysbench se instalan en /usr/local, pero el PATH de reox
    # por SSH no interactivo en SliTaz es solo /usr/bin:/bin: sin estos
    # enlaces la suite no los ve (2.a corrida 2026-12-07: binarios
    # presentes en /usr/local/bin y 5 pruebas missing).
    [ -x /usr/local/bin/fio ] && sudo ln -sf /usr/local/bin/fio /usr/bin/fio
    [ -x /usr/local/bin/sysbench ] && sudo ln -sf /usr/local/bin/sysbench /usr/bin/sysbench
    # Idempotencia: si gcc/make/7z/sysbench ya funcionan y fio responde
    # con el motor libaio que usa la suite, no se hace nada (mismo
    # patron que install_slackware, con la sonda de motor de
    # install_portage: un fio compilado sin libaio se da por bueno con
    # solo command -v y el test quedaria invalid).
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "slitaz: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    # Recarga de la lista de paquetes y toolchain + herramientas del repo.
    # linux-api-headers es obligatorio: sin /usr/include/linux/limits.h
    # el configure de fio y el de sysbench abortan (1.a corrida
    # 2026-12-07: ambas herramientas MISSING y 5 pruebas en missing).
    sudo tazpkg recharge
    # sftp-server va en la misma lista aunque el driver lo necesita
    # ANTES de este script (copia la suite con scp): en el guest actual
    # ya esta instalado (1.a corrida 2026-12-07: sin el, el scp aborta
    # con «/usr/sbin/sftp-server: not found» porque dropbear no lo
    # trae); aqui queda registrado para una reinstalacion.
    sudo tazpkg get-install gcc make glibc-dev binutils linux-api-headers p7zip-full python3 git curl libaio-dev automake autoconf libtool pkg-config sftp-server
    # fio 3.43 desde fuentes (no esta en el repo cooking). libaio y sus
    # cabeceras vienen del paquete libaio-dev, instalado arriba; si el
    # fio que hay no trae el motor libaio, se recompila con el ya
    # presente (misma sonda que install_portage).
    if command -v fio >/dev/null 2>&1; then
        if fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1; then
            rm -f /tmp/fio-probe
        else
            rm -f /tmp/fio-probe /tmp/fio-probe.json
            cd /tmp
            curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
            tar xzf fio-3.43.tar.gz
            cd fio-3.43
            ./configure --prefix=/usr/local --disable-native >/dev/null
            make -j"$(nproc)" >/dev/null
            sudo make install >/dev/null
            cd /
        fi
    else
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # sysbench 1.0.20 desde fuentes (no esta en el repo cooking).
    # autogen.sh necesita automake/autoconf/libtool, instalados arriba;
    # el tarball trae luajit en third_party.
    if ! command -v sysbench >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o sysbench-1.0.20.tar.gz https://github.com/akopytov/sysbench/archive/refs/tags/1.0.20.tar.gz
        tar xzf sysbench-1.0.20.tar.gz
        cd sysbench-1.0.20
        ./autogen.sh >/dev/null 2>&1
        ./configure --prefix=/usr/local --without-mysql --without-pgsql >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # fio/sysbench se instalan en /usr/local, pero el PATH de reox
    # por SSH no interactivo en SliTaz es solo /usr/bin:/bin: sin estos
    # enlaces la suite no los ve (2.a corrida 2026-12-07: binarios
    # presentes en /usr/local/bin y 5 pruebas missing).
    [ -x /usr/local/bin/fio ] && sudo ln -sf /usr/local/bin/fio /usr/bin/fio
    [ -x /usr/local/bin/sysbench ] && sudo ln -sf /usr/local/bin/sysbench /usr/bin/sysbench
}


# Tiny Core Linux 17.1 (CorePlus, ID=tinycore SIN ID_LIKE; sin el caso
# explicito caeria al fallback ID_LIKE -> gestor desconocido y el script
# saldria con error; ver install_slitaz).
# Gestor tce-load (.tcz, espejo ibiblio: el repo principal
# repo.tinycorelinux.net NO responde desde el NAT de HAL — ping 100 %
# perdido y HTTP con timeout, verificado 2026-12-07 —; /opt/tcemirror
# ya apunta a http://distro.ibiblio.org/tinycorelinux/ y persiste en
# mydata.tgz, pero aqui se asegura de forma idempotente).
# CorePlus 17.1 es de 32 bits (uname -m i686; el repo es 17.x/x86):
# gcc, 7z, fio y sysbench se compilan y ejecutan en 32 bits; los
# numeros de CPU no son comparables 1:1 con las distros de 64 bits
# (caveat en docs/lote8-progreso.md, como el de disco de
# puppy/slitaz). La raiz (/) es un ramdisk: lo compilado desde fuentes
# en /usr/local NO persiste entre arranques y se reconstruye en cada
# corrida (las .tcz del repo si persisten: van al tce del disco y a
# onboot.lst). sudo NO es un .tcz (esta en la base) y openssh/tzdata ya
# estan en onboot (instalacion del sistema, no de este script).
# El repo trae compiletc (gcc+make+cabeceras), p7zip, git, curl,
# python3.14 (aporta python3.14; el enlace python3 se crea aqui si
# falta), automake/autoconf/libtool/pkg-config y libaio (solo la
# libreria, SIN cabeceras: fio necesita libaio.h, asi que libaio se
# compila desde fuentes antes que fio, mismo patron que
# install_slackware/install_slitaz). fio 3.43 y sysbench 1.0.20 NO
# estan en el repo: se compilan desde los tarballs oficiales. Usa sudo
# (no-op como root: el driver corre el script con sudo -S); tce-load
# es la excepcion: rechaza correr como root (checknotroot en
# /usr/bin/tce-load) y llama a sudo por dentro, asi que se baja a reox
# con su (reox tiene NOPASSWD en sudoers, puesto en la instalacion del
# sistema) y bash va en la misma lista porque la base solo trae ash.
install_tinycore() {
    # Espejo ibiblio (ver cabecera); tce-load lee /opt/tcemirror.
    if ! grep -q ibiblio /opt/tcemirror 2>/dev/null; then
        echo http://distro.ibiblio.org/tinycorelinux/ > /opt/tcemirror
    fi
    # fio/sysbench se instalan en /usr/local y python3.14 aporta
    # python3.14; por si el PATH de reox por SSH no trae
    # /usr/local/bin, se enlazan a /usr/bin (mismo patron que
    # install_slitaz: alli el PATH era solo /usr/bin:/bin). Van
    # ANTES de la comprobacion de idempotencia porque /usr/local y
    # /usr/bin son ramdisk y los enlaces se pierden en cada arranque.
    [ -x /usr/local/bin/fio ] && sudo ln -sf /usr/local/bin/fio /usr/bin/fio
    [ -x /usr/local/bin/sysbench ] && sudo ln -sf /usr/local/bin/sysbench /usr/bin/sysbench
    [ -x /usr/local/bin/python3.14 ] && [ ! -e /usr/local/bin/python3 ] && sudo ln -s python3.14 /usr/local/bin/python3
    # Idempotencia: si gcc/make/7z/sysbench ya funcionan y fio responde
    # con el motor libaio que usa la suite, no se hace nada (mismo
    # patron que install_slackware, con la sonda de motor de
    # install_portage: un fio compilado sin libaio se da por bueno con
    # solo command -v y el test quedaria invalid).
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "tinycore: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    # Toolchain + herramientas del repo. tce-load -wi resuelve las .dep
    # y anade cada extension a onboot.lst (persiste en el tce del disco).
    su reox -c 'tce-load -wi bash compiletc p7zip python3.14 git curl libaio automake autoconf libtool pkg-config coreutils'
    [ -x /usr/local/bin/python3.14 ] && [ ! -e /usr/local/bin/python3 ] && sudo ln -s python3.14 /usr/local/bin/python3
    # libaio desde fuentes (el .tcz del repo trae solo la libreria, sin
    # libaio.h; sin cabeceras el configure de fio desactiva el motor
    # libaio). Version 0.3.113, la ultima estable.
    if [ ! -f /usr/local/include/libaio.h ]; then
        cd /tmp
        curl -fsSL -o libaio-0.3.113.tar.gz https://ftp.debian.org/debian/pool/main/liba/libaio/libaio_0.3.113.orig.tar.gz
        rm -rf libaio-0.3.113
        tar xzf libaio-0.3.113.tar.gz
        cd libaio-0.3.113
        make -j"$(nproc 2>/dev/null || echo 4)" >/dev/null
        sudo make install prefix=/usr/local >/dev/null
        cd /
    fi
    # fio 3.43 desde fuentes (no esta en el repo). libaio y sus
    # cabeceras vienen del paso anterior; si el fio que hay no trae el
    # motor libaio, se recompila con el ya presente (misma sonda que
    # install_portage).
    if command -v fio >/dev/null 2>&1; then
        if fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1; then
            rm -f /tmp/fio-probe
        else
            rm -f /tmp/fio-probe /tmp/fio-probe.json
            cd /tmp
            curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
            rm -rf fio-3.43
            tar xzf fio-3.43.tar.gz
            cd fio-3.43
            ./configure --prefix=/usr/local --disable-native --extra-ldflags="-latomic" >/dev/null
            make -j"$(nproc 2>/dev/null || echo 4)" >/dev/null
            sudo make install >/dev/null
            cd /
        fi
    else
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        rm -rf fio-3.43
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --prefix=/usr/local --disable-native --extra-ldflags="-latomic" >/dev/null
        make -j"$(nproc 2>/dev/null || echo 4)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # libtool.tcz NO trae los .m4 de libtool en
    # /usr/local/share/aclocal (verificado 2026-12-07: solo README,
    # bison-i18n.m4 y pkg.m4): sin ellos libtoolize falla con
    # "'/usr/local/share/aclocal/libtool.m4' does not exist" y el
    # autogen.sh de sysbench no genera configure. Se bajan del tarball
    # oficial de libtool (version tomada de libtool --version, 2.5.4 en
    # el repo 17.x). Como /usr/local es ramdisk, se repone en cada
    # corrida si falta.
    if [ ! -f /usr/local/share/aclocal/libtool.m4 ]; then
        LT_VER=$(libtool --version 2>/dev/null | head -1 | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1)
        cd /tmp
        curl -fsSL -o "libtool-$LT_VER.tar.gz" "https://ftp.gnu.org/gnu/libtool/libtool-$LT_VER.tar.gz"
        tar xzf "libtool-$LT_VER.tar.gz" "libtool-$LT_VER/m4"
        sudo cp "libtool-$LT_VER"/m4/*.m4 /usr/local/share/aclocal/
        cd /
    fi
    # sysbench 1.0.20 desde fuentes (no esta en el repo).
    # autogen.sh necesita automake/autoconf/libtool, instalados arriba;
    # el tarball trae luajit en third_party.
    if ! command -v sysbench >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o sysbench-1.0.20.tar.gz https://github.com/akopytov/sysbench/archive/refs/tags/1.0.20.tar.gz
        rm -rf sysbench-1.0.20
        tar xzf sysbench-1.0.20.tar.gz
        cd sysbench-1.0.20
        ./autogen.sh >/dev/null 2>&1
        ./configure --prefix=/usr/local --without-mysql --without-pgsql CFLAGS="-march=i686 -O2" LIBS="-latomic" >/dev/null
        make -j"$(nproc 2>/dev/null || echo 4)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # fio/sysbench se instalan en /usr/local; por si el PATH de reox por
    # SSH no trae /usr/local/bin, se enlazan a /usr/bin (ver cabecera).
    [ -x /usr/local/bin/fio ] && sudo ln -sf /usr/local/bin/fio /usr/bin/fio
    [ -x /usr/local/bin/sysbench ] && sudo ln -sf /usr/local/bin/sysbench /usr/bin/sysbench
    [ -x /usr/local/bin/python3.14 ] && [ ! -e /usr/local/bin/python3 ] && sudo ln -s python3.14 /usr/local/bin/python3
}


# Puppy Linux trae ID=debian (como Debian y derivados) pero NAME=Puppy;
# sin esta discriminacion caeria a install_apt y abortaria por los
# paquetes retenidos (ver install_apt_puppy). El fallback *) sigue
# usando $ID_LIKE, asi que el cambio de variable no le afecta.
DISTRO_ID="$ID"
grep -q '^NAME=Puppy' /etc/os-release && DISTRO_ID="puppy"
# Instala las dependencias en Clear Linux 43800 (extra 84; Intel la
# descontinuo en 2025 y el CDN de swupd esta muerto: `swupd bundle-add`
# falla con "Failed to connect to update server ... Manifest.MoM.tar",
# asi que no hay gcc/make/fio/sysbench del gestor). La toolchain es Zig
# 0.15.2 como compilador C (zig cc para glibc 2.42, la de Clear 43800;
# sha256 verificado contra index.json de ziglang.org) con envoltorios
# gcc/cc/ar/ranlib/ld/objcopy en /usr/local/bin; GNU make, libaio, fio
# y la cadena de autotools (m4/autoconf/automake/libtool) se compilan
# desde fuentes, y sysbench 1.0.20 desde el tarball de GitHub con
# autogen.sh. Los binarios compilados usan la glibc de Clear via zig
# (no el gcc nativo de Clear, inexistente): misma clase de caveat que
# tinycore 32 bits. Si las 8 herramientas ya funcionan (con motor
# libaio en fio), no se hace nada. Usa sudo (no-op como root: el driver
# corre el script con sudo -S).
install_clearlinux() {
    # Idempotencia: mismo patron que install_tinycore/install_moss.
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "clear-linux-os: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    # Clear no trae /usr/local: se crean los directorios que usan los
    # envoltorios y las instalaciones desde fuentes.
    sudo mkdir -p /usr/local/bin /usr/local/lib /usr/local/include /usr/local/share
    # Zig 0.15.2: el tarball extrae en zig-x86_64-linux-0.15.2 (no en
    # zig-0.15.2); el sha256 se verifica contra index.json.
    if [ ! -x /opt/zig-x86_64-linux-0.15.2/zig ]; then
        cd /tmp
        curl -fsSL -o zig-index.json https://ziglang.org/download/index.json
        ZIG_URL=$(python3 -c "import json; print(json.load(open('zig-index.json'))['0.15.2']['x86_64-linux']['tarball'])")
        ZIG_SHA=$(python3 -c "import json; print(json.load(open('zig-index.json'))['0.15.2']['x86_64-linux']['shasum'])")
        curl -fsSL -o zig.tar.xz "$ZIG_URL"
        echo "$ZIG_SHA  zig.tar.xz" | sha256sum -c -
        sudo tar -xJf zig.tar.xz -C /opt
        cd /
    fi
    sudo ln -sf /opt/zig-x86_64-linux-0.15.2/zig /usr/local/bin/zig
    # Envoltorios de la toolchain: zig cc con el target x86_64-linux-gnu
    # como gcc/cc; zig ar/ranlib/objcopy como ar/ranlib/; los envoltorios
    # gcc/cc anaden -I/-L de /usr/local porque zig cc no busca esos
    # directorios por defecto (sin ellos -laio no se encuentra).
    # objcopy; y un ld minimo que traduce las invocaciones de libtool
    # (sobre todo `ld -r` y la sonda `ld -v` de AC_PROG_LD) a zig cc.
    # Rutas absolutas: el PATH de reox por SSH no trae /usr/local/bin.
    sudo tee /usr/local/bin/gcc >/dev/null <<'WRAP_EOF'
#!/bin/sh
case " $* " in
  *" -c "*) exec /opt/zig-x86_64-linux-0.15.2/zig cc -target x86_64-linux-gnu -I/usr/local/include -L/usr/local/lib "$@" ;;
  *) exec /opt/zig-x86_64-linux-0.15.2/zig cc -target x86_64-linux-gnu -I/usr/local/include -L/usr/local/lib -lgcc_s "$@" ;;
esac
WRAP_EOF
    sudo tee /usr/local/bin/cc >/dev/null <<'WRAP_EOF'
#!/bin/sh
case " $* " in
  *" -c "*) exec /opt/zig-x86_64-linux-0.15.2/zig cc -target x86_64-linux-gnu -I/usr/local/include -L/usr/local/lib "$@" ;;
  *) exec /opt/zig-x86_64-linux-0.15.2/zig cc -target x86_64-linux-gnu -I/usr/local/include -L/usr/local/lib -lgcc_s "$@" ;;
esac
WRAP_EOF
    sudo tee /usr/local/bin/ar >/dev/null <<'WRAP_EOF'
#!/bin/sh
exec /opt/zig-x86_64-linux-0.15.2/zig ar "$@"
WRAP_EOF
    sudo tee /usr/local/bin/ranlib >/dev/null <<'WRAP_EOF'
#!/bin/sh
exec /opt/zig-x86_64-linux-0.15.2/zig ranlib "$@"
WRAP_EOF
    sudo tee /usr/local/bin/objcopy >/dev/null <<'WRAP_EOF'
#!/bin/sh
exec /opt/zig-x86_64-linux-0.15.2/zig objcopy "$@"
WRAP_EOF
    sudo tee /usr/local/bin/ld >/dev/null <<'WRAP_EOF'
#!/bin/sh
exec /opt/zig-x86_64-linux-0.15.2/zig cc "$@"
WRAP_EOF
    sudo tee /usr/local/bin/strip >/dev/null <<'WRAP_EOF'
#!/bin/sh
# strip via zig objcopy (Clear no trae binutils): objcopy no modifica
# in situ, asi que se escribe a un temporal y se mueve encima. Si
# objcopy falla, el archivo queda sin pelar y no se aborta.
for f in "$@"; do
  case "$f" in
    -*) continue ;;
    *) /opt/zig-x86_64-linux-0.15.2/zig objcopy --strip-all "$f" "$f.strip-tmp" && mv "$f.strip-tmp" "$f" || rm -f "$f.strip-tmp" ;;
  esac
done
exit 0
WRAP_EOF
    sudo chmod 755 /usr/local/bin/gcc /usr/local/bin/cc /usr/local/bin/ar /usr/local/bin/ranlib /usr/local/bin/objcopy /usr/local/bin/ld /usr/local/bin/strip
    # GNU make 4.4.1 desde fuentes: ./configure genera build.cfg y
    # build.sh lo compila sin necesitar un make previo (bootstrap con cc).
    if ! command -v make >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o make-4.4.1.tar.gz https://ftp.gnu.org/gnu/make/make-4.4.1.tar.gz
        rm -rf make-4.4.1
        tar xzf make-4.4.1.tar.gz
        cd make-4.4.1
        ./configure --disable-dependency-tracking --prefix=/usr/local --without-guile >/dev/null
        ./build.sh >/dev/null
        sudo ./make install >/dev/null
        cd /
    fi
    # libaio 0.3.113 desde fuentes (la imagen trae solo la libreria
    # runtime, sin libaio.h; sin cabeceras el configure de fio desactiva
    # el motor libaio). Mismo patron que install_tinycore, pero SOLO
    # estatico: zig cc 0.15.2 no reconoce la extension .os como objeto
    # (el enlace de libaio.so.1.0.2 falla con "Unknown Clang option:
    # '--hash-style=gnu'") y los objetos compartidos de libaio se llaman
    # .os. Con ENABLE_SHARED=0 (opcion del propio Makefile) solo se
    # construye e instala libaio.a + libaio.h; fio y sysbench enlazan
    # -laio en estatico y no necesitan libaio.so.1 en ejecucion.
    if [ ! -f /usr/local/include/libaio.h ]; then
        cd /tmp
        curl -fsSL -o libaio-0.3.113.tar.gz https://ftp.debian.org/debian/pool/main/liba/libaio/libaio_0.3.113.orig.tar.gz
        rm -rf libaio-0.3.113
        tar xzf libaio-0.3.113.tar.gz
        cd libaio-0.3.113
        make -j"$(nproc)" ENABLE_SHARED=0 >/dev/null
        sudo make install prefix=/usr/local ENABLE_SHARED=0 >/dev/null
        cd /
    fi
    # fio 3.43 desde fuentes (no esta en el repo): con libaio y sus
    # cabeceras del paso anterior el configure detecta el motor libaio
    # que usa la suite. Si el fio que hay ya pasa la sonda, no se toca.
    if command -v fio >/dev/null 2>&1; then
        if ! fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1; then
            rm -f /tmp/fio-probe /tmp/fio-probe.json
            cd /tmp
            curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
            rm -rf fio-3.43
            tar xzf fio-3.43.tar.gz
            cd fio-3.43
            ./configure --disable-dependency-tracking --prefix=/usr/local --disable-native >/dev/null
            make -j"$(nproc)" >/dev/null
            sudo make install >/dev/null
            cd /
        else
            rm -f /tmp/fio-probe /tmp/fio-probe.json
        fi
    else
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        rm -rf fio-3.43
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --disable-dependency-tracking --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # 7z 26.06: el tarball oficial trae los binarios estaticos 7zz y
    # 7zzs; se instala el pequeno (7zzs) como 7z.
    if ! command -v 7z >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o 7z2606-linux-x64.tar.xz https://github.com/ip7z/7zip/releases/download/26.06/7z2606-linux-x64.tar.xz
        rm -rf 7z2606
        mkdir 7z2606
        tar -xJf 7z2606-linux-x64.tar.xz -C 7z2606
        if [ -f 7z2606/7zzs ]; then
            sudo install -m 755 7z2606/7zzs /usr/local/bin/7z
        else
            sudo install -m 755 7z2606/7zz /usr/local/bin/7z
        fi
        cd /
    fi
    # Cadena de autotools desde fuentes (la imagen no trae autoconf,
    # automake, libtool ni m4): la necesita el autogen.sh de sysbench.
    # Orden: m4 -> autoconf -> automake -> libtool.
    if ! command -v m4 >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o m4-1.4.20.tar.gz https://ftp.gnu.org/gnu/m4/m4-1.4.20.tar.gz
        rm -rf m4-1.4.20
        tar xzf m4-1.4.20.tar.gz
        cd m4-1.4.20
        ./configure --disable-dependency-tracking --prefix=/usr/local >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    if ! command -v autoconf >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o autoconf-2.72.tar.gz https://ftp.gnu.org/gnu/autoconf/autoconf-2.72.tar.gz
        rm -rf autoconf-2.72
        tar xzf autoconf-2.72.tar.gz
        cd autoconf-2.72
        ./configure --disable-dependency-tracking --prefix=/usr/local >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    if ! command -v automake >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o automake-1.18.1.tar.gz https://ftp.gnu.org/gnu/automake/automake-1.18.1.tar.gz
        rm -rf automake-1.18.1
        tar xzf automake-1.18.1.tar.gz
        cd automake-1.18.1
        ./configure --disable-dependency-tracking --prefix=/usr/local >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    if ! command -v libtoolize >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o libtool-2.5.4.tar.gz https://ftp.gnu.org/gnu/libtool/libtool-2.5.4.tar.gz
        rm -rf libtool-2.5.4
        tar xzf libtool-2.5.4.tar.gz
        cd libtool-2.5.4
        ./configure --disable-dependency-tracking --prefix=/usr/local --disable-shared --disable-ltdl-install >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # pkg.m4 (ver cabecera del bloque sysbench): se descarga a
    # /usr/local/share/aclocal si falta.
    if [ ! -f /usr/local/share/aclocal/pkg.m4 ]; then
        sudo mkdir -p /usr/local/share/aclocal
        curl -fsSL -o /usr/local/share/aclocal/pkg.m4 https://raw.githubusercontent.com/pkgconf/pkgconf/master/pkg.m4
    fi
    # sysbench 1.0.20 desde fuentes (no esta en el repo): el release de
    # GitHub no trae binarios, solo el arbol git, asi que va con
    # autogen.sh (autoconf/automake/libtool del paso anterior). La suite
    # solo usa "sysbench memory": sin mysql ni pgsql. El tarball trae
    # luajit en third_party.
    if ! command -v sysbench >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o sysbench-1.0.20.tar.gz https://github.com/akopytov/sysbench/archive/refs/tags/1.0.20.tar.gz
        rm -rf sysbench-1.0.20
        tar xzf sysbench-1.0.20.tar.gz
        cd sysbench-1.0.20
        ./autogen.sh >/dev/null 2>&1
        ./configure --disable-dependency-tracking --prefix=/usr/local --without-mysql --without-pgsql >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # Las herramientas van a /usr/local/bin pero el PATH de reox por SSH
    # no lo trae: se enlazan a /usr/bin (mismo patron que SliTaz,
    # Chimera, TinyCore y Aerynos).
    for b in gcc cc make 7z fio sysbench ar ranlib ld objcopy strip zig; do
        [ -x "/usr/local/bin/$b" ] && sudo ln -sf "/usr/local/bin/$b" "/usr/bin/$b"
    done
}

# Instala las dependencias en Aerynos con moss.
# Sin parametros. Aerynos (ID=aerynos, ID_LIKE=linux; sucesora de Serpent
# OS, 2026.11): el gestor es moss, y su sintaxis nueva NO es
# `moss install` (devuelve "unrecognized subcommand"): es
# `moss -y pkg add <paquetes>` (verificado 2026-12-07 en el live y en
# la instalada; el -y global evita la confirmacion interactiva, que
# colgaria el driver no interactivo). Paquetes del repo: gcc 16.2.0
# (aporta binary(gcc)), glibc-devel (cabeceras libc), make, binutils,
# p7zip (aporta binary(7z) directo, sin enlace), openssl (aporta
# binary(openssl)), curl, git y python3 (estos dos ultimos ya vienen en
# la GNOME instalada). fio y sysbench NO estan en el repo (verificado
# con moss search 2026-12-07): se compilan desde fuentes, fio 3.43 y
# sysbench 1.0.20, mismo patron que install_porteus/install_slitaz
# (libaio-devel del repo para el motor libaio de fio;
# autoconf/automake/slibtool/pkgconf/m4 para el autogen.sh de sysbench;
# slibtool es el libtool de Aerynos: el paquete `libtool` no existe,
# solo libtool-ltldl). Los binarios compilados van a /usr/local y se
# enlazan a /usr/bin porque el PATH de reox por SSH es solo
# /usr/bin:/bin:/usr/sbin:/sbin (ver cabecera del PATH). Si las
# herramientas ya funcionan (con motor libaio en fio), no se hace nada.
# Usa sudo (no-op como root: el driver corre el script con sudo -S).
install_moss() {
    if echo 'int main(){return 0;}' | gcc -x c - -o /tmp/distrorl-gcc-check 2>/dev/null \
        && make --version >/dev/null 2>&1 \
        && 7z i >/dev/null 2>&1 \
        && sysbench --version >/dev/null 2>&1 \
        && fio --name=probe --rw=read --bs=4k --size=1M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=1 --filename=/tmp/fio-probe --output-format=json --output=/tmp/fio-probe.json >/dev/null 2>&1 \
        && [ -s /tmp/fio-probe.json ]; then
        echo "aerynos: gcc/make/7z/fio/sysbench ya funcionan; sin instalar"
        rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
        return 0
    fi
    rm -f /tmp/fio-probe /tmp/fio-probe.json /tmp/distrorl-gcc-check
    # Toolchain y herramientas del repo.
    sudo moss -y pkg add gcc glibc-devel make binutils p7zip openssl curl autoconf automake slibtool pkgconf m4 libaio-devel
    # El binutils de moss trae /usr/bin/ld.bfd pero NO /usr/bin/ld: gcc
    # enlaza igual (invoca ld.bfd directo), pero el configure de
    # sysbench (AC_PROG_LD) exige `ld` en el PATH y aborta con "no
    # acceptable ld found in $PATH" (1.a corrida 2026-12-07). Se crea
    # el enlace que el resto de distros trae de fabrica.
    if [ ! -x /usr/bin/ld ] && [ -x /usr/bin/ld.bfd ]; then
        sudo ln -sf ld.bfd /usr/bin/ld
    fi
    # fio 3.43 desde fuentes (no esta en el repo): con libaio-devel el
    # configure detecta el motor libaio que usa la suite.
    if ! command -v fio >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o fio-3.43.tar.gz https://brick.kernel.dk/snaps/fio-3.43.tar.gz
        tar xzf fio-3.43.tar.gz
        cd fio-3.43
        ./configure --prefix=/usr/local --disable-native >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # sysbench 1.0.20 desde fuentes (no esta en el repo): autogen.sh
    # necesita autoconf/automake/slibtool (el libtool de Aerynos) y
    # pkgconf como pkg-config; el tarball trae luajit en third_party.
    if ! command -v sysbench >/dev/null 2>&1; then
        cd /tmp
        curl -fsSL -o sysbench-1.0.20.tar.gz https://github.com/akopytov/sysbench/archive/refs/tags/1.0.20.tar.gz
        tar xzf sysbench-1.0.20.tar.gz
        cd sysbench-1.0.20
        ./autogen.sh >/dev/null 2>&1
        ./configure --prefix=/usr/local --without-mysql --without-pgsql >/dev/null
        make -j"$(nproc)" >/dev/null
        sudo make install >/dev/null
        cd /
    fi
    # fio/sysbench se instalan en /usr/local; el PATH de reox por SSH
    # no trae /usr/local/bin, asi que se enlazan a /usr/bin (mismo
    # patron que SliTaz/Chimera/TinyCore).
    [ -x /usr/local/bin/fio ] && sudo ln -sf /usr/local/bin/fio /usr/bin/fio
    [ -x /usr/local/bin/sysbench ] && sudo ln -sf /usr/local/bin/sysbench /usr/bin/sysbench
}

case "$DISTRO_ID" in
    # Puppy Linux (BookwormPup64 10.0.12): ver install_apt_puppy.
    puppy) install_apt_puppy ;;
    # PureOS 11 (Crimson): su os-release trae ID=pureos SIN ID_LIKE, asi que el fallback por ID_LIKE no la detecta; va directa a apt (es Debian 12).
    debian|ubuntu|pureos|peppermint|linuxmint|zorin|elementary|neon) install_apt ;;
    # Tails 7.18 (live amnesico, ID=tails, ID_LIKE=debian): base Debian
    # con apt; install_apt basta (apt va por Tor, lento pero funciona).
    # Lo que install_apt NO hace (se prepara en la sesion live antes):
    # crear el usuario reox/reoxlab, instalar openssh-server y abrir
    # el puerto 22 en el cortafuegos para la red NAT (ver lote8).
    tails) install_apt ;;
    # deepin 25 (Crimson): ID=deepin SIN ID_LIKE (mismo caso que PureOS,
    # verificado 2026-12-06 en HAL); va a install_apt_deepin porque sus
    # repos no traen sysbench (ver la funcion).
    deepin) install_apt_deepin ;;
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
    # pearOS NiceC0re 26.11: de fabrica trae ID=arch SIN ID_LIKE (misma
    # trampa que Porteus/SliTaz); el /etc/os-release del sistema instalado
    # se reescribio a mano a ID=pearos para que el JSON se llame
    # pearos-20261207.json y no choque con el de Arch (ver lote8). Base
    # Arch pura: install_pacman basta (verificado 2026-12-07 en HAL: las
    # 8 herramientas quedaron en /usr/bin a la primera).
    arch|manjaro|pearos) install_pacman ;;
    # SDesk 2025.10.17 quartz: de fabrica trae ID=sdesk SIN ID_LIKE
    # (misma trampa que artix/pearos/deepin; sin caso explicito el
    # fallback por ID_LIKE saldria con «gestor desconocido»). Base
    # Arch pura, pero con el sesgo gcc-libs 15/16 (ver
    # install_pacman_sdesk): 7zip/fio/sysbench van por pacroot.
    sdesk) install_pacman_sdesk ;;
    artix) install_pacman_artix ;;
    # RebornOS 2026.01.22: ID=rebornos, ID_LIKE=arch; sin caso explicito
    # caeria al fallback ID_LIKE -> install_pacman y la transaccion
    # abortaria por el conflicto gcc-libs 15/16 (ver
    # install_pacman_rebornos): 7z y fio quedarian MISSING.
    rebornos) install_pacman_rebornos ;;
    # blendOS 2026.10.01: ID=blendos SIN ID_LIKE (1.a corrida 2026-12-06:
    # sin caso explicito salia "gestor desconocido" y 7 pruebas quedaban
    # missing). Sistema inmutable basado en Arch: pacman directo no puede
    # escribir /usr ni /var/lib/pacman (overlays ro); ver
    # install_pacman_blendos.
    blendos) install_pacman_blendos ;;
    # Endless OS 6.0.13: ID=endless, ID_LIKE="ubuntu debian" (sin el caso
    # explicito caeria al fallback ID_LIKE -> install_apt y el apt-get
    # install directo fallaria porque /usr es de solo lectura en OSTree;
    # ver install_apt_endless).
    endless) install_apt_endless ;;
    # Nitrux 7.0.0: ID=nitrux, ID_LIKE=linux (sin el caso explicito
    # saldria «gestor desconocido»). Inmutable con overlay efimero en
    # tmpfs y apt bloqueado por nx-pkgmgr-policy; ver install_apt_nitrux.
    nitrux) install_apt_nitrux ;;
    # Vanilla OS 3.0: ID=vanilla, ID_LIKE=debian (sin el caso explicito
    # caeria al fallback ID_LIKE -> install_apt y el apt-get con sudo
    # fallaria: no hay sudo, ni apt, ni dpkg en el sistema). Inmutable
    # ABRoot sin root accesible; ver install_apt_vanillaos.
    # Alpine Linux 3.24: ID=alpine SIN ID_LIKE (sin el caso explicito
    # caeria al fallback ID_LIKE -> gestor desconocido y el script
    # saldria con error; ver install_apk).
    alpine) install_apk ;;
    # Gentoo: ID=gentoo SIN ID_LIKE (sin el caso explicito
    # caeria al fallback ID_LIKE -> gestor desconocido y el
    # script saldria con error; ver install_portage).
    gentoo) install_portage ;;
    # NixOS: ID=nixos SIN ID_LIKE (sin el caso explicito
    # caeria al fallback ID_LIKE -> gestor desconocido y el
    # script saldria con error; ver install_nix).
    nixos) install_nix ;;
    # Slackware 15.0: ID=slackware SIN ID_LIKE (sin el caso explicito
    # caeria al fallback ID_LIKE -> gestor desconocido y el script
    # saldria con error; ver install_slackware).
    slackware) install_slackware ;;
    # Porteus 5.01: ID=porteus, ID_LIKE=slackware (el os-release de
    # fabrica trae ID=slackware; el sistema instalado lo lleva
    # reescrito a mano con ID=porteus, como hizo SliTaz, para que el
    # JSON no salga como slackware; ver install_porteus).
    porteus) install_porteus ;;
    # Void Linux: ID=void SIN ID_LIKE (sin el caso explicito
    # caeria al fallback ID_LIKE -> gestor desconocido y el script
    # saldria con error; ver install_xbps).
    void) install_xbps ;;
    # Solus 4.9: ID=solus SIN ID_LIKE (sin el caso explicito
    # caeria al fallback ID_LIKE -> gestor desconocido y el script
    # saldria con error; ver install_eopkg).
    solus) install_eopkg ;;
    # Chimera Linux: ID=chimera SIN ID_LIKE (sin el caso explicito
    # caeria al fallback ID_LIKE -> gestor desconocido y el script
    # saldria con error; ver install_chimera).
    chimera) install_chimera ;;
    # Bazzite: ID=bazzite, ID_LIKE=fedora (sin el caso explicito
    # caeria al fallback ID_LIKE -> install_dnf; dnf no existe en
    # ostree; ver install_bazzite).
    bazzite) install_bazzite ;;
    # HoloISO (SteamOS 1.3): ID=steamos, ID_LIKE=arch (sin el caso
    # explicito caeria al fallback ID_LIKE -> install_pacman y la
    # transaccion abortaria: /usr es de solo lectura y los repos
    # de HoloISO ya no responden; ver install_steamos).
    steamos) install_steamos ;;
    # SliTaz cooking: ID=slitaz SIN ID_LIKE y sin /etc/os-release de
    # fabrica (ver el respaldo de ID arriba y el caso install_slitaz).
    slitaz) install_slitaz ;;
    # Tiny Core Linux 17.1 (CorePlus): ID=tinycore SIN ID_LIKE (sin el
    # caso explicito caeria al fallback ID_LIKE -> gestor desconocido y
    # el script saldria con error; ver install_tinycore).
    tinycore) install_tinycore ;;
    # Aerynos 2026.11: ID=aerynos, ID_LIKE=linux (sin el caso explicito
    # caeria al fallback ID_LIKE -> gestor desconocido y el script
    # saldria con error; ver install_moss).
    aerynos) install_moss ;;
    # Clear Linux 43800 (extra 84): ID=clear-linux-os SIN ID_LIKE
    # (sin el caso explicito caeria al fallback ID_LIKE -> gestor
    # desconocido y el script saldria con error; ver
    # install_clearlinux).
    clear-linux-os) install_clearlinux ;;
    vanilla) install_apt_vanillaos ;;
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
