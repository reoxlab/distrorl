#!/usr/bin/env bash
# DistroRL — instalacion Manjaro GNOME (desde la ISO live, por consola serie).
# Se ejecuta COMO ROOT dentro del live (usuario manjaro con sudo sin clave en
# el live: "sudo -i" primero). Disco virtio /dev/vda (MBR, SeaBIOS).
# Credenciales demo: reox / reoxlab.
# Uso: curl http://192.168.122.1:8000/manjaro-install.sh | sudo bash
# Requiere internet (NAT) para basestrap. Si basestrap no esta en el live,
# instalarlo antes: sudo pacman -Sy --noconfirm manjaro-tools-base
set -euxo pipefail
DISK=/dev/vda
pacman -Sy --noconfirm manjaro-tools-base || true
loadkeys us || true
timedatectl set-ntp true
sfdisk --delete "$DISK" || true
printf 'label: dos\n, , L, *\n' | sfdisk "$DISK"
mkfs.ext4 -F "${DISK}1"
mount "${DISK}1" /mnt
basestrap /mnt base linux71 linux-firmware networkmanager sudo openssh grub
manjaro-chroot /mnt /bin/bash -eux <<'CHROOT'
ln -sf /usr/share/zoneinfo/America/Mexico_City /etc/localtime
hwclock --systohc
sed -i 's/^#en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
echo "KEYMAP=us" > /etc/vconsole.conf
echo "manjaro-26" > /etc/hostname
echo "127.0.0.1 localhost" > /etc/hosts
echo "::1 localhost" >> /etc/hosts
echo "127.0.1.1 manjaro-26.localdomain manjaro-26" >> /etc/hosts
grub-install --target=i386-pc /dev/vda
grub-mkconfig -o /boot/grub/grub.cfg
useradd -m -G wheel -s /bin/bash reox
echo "reox:reoxlab" | chpasswd
echo "root:reoxlab" | chpasswd
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers
systemctl enable NetworkManager sshd
# GNOME (escritorio de la serie; si el tiempo apremia, omitir y dejar consola)
pacman -S --noconfirm gnome gdm || echo "AVISO: GNOME no se instalo; el sistema queda en consola"
systemctl enable gdm || true
CHROOT
umount -R /mnt
echo "MANJARO-INSTALL-OK — reboot"
reboot
