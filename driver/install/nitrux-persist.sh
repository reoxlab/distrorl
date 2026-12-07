#!/usr/bin/env bash
# persist-nitrux.sh: hace persistente la preparacion de Nitrux 7.0.0.
# El overlay de Nitrux usa un tmpfs como upperdir: todo lo escrito en /
# (incluidos /etc, /usr/local y la contrasena) se pierde al reiniciar.
# El lowerdir (/media/root-ro, /dev/vda2, XFS) SI es persistente, asi que
# aqui se copian ahi los ficheros que instalo prep-nitrux.sh: binarios en
# /usr/local, sshd_config y claves de host, servicio OpenRC + runlevel,
# usuario sshd, contrasena reoxlab y la MAC fija. Ejecutar como root
# DESPUES de prep-nitrux.sh, en la misma sesion (sin reiniciar antes).
set -u
RO="/media/root-ro"
# Hash sha512crypt de la contrasena demo «reoxlab» (generado con
# openssl passwd -6 reoxlab; es la credencial demo de la campana).
HASH_REOXLAB='$6$RK4lV5Po9aF5hv31$Q1vfxH.dfhwUOeWGjwTqRmEgrl/pIgJYNcSbveP3PQf.7LEff/1TeuVsFnoHJHDomZZEpfVtDajWwK59fLQlL1'

# Remonta el lowerdir en lectura-escritura para poder escribir en el.
# Parametros: ninguno. Sale con error si el remonte falla.
mount -o remount,rw "$RO" || { echo "ERROR: no se pudo remontar $RO rw" >&2; exit 1; }
echo "lowerdir remontado rw"

# Copia los binarios y libs de /usr/local (sshd, fio, sysbench, libs).
cp -a /usr/local/. "$RO/usr/local/"
echo "copiado /usr/local al lowerdir"

# Copia la configuracion y las claves de host de SSH.
mkdir -p "$RO/etc/ssh"
cp -a /etc/ssh/. "$RO/etc/ssh/"
chmod 600 "$RO"/etc/ssh/ssh_host_*_key 2>/dev/null || true
echo "copiado /etc/ssh al lowerdir"

# Copia el servicio OpenRC y lo registra en el runlevel default.
cp -a /etc/init.d/sshd "$RO/etc/init.d/sshd"
chmod 755 "$RO/etc/init.d/sshd"
mkdir -p "$RO/etc/runlevels/default"
ln -sfn /etc/init.d/sshd "$RO/etc/runlevels/default/sshd"
echo "servicio sshd copiado y registrado en default"

# Copia la entrada del cargador para /usr/local/lib/x86_64-linux-gnu.
mkdir -p "$RO/etc/ld.so.conf.d"
cp -a /etc/ld.so.conf.d/distrorl-nitrux.conf "$RO/etc/ld.so.conf.d/" 2>/dev/null || \
    echo "/usr/local/lib/x86_64-linux-gnu" > "$RO/etc/ld.so.conf.d/distrorl-nitrux.conf"
echo "ld.so.conf copiado"

# Enlaces canonicos (rutas compiladas en sshd) dentro del lowerdir.
ln -sfn /usr/local/lib/openssh "$RO/usr/lib/openssh"
ln -sfn /usr/local/sbin/sshd "$RO/usr/sbin/sshd"
ln -sfn /usr/local/bin/ssh-keygen "$RO/usr/bin/ssh-keygen"
echo "enlaces sshd creados en el lowerdir"

# Usuario y grupo sshd (separacion de privilegios) en passwd/group del lowerdir.
grep -q '^sshd:' "$RO/etc/passwd" || grep '^sshd:' /etc/passwd >> "$RO/etc/passwd"
grep -q '^sshd:' "$RO/etc/group" || grep '^sshd:' /etc/group >> "$RO/etc/group"
echo "usuario/grupo sshd en el lowerdir"

# Pone la contrasena demo reoxlab al usuario reox en el shadow del lowerdir.
# Parametros: ninguno (usa HASH_REOXLAB). Solo toca el campo 2 de reox.
python3 - "$RO/etc/shadow" "$HASH_REOXLAB" <<'PY'
import sys
ruta, hash_nuevo = sys.argv[1], sys.argv[2]
lineas = open(ruta).read().splitlines()
salida = []
tocado = False
for linea in lineas:
    campos = linea.split(':')
    if campos[0] == 'reox':
        campos[1] = hash_nuevo
        tocado = True
    salida.append(':'.join(campos))
assert tocado, 'usuario reox no encontrado en shadow'
open(ruta, 'w').write('\n'.join(salida) + '\n')
print('shadow del lowerdir: contrasena de reox actualizada')
PY

# MAC fija: NetworkManager aleatoriza la MAC ethernet en cada arranque
# (04-wifi_rand_mac.conf: ethernet.cloned-mac-address=random) y eso rompe
# virsh domifaddr (el lease queda con otra MAC y el driver no halla la IP).
# Este fichero 99-... se lee despues y gana: usa la MAC del hardware (la
# del XML de libvirt), asi el lease y domifaddr coinciden siempre.
cat > "$RO/etc/NetworkManager/conf.d/99-distrorl-fixed-mac.conf" <<'EOF'
# DistroRL: MAC ethernet fija (la del hardware/XML) para que el lease DHCP
# coincida con virsh domifaddr. Sin esto Nitrux aleatoriza la MAC en cada
# arranque y el driver no encuentra la IP del guest.
[connection-mac-randomization]
ethernet.cloned-mac-address=preserve
EOF
echo "MAC fija configurada en el lowerdir"

# Regenera la cache del cargador DENTRO del lowerdir (con -r), para que
# incluya las libs nuevas de /usr/local/lib/x86_64-linux-gnu.
ldconfig -r "$RO"
if ldconfig -r "$RO" -p 2>/dev/null | grep -qE 'libwtmpdb|libluajit'; then
    echo "ld.so.cache del lowerdir: libs nuevas presentes"
else
    echo "AVISO: ld.so.cache del lowerdir sin las libs nuevas" >&2
fi

# Verificacion rapida de lo copiado (sin mostrar el hash completo).
ls "$RO/usr/local/bin/fio" "$RO/usr/local/bin/sysbench" "$RO/usr/local/sbin/sshd" \
   "$RO/etc/init.d/sshd" "$RO/etc/runlevels/default/sshd" \
   "$RO/etc/NetworkManager/conf.d/99-distrorl-fixed-mac.conf" || exit 1
grep '^reox:' "$RO/etc/shadow" | cut -d: -f1,2 | cut -c1-20
grep '^sshd:' "$RO/etc/passwd" "$RO/etc/group"

# Vuelve a dejar el lowerdir en solo lectura.
mount -o remount,ro "$RO" || { echo "ERROR: no se pudo remontar $RO ro" >&2; exit 1; }
echo "lowerdir remontado ro"
echo "PERSIST-OK"
