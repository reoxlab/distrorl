# Lote 4 — Progreso (Fedora/RHEL, 9 distros)

Coordinador 2026-12-02 ~10:05 CST. Repo HAL /home/rixuko/distrorl, dev 5d93789 (Lote 3 cerrado).
Lote 4: nobara, ultramarine, almalinux, rockylinux, centosstream, openmandriva, mageia, pclinuxos, opensuseleap.
Push vía rsync HAL→Magi + push desde Magi.

## Hechas y commiteadas (1/9)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| nobara 44 | 1142.65 | (este commit) | Calamares; os-release correcto (ID=nobara); raíz Btrfs (disco bajo, como openSUSE) |

## En curso

- **nobara 44** (20261202): MEDIDA 2026-12-02 ~10:46, geomean 1142.65 (15/15).
  Instalación Calamares (~10 min de copia): idioma es, zona America/Mexico_City
  (auto-detectada, sin clic en el mapa), teclado Spanish/Default,
  Borrar disco /dev/vda (GPT: EFI 600 MiB FAT32 + Boot 2,00 GiB ext4 +
  Nobara Linux 28,61 GiB Btrfs + swap 8,80 GiB), usuario Reox/reox,
  hostname nobara, contraseña reoxlab (con «Reuse user password as root
  password»); openssh-server ya venía instalado (10.2p1-14.fc44), solo se
  habilitó sshd, ssh OK. Base Fedora 44. Kernel 7.2.10-200.nobara.fc44.x86_64,
  gcc 16.2.1, glibc 2.43, python 3.14.7, OpenSSL 3.5.9, DE plasma.
  ISO Nobara-44-Official-2026-10-13.iso (7.629.307.904 B) traída de Skynet
  por LAN a /home/rixuko/distros/nobara/; sin checksum oficial publicado:
  md5 4ca16a0a9ffb15cd48039b7ac57c20f3 verificado en ambos lados
  (rsync --checksum).
  Medianas: 7zip-1t 5504,5 MIPS, 7zip-mt 23969 MIPS, build 0,065 s,
  openssl 11574,57 MB/s, nbody 2,849 s, mem-bw 29147,97 MiB/s, mem-lat 44,77 ns,
  seq-read 4830,19 MiB/s (reps 5535/3644/4830), seq-write 1570,55 MiB/s
  (reps 1570/370/1638: varianza extrema, caveat Lote 2),
  rand-read 121419,18 IOPS, rand-write 11297,36 IOPS
  (reps 11297/9369/13426), sqlite 0,078 s, boot kernel 0,534 s,
  userspace 4,26 s, graphical 4,26 s. Host: Package 52 C antes,
  carga antes 0,27/0,48/0,97, máx durante 2,77/1,26/1,18, reposo
  (16 muestras, temp registrada en el JSON).
  Caveats: geomean 1142.65, 2.ª más baja de las 39 corridas de la campaña
  (solo popos 1134,56 por debajo); la arrastra el disco Btrfs (seq-read
  4830 frente a ~8,5-9,3 GB/s en las demás; rand-read 121k frente a ~300k;
  rand-write 11k frente a ~60-110k): mismo patrón que openSUSE (btrfs),
  diferencia sistemática, no contaminación. 7zip y nbody en el grupo bajo
  del lote (como Fedora 45: 5568/23628 MIPS, nbody 2,837 s). userspace
  4,26 s frente a ~2 s en las demás (posible carga de primer arranque
  Plasma durante la medición; no se re-midió, protocolo: 3 reps mediana,
  n=1 en arranque).
  Incidencias: (1) los clics QMP NO seleccionan radios ni casillas en este
  instalador (ni con +29 px de compensación, lección peppermint): se avanza
  por teclado (Tab + Espacio); los combos sí responden a clic + flecha
  abajo (el de FS cicla ext4 con LVM -> xfs con LVM -> btrfs);
  (2) las casillas «Update installed packages» e «Install media codec
  packages» venían marcadas: desmarcadas por teclado (Mayús+Tab x4 +
  Espacio y Tab + Espacio), sin actualizaciones durante la instalación;
  (3) el predeterminado ext4 con LVM no cabe en 40 GiB (aviso «This disk
  is too small for LVM with automatic rollback and the selected swap»):
  cambiado a Btrfs; (4) el campo Computer Name auto-rellena «nobara-pc»:
  hubo que borrarlo (Ctrl+A) y reescribir «nobara»;
  (5) type-es.py no tiene mapa para el pipe: el primer intento de instalar openssh-server con echo + sudo -S se tecleó
  sin el pipe (quedó un echo sin efecto); reintentado con sudo interactivo; (6) diálogo de actualización obligatoria de
  primer arranque («We have detected this is a new Nobara installation...
  perform a system update»): rechazado (No); (7) el primer start tras
  desprender el CDROM se apagó a los ~6 s (SIGTERM de libvirtd en el log,
  causa sin establecer); el segundo arranque llegó al greeter (SDDM) a la
  primera; (8) el apagado ACPI abre el diálogo de sesión del live (hay que
  elegir Shut Down); virsh shutdown solo no apaga; (9) al terminar la
  instalación la pantalla se apagó («Display output is not active»):
  Enter la despertó y mostró el Finish «All done».
  Trabajo previo: hal-define.py añade LOTES_4 con las 9 del lote
  (ISOs verificadas en Skynet el 2026-12-02; solo nobara transferida a HAL,
  el resto lo trae cada trabajador por LAN a /home/rixuko/distros/<distro>/);
  install-deps.sh añade nobara al caso dnf (ID_LIKE trae rhel/centos/fedora,
  el fallback ya lo cubría; explícito por seguridad).
