#!/usr/bin/env bash
# DistroRL — instalacion Manjaro GNOME (desde la ISO live, por consola serie).
# Se ejecuta COMO ROOT dentro del live (usuario manjaro con sudo sin clave en
# el live: "sudo -i" primero). Disco virtio /dev/vda.
# Las VMs DistroRL son UEFI (OVMF): GPT + particion EFI + grub x86_64-efi.
# Credenciales demo: reox / reoxlab.
# Uso: curl http://192.168.122.1:8000/manjaro-install.sh | sudo bash
# Kernel: linux73 (2026-11-30, el repo stable ya no trae linux71 de la ISO;
# linux73 7.3.4-3 es el sucesor 7.x estable mas cercano). Espejos con
# pacman-mirrors --fasttrack porque el espejo por defecto iba a ~100 KiB/s.
# Requiere internet (NAT) para basestrap. Si basestrap no esta en el live,
# instalarlo antes: sudo pacman -Sy --noconfirm manjaro-tools-base
set -euxo pipefail
DISK=/dev/vda
pacman-mirrors --fasttrack 5 || true
pacman -Sy --noconfirm manjaro-tools-base || true
loadkeys us || true
timedatectl set-ntp true
umount -R /mnt 2>/dev/null || true
sgdisk --zap-all "$DISK"
sgdisk -n 1:0:+512M -t 1:ef00 -n 2:0:0 -t 2:8300 "$DISK"
mkfs.fat -F32 "${DISK}1"
mkfs.ext4 -F "${DISK}2"
mount "${DISK}2" /mnt
mkdir -p /mnt/boot
mount "${DISK}1" /mnt/boot
basestrap /mnt base linux73 linux-firmware networkmanager sudo openssh grub efibootmgr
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
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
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
