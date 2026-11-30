# DistroRL - kickstart Fedora 45 Workstation (desde la ISO Everything netinst)
# La ISO Live NO admite kickstart (Anaconda: Kickstart is not supported on
# Live ISO installs). Esta variante usa la ISO Everything netinst
# (Fedora-Everything-netinst-x86_64-45-1.4.iso, sha256 verificado contra el
# CHECKSUM oficial de Fedora) y arranca por OVMF desde el CDROM, con inst.ks
# en la linea del kernel editada en el menu grub: asi Anaconda ve
# /sys/firmware/efi e instala grub EFI nativo. Con direct kernel boot no hay
# EFI y la instalacion caeria a MBR, por eso Fedora no usa kernel-boot.py.
# Credenciales demo de la serie: reox / reoxlab. Disco virtio /dev/vda.
lang en_US.UTF-8
keyboard us
timezone America/Mexico_City --utc
network --bootproto=dhcp --device=link --activate
rootpw --plaintext reoxlab
user --name=reox --password=reoxlab --plaintext --groups=wheel
clearpart --all --initlabel --drives=vda
autopart --type=plain
# Sin linea bootloader: con EFI presente Anaconda instala grub EFI solo.
%packages
@^workstation-product-environment
openssh-server
%end
%post
systemctl enable sshd
%end
reboot
