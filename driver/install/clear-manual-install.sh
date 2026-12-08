#!/bin/bash
# instalacion-manual-clear.sh
# Instala Clear Linux 43800 en /dev/vda copiando el rootfs de la imagen live
# (squashfs) al disco ya particionado, y deja el arranque con systemd-boot
# via clr-boot-manager. Se usa porque el CDN de swupd esta muerto (el DNS
# de cdn.download.clearlinux.org ni resuelve) y clr-installer falla en
# "swupd os-install" con exit 4: no hay forma de descargar los manifests.
# El resultado equivale a la instalacion por defecto con los bundles que
# trae la imagen live (desktop, git, openssh-server, python3-basic, etc.).
set -u
export LC_ALL=C
# Todo lo que imprime el script queda tambien en /root/manual-install.log
# para poder revisarlo despues aunque el terminal haya hecho scroll.
exec > >(tee /root/manual-install.log) 2>&1

# log: imprime un mensaje con prefijo para seguir el progreso.
# Parametros: el texto a imprimir. No devuelve nada.
log() { echo "== $*"; }

# buscar_iso: localiza rootfs.img (squashfs) dentro del medio live.
# Monta el CDROM en /mnt/iso si aun no esta montado. Devuelve la ruta
# en la variable global ROOTFS; sale con error si no la encuentra.
buscar_iso() {
  local cand
  for cand in /dev/sda /dev/sr0 /dev/cdrom; do
    if [ -b "$cand" ]; then
      mkdir -p /mnt/iso
      mountpoint -q /mnt/iso || mount -o ro "$cand" /mnt/iso 2>/dev/null
      if [ -f /mnt/iso/images/rootfs.img ]; then
        ROOTFS=/mnt/iso/images/rootfs.img
        log "rootfs.img en $ROOTFS"
        return 0
      fi
      ROOTFS=$(find /mnt/iso -name rootfs.img -print -quit 2>/dev/null)
      if [ -n "$ROOTFS" ]; then
        log "rootfs.img en $ROOTFS"
        return 0
      fi
    fi
  done
  echo "ERROR: no se encontro rootfs.img en el CDROM" >&2
  return 1
}

# preparar_discos: verifica el particionado que dejo el instalador fallido
# (vda1 vfat /boot, vda2 swap, vda3 ext4 /) y formatea lo que falte.
# Monta vda3 en /mnt/target y vda1 en /mnt/target/boot.
# No devuelve nada; sale con error si el disco no esta particionado.
preparar_discos() {
  [ -b /dev/vda3 ] || { echo "ERROR: /dev/vda3 no existe" >&2; return 1; }
  if ! blkid -s TYPE -o value /dev/vda3 >/dev/null 2>&1; then
    log "formateando vda3 ext4"
    mkfs.ext4 -q -L clear-root /dev/vda3
  fi
  if ! blkid -s TYPE -o value /dev/vda1 >/dev/null 2>&1; then
    log "formateando vda1 vfat"
    mkfs.vfat -n CLEAR-BOOT /dev/vda1
  fi
  if ! blkid -s TYPE -o value /dev/vda2 >/dev/null 2>&1; then
    log "formateando vda2 swap"
    mkswap -L clear-swap /dev/vda2
  fi
  mkdir -p /mnt/target
  mountpoint -q /mnt/target || mount /dev/vda3 /mnt/target
  mkdir -p /mnt/target/boot
  mountpoint -q /mnt/target/boot || mount /dev/vda1 /mnt/target/boot
  log "discos montados en /mnt/target"
}

# copiar_rootfs: vuelca el squashfs live en el disco destino.
# Parametros: ninguno (usa $ROOTFS). No devuelve nada.
copiar_rootfs() {
  log "copiando rootfs (unos minutos)..."
  unsquashfs -f -d /mnt/target "$ROOTFS"
  log "copia terminada"
}

# configurar_sistema: deja el sistema instalado como lo dejaria el
# instalador: hostname, fstab por PARTUUID, zona horaria, usuario reox
# (uid 1000, sudo sin contrasena) en lugar del usuario live clrlinux,
# autoupdate desactivado y sshd habilitado. No devuelve nada.
configurar_sistema() {
  local t=/mnt/target
  local pu_root pu_boot pu_swap
  pu_root=$(blkid -s PARTUUID -o value /dev/vda3)
  pu_boot=$(blkid -s PARTUUID -o value /dev/vda1)
  pu_swap=$(blkid -s PARTUUID -o value /dev/vda2)
  echo clearlinux > "$t/etc/hostname"
  rm -f "$t/etc/machine-id"
  printf 'PARTUUID=%s / ext4 defaults 0 1\nPARTUUID=%s /boot vfat defaults 0 2\nPARTUUID=%s none swap defaults 0 0\n' \
    "$pu_root" "$pu_boot" "$pu_swap" > "$t/etc/fstab"
  ln -sf /usr/share/zoneinfo/America/Mexico_City "$t/etc/localtime"
  [ -f "$t/etc/locale.conf" ] || printf 'LANG=en_US.UTF-8\n' > "$t/etc/locale.conf"
  chroot "$t" userdel -r clrlinux 2>/dev/null || true
  chroot "$t" useradd -m -u 1000 -G wheel,wheelnopw -s /bin/bash -c "Reox" reox
  if chroot "$t" command -v chpasswd >/dev/null 2>&1; then
    echo 'reox:reoxlab' | chroot "$t" chpasswd
  else
    # chpasswd ausente: hash sha512 con openssl y usermod.
    chroot "$t" usermod -p "$(openssl passwd -6 -salt reoxlab reoxlab)" reox
  fi
  printf 'reox ALL=(ALL) NOPASSWD: ALL\n' > "$t/etc/sudoers.d/reox"
  chmod 440 "$t/etc/sudoers.d/reox"
  chroot "$t" swupd autoupdate --disable 2>/dev/null || true
  chroot "$t" systemctl disable swupd-update.timer swupd-update.service 2>/dev/null || true
  chroot "$t" systemctl enable sshd
  log "sistema configurado (reox/reoxlab, sshd on, autoupdate off)"
}

# instalar_arranque: genera el initrd con dracut y deja systemd-boot en la
# ESP con clr-boot-manager, y verifica que la entrada tenga root=PARTUUID.
# No devuelve nada; sale con error si no queda entrada de arranque.
instalar_arranque() {
  local t=/mnt/target
  mount --bind /dev "$t/dev"
  mount --bind /dev/pts "$t/dev/pts"
  mount -t proc proc "$t/proc"
  mount -t sysfs sysfs "$t/sys"
  chroot "$t" clr-boot-manager update
  echo "--- entradas generadas ---"
  ls "$t/boot/loader/entries/"
  cat "$t/boot/loader/entries/"*.conf
  grep -q "root=PARTUUID=" "$t/boot/loader/entries/"*.conf || {
    echo "ERROR: la entrada no trae root=PARTUUID" >&2; return 1; }
  log "arranque listo"
}

main() {
  buscar_iso || exit 1
  preparar_discos || exit 1
  copiar_rootfs || exit 1
  configurar_sistema || exit 1
  instalar_arranque || exit 1
  sync
  log "INSTALACION MANUAL COMPLETA. Apagar la VM y arrancar del disco."
}
main "$@"
