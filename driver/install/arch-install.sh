#!/usr/bin/env bash
# DistroRL — instalacion Arch Linux (desde la ISO live, por consola serie).
# Se ejecuta COMO ROOT dentro del live (ttyS0). Disco virtio /dev/vda.
# Las VMs DistroRL son UEFI (OVMF): GPT + particion EFI + grub x86_64-efi.
# Credenciales demo: reox / reoxlab.
# Uso: curl http://192.168.122.1:8000/arch-install.sh | bash
# (o copiar el script al live y ejecutarlo). Requiere internet (NAT).
set -euxo pipefail
DISK=/dev/vda
loadkeys us || true
timedatectl set-ntp true
# --- particionado GPT: 512M EFI + resto raiz ---
sgdisk --zap-all "$DISK"
sgdisk -n 1:0:+512M -t 1:ef00 -n 2:0:0 -t 2:8300 "$DISK"
mkfs.fat -F32 "${DISK}1"
mkfs.ext4 -F "${DISK}2"
mount "${DISK}2" /mnt
mkdir -p /mnt/boot
mount "${DISK}1" /mnt/boot
# --- base ---
pacstrap -K /mnt base linux linux-firmware networkmanager sudo openssh grub efibootmgr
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
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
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
