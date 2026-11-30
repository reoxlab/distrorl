#!/usr/bin/env bash
# DistroRL — instalacion Arch Linux (desde la ISO live, por consola serie).
# Se ejecuta COMO ROOT dentro del live (ttyS0). Disco virtio /dev/vda (MBR,
# la VM es SeaBIOS). Credenciales demo: reox / reoxlab.
# Uso: curl http://192.168.122.1:8000/arch-install.sh | bash
# (o copiar el script al live y ejecutarlo). Requiere internet (NAT).
set -euxo pipefail
DISK=/dev/vda
loadkeys us || true
timedatectl set-ntp true
# --- particionado MBR: una particion ext4 bootable ---
sfdisk --delete "$DISK" || true
printf 'label: dos\n, , L, *\n' | sfdisk "$DISK"
mkfs.ext4 -F "${DISK}1"
mount "${DISK}1" /mnt
# --- base ---
pacstrap -K /mnt base linux linux-firmware networkmanager sudo openssh grub
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt /bin/bash -eux <<'CHROOT'
ln -sf /usr/share/zoneinfo/America/Mexico_City /etc/localtime
hwclock --systohc
sed -i 's/^#en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
echo "KEYMAP=us" > /etc/vconsole.conf
echo "arch-linux" > /etc/hostname
echo "127.0.0.1 localhost" > /etc/hosts
echo "::1 localhost" >> /etc/hosts
echo "127.0.1.1 arch-linux.localdomain arch-linux" >> /etc/hosts
grub-install --target=i386-pc /dev/vda
grub-mkconfig -o /boot/grub/grub.cfg
useradd -m -G wheel -s /bin/bash reox
echo "reox:reoxlab" | chpasswd
echo "root:reoxlab" | chpasswd
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers
systemctl enable NetworkManager sshd
CHROOT
umount -R /mnt
echo "ARCH-INSTALL-OK — reboot"
reboot
