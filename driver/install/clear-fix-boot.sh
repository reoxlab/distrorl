#!/bin/bash
# clear-fix-boot.sh
# Segunda parte de la instalacion manual de Clear Linux 43800: corrige lo
# que fallo en clear-manual-install.sh (el directorio /etc/sudoers.d no
# existe en la imagen live, y clr-boot-manager necesita efivarfs montado
# para inicializar el arranque UEFI) y deja el arranque listo.
set -u
export LC_ALL=C

# log: imprime un mensaje con prefijo para seguir el progreso.
# Parametros: el texto a imprimir. No devuelve nada.
log() { echo "== $*"; }

T=/mnt/target

# asegurar_montajes: vuelve a montar el disco destino y los sistemas
# virtuales que necesita el chroot (dev, proc, sys y efivarfs para que
# clr-boot-manager pueda leer/escribir las variables UEFI).
# No devuelve nada.
asegurar_montajes() {
  mkdir -p "$T"
  mountpoint -q "$T" || mount /dev/vda3 "$T"
  mkdir -p "$T/boot"
  mountpoint -q "$T/boot" || mount /dev/vda1 "$T/boot"
  mount --bind /dev "$T/dev" 2>/dev/null || true
  mount --bind /dev/pts "$T/dev/pts" 2>/dev/null || true
  mount -t proc proc "$T/proc" 2>/dev/null || true
  mount -t sysfs sysfs "$T/sys" 2>/dev/null || true
  if [ -d "$T/sys/firmware/efi/efivars" ]; then
    mount -t efivarfs efivarfs "$T/sys/firmware/efi/efivars" 2>/dev/null || true
    log "efivarfs montado"
  else
    log "AVISO: no hay /sys/firmware/efi/efivars (arranque no UEFI?)"
  fi
}

# corregir_sudo: crea /etc/sudoers.d (ausente en la imagen live) con la
# regla NOPASSWD para reox, y comprueba que el usuario quedo bien creado
# (reox ya esta en wheel y wheelnopw, que dan sudo sin contrasena).
# No devuelve nada; sale con error si reox no existe en el destino.
corregir_sudo() {
  mkdir -p "$T/etc/sudoers.d"
  printf 'reox ALL=(ALL) NOPASSWD: ALL\n' > "$T/etc/sudoers.d/reox"
  chmod 440 "$T/etc/sudoers.d/reox"
  grep -q '^reox:' "$T/etc/passwd" || { echo "ERROR: reox no existe en el destino" >&2; return 1; }
  grep '^reox:' "$T/etc/passwd"
  grep -E '^(wheel|wheelnopw):' "$T/etc/group"
  log "sudo corregido"
}

# activar_servicios: dentro del chroot, con /proc y /sys ya montados,
# desactiva la autoactualizacion de swupd y habilita sshd.
# No devuelve nada.
activar_servicios() {
  chroot "$T" swupd autoupdate --disable
  chroot "$T" systemctl disable swupd-update.timer swupd-update.service 2>/dev/null || true
  chroot "$T" systemctl enable sshd
  log "servicios listos (sshd on, autoupdate off)"
}

# instalar_arranque: genera el initrd y deja systemd-boot en la ESP con
# clr-boot-manager, y verifica que la entrada tenga root=PARTUUID.
# No devuelve nada; sale con error si no queda entrada de arranque.
instalar_arranque() {
  chroot "$T" clr-boot-manager update
  echo "--- entradas generadas ---"
  ls "$T/boot/loader/entries/"
  cat "$T/boot/loader/entries/"*.conf
  grep -q "root=PARTUUID=" "$T/boot/loader/entries/"*.conf || {
    echo "ERROR: la entrada no trae root=PARTUUID" >&2; return 1; }
  log "arranque listo"
}

main() {
  asegurar_montajes || exit 1
  corregir_sudo || exit 1
  activar_servicios || exit 1
  instalar_arranque || exit 1
  sync
  log "ARRANQUE LISTO. Apagar la VM, quitar el CDROM y arrancar del disco."
}
main "$@"
