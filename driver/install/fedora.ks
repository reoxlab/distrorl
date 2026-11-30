# DistroRL — kickstart Fedora 45 Workstation (desde la ISO Live)
# Servir por HTTP desde Magi y arrancar con:
#   inst.ks=http://192.168.122.1:8000/fedora.ks inst.stage2=hd:LABEL=Fedora-WS-Live-45-1-4
# Credenciales demo de la serie: reox / reoxlab. Disco virtio /dev/vda.
lang en_US.UTF-8
keyboard us
timezone America/Mexico_City --utc
network --bootproto=dhcp --device=link --activate
rootpw --plaintext reoxlab
user --name=reox --password=reoxlab --plaintext --groups=wheel
bootloader --location=mbr --boot-drive=vda
clearpart --all --initlabel --drives=vda
autopart --type=plain
# %packages vacio: desde la ISO Live, Anaconda instala el contenido de la
# imagen viva tal cual (equivalente a liveinst). openssh-server se instala
# despues por dnf si no viene en la imagen (ver %post).
%packages
%end
%post
systemctl enable sshd 2>/dev/null || dnf install -y openssh-server && systemctl enable sshd
%end
reboot
