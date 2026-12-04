# Lote 4 — Progreso (Fedora/RHEL, 9 distros)

Coordinador 2026-12-02 ~10:05 CST. Repo HAL /home/rixuko/distrorl, dev 5d93789 (Lote 3 cerrado).
Lote 4: nobara, ultramarine, almalinux, rockylinux, centosstream, openmandriva, mageia, pclinuxos, opensuseleap.
Push vía rsync HAL→Magi + push desde Magi.

## Hechas y commiteadas (9/9)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| nobara 44 | 1142.65 | 6f65d9f | Calamares; os-release correcto (ID=nobara); raíz Btrfs (disco bajo, como openSUSE) |
| ultramarine 44 | 678.02 | 21a2149 | Anaconda web + Taidan; os-release correcto (ID=ultramarine); raíz Btrfs (disco bajo, como nobara); arranque de primer arranque 391,5 s (Taidan bloquea graphical.target) |
| almalinux 10.3 | 1330.21 | b43046e | Anaconda clásico; os-release correcto (ID=almalinux); raíz XFS sobre LVM (disco en el grupo alto, sin lastre Btrfs); nbody 1,75 s, el más rápido de la campaña |
| rockylinux 10.3 | 1385.96 | 136e32f | Anaconda clásico; os-release correcto (ID=rocky); raíz XFS sobre LVM (disco en el grupo alto, sin lastre Btrfs); nbody 1,75 s, como almalinux, entre los más rápidos de la campaña |
| centosstream 10 | 1429.09 | 275b964 | Anaconda clásico; os-release correcto (ID=centos); raíz XFS sobre LVM (disco en el grupo alto, sin lastre Btrfs); nbody 1,75 s, como almalinux/rocky; seq-read 9941 MB/s, el más alto de la campaña |
| openmandriva 6.0 | 1306.62 | 17dcb69 | Calamares; ext4 sin swap; openssl 119,6 MB/s (sin AES-NI, real); boot 1,9 s, el más rápido de la campaña; rand-write 103k IOPS |
| mageia 10 | 1320.11 | 2d1b9d0 | DrakX; ext4 + swap 4 GiB; 7zip se llama 7zip; radio «No» de actualizaciones no responde (instalador abortado); shorewall bloquea SSH (regla SSH añadida) |
| pclinuxos 2026 | 3257.4 | 1cfc6bf | live-installer; sin systemd (SysV) ni apt (DNF5); geomean 12/15, no comparable (sin boot); sqlite 0,158 s, el más lento; openssl 11643 MB/s con AES-NI |
| opensuseleap 16.1 | 1292.76 | 48b6742 | Agama; Btrfs (disco lento, lastre CoW); 7zip 7125/30151 y nbody 2,22 s, los más rápidos; boot kernel 0,403 s; KDE Plasma |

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

- **ultramarine 44** (20261202): MEDIDA 2026-12-02 ~11:16, geomean 678.02 (15/15).
  Instalación Anaconda web (~3 min de copia): idioma Español (México),
  teclado es, destino vda 42,9 GB «Utilizar todo el disco», sin cifrado
  (EFI 629 MB /boot/efi + /boot ext4 2,15 GB + raíz Btrfs 40,2 GB con
  subvolúmenes / y /home). Primer arranque: asistente Taidan (idioma,
  teclado, nombre de equipo Ultramarine/ultramarine, usuario Reox Lab/reox,
  contraseña reoxlab, tweaks, codecs, método de entrada); CachyOS Kernel y
  códecs venían activados por defecto y se desactivaron (toggles OFF
  verificados) para medir el sistema stock. openssh-server ya venía
  instalado (10.2p1-16.fc44), solo se habilitó sshd, ssh OK. Base Fedora 44.
  Kernel 7.3.3-200.fc44.x86_64, gcc 16.2.1, glibc 2.43, python 3.14.10,
  OpenSSL 3.5.9, DE budgie-desktop.
  ISO ultramarine-budgie-44-live-anaconda-x86_64.iso (3.729.817.600 B)
  traída de Skynet por LAN a /home/rixuko/distros/ultramarine/;
  SHA256 2274bf4615d9f22a81a5b3adfdea73af3d04bec7e418de8ca22031840019879f
  verificado en Skynet y en HAL contra el .sha256sum oficial; ISO borrada
  de HAL tras medir (47G libres).
  Medianas: 7zip-1t 5579 MIPS, 7zip-mt 23852 MIPS, build 0,064 s,
  openssl 11613,72 MB/s, nbody 2,8366 s, mem-bw 29203,68 MiB/s, mem-lat
  48,84 ns, seq-read 4923,08 MiB/s (reps 4923/4923/4946), seq-write
  1424,2 MiB/s (reps 1424/3893/227: varianza extrema, caveat Lote 2),
  rand-read 126946,25 IOPS (reps 128944/126946/122956), rand-write
  42687,51 IOPS (reps 42764/42687/41916), sqlite 0,077 s, boot kernel
  0,557 s, userspace 391,521 s, graphical 391,521 s. Host: Package 51 C
  antes, carga antes 0,06/0,24/0,54, máx durante 2,60/1,21/0,88, reposo
  (14 muestras, temp registrada en el JSON).
  Caveats: geomean 678,02, la más baja de las 40 corridas de la campaña, y
  la arrastran SOLO las dos pruebas de arranque de primer arranque
  (userspace y graphical a 391,5 s: puntaje (1/391,5)*100 = 0,26 cada una);
  sin ese efecto el sistema estaría en el grupo alto (7zip y nbody como
  Fedora 45/nobara). El disco Btrfs repite el patrón nobara/openSUSE
  (seq-read 4923 frente a ~8,5-9,3 GB/s en las demás; rand-read 127k
  frente a ~300k; rand-write 42,7k frente a ~60-110k).
  Incidencias: (1) BUG DEL PARSER DE ARRANQUE (suite/tests/t-sys-boot.sh):
  systemd-analyze emitió «6min 31.521s» y el parser leía 31,521 s
  (perdía los minutos) y marcaba graphical como missing; parser corregido
  en este commit (acepta «Xmin Ys» en kernel/userspace y en
  critical-chain) y valores corregidos a 391,521 s a partir del raw
  guardado en el JSON, geomean recalculada (1425,49 -> 678,02);
  (2) en el primer arranque Taidan BLOQUEA graphical.target hasta
  completar el asistente: los 391,5 s incluyen el asistente y el tiempo
  del operador recorriéndolo (huecos de 23-169 s entre pasos en el
  journal); diagnóstico (no es el valor registrado, protocolo n=1):
  segundo arranque userspace 3,398 s, graphical 3,366 s;
  (3) los clics QMP no mueven toggles en Taidan (códecs) ni el botón
  «Sale al escritorio vivo» de Anaconda (ni Tab+Enter en ese botón):
  toggles por teclado (Tab + Espacio), instalador cerrado con Alt+F4;
  los botones «Siguiente» sí responden a clic;
  (4) type-in-guest.py lleva mapa US: tras `localectl set-keymap es` los
  guiones se teclean como apóstrofo y `;` como ñ — el resto del trabajo
  se hizo por SSH;
  (5) Taidan deja el teclado en us aunque Anaconda puso es: corregido con
  localectl set-keymap/set-x11-keymap es;
  (6) el botón «Sale al escritorio vivo» no respondía: Alt+F4, apagado
  ACPI limpio (sin diálogo) y CDROM desprendido con change-media --eject;
  (7) el primer arranque desde disco va directo a Taidan (sin SDDM
  previo); SDDM aparece solo al terminar Taidan.
  Trabajo previo: install-deps.sh añade ultramarine al caso dnf (ID_LIKE
  trae fedora, el fallback ya lo cubría; explícito por seguridad, como
  nobara).

- **almalinux 10.3** (20261202): MEDIDA 2026-12-02 ~11:52, geomean 1330.21 (15/15).
  Instalación Anaconda clásico (~4 min de copia): idioma Español (México),
  teclado Español (latinoamericano), zona America/Mexico_City (auto),
  destino vda 40 GiB «Particionado automático seleccionado» (LVM: EFI 600
  MiB /boot/efi + /boot 2 GiB xfs + raíz 33,4 GiB xfs + swap 4 GiB), sin
  cifrado, Server with GUI; usuario Reox/reox (wheel), root con contraseña
  reoxlab; hostname fijado a almalinux con hostnamectl (el instalador lo
  dejó en localhost). openssh-server ya venía instalado, solo se habilitó
  sshd, ssh OK. Kernel 6.12.0-264.16.1.el10_3.x86_64, gcc 14.4.1, glibc
  2.39, python 3.12.16, OpenSSL 3.5.9, DE gnome.
  ISO AlmaLinux-10.3-x86_64-dvd.iso (10.824.908.800 B) traída de Skynet por
  LAN a /home/rixuko/distros/almalinux/; SHA256
  f74ae9c4a8e7e3e70147534856ea276f71649d16c70b7d3ec80d0905a7b93982
  verificado en Skynet y en HAL contra el CHECKSUM oficial; ISO borrada de
  HAL tras medir (51G libres).
  Medianas: 7zip-1t 5579,5 MIPS, 7zip-mt 23919,5 MIPS, build 0,065 s,
  openssl 11726,38 MB/s, nbody 1,7486 s, mem-bw 29196,61 MiB/s, mem-lat
  42,68 ns, seq-read 8605,04 MiB/s (reps 9225/8325/8605), seq-write
  7585,18 MiB/s (reps 8827/258/7585: varianza extrema, caveat Lote 2),
  rand-read 312821 IOPS, rand-write 34827,16 IOPS, sqlite 0,131 s (reps
  0,801/0,131/0,128: primera rep alta), boot kernel 1,267 s, userspace
  13,819 s, graphical 4,042 s. Host: Package 52 C antes, carga antes
  0,18/0,32/0,46, máx durante 2,69/1,23/0,8, reposo (13 muestras, temp
  registrada en el JSON).
  Caveats: geomean 1330.21, en el grupo medio del lote (nobara 1142,65,
  ultramarine 678,02); el disco XFS sobre LVM NO repite el patrón Btrfs
  de nobara/ultramarine/openSUSE (seq-read 8605 frente a ~8,5-9,3 GB/s en
  las demás; rand-read 313k frente a ~300k). nbody 1,7486 s, el más
  rápido de las 41 corridas de la campaña (las demás están en 2,19-2,85
  s); 7zip y openssl en el grupo Fedora/RHEL (5579/23919 MIPS, 11726
  MB/s, como nobara/ultramarine/Fedora 45).
  Incidencias: (1) BUG DEL PARSER DE ARRANQUE (suite/tests/t-sys-boot.sh):
  los dos bloques python3 -c "..." llevaban comillas dobles en sus
  comentarios (herencia de la corrección de ultramarine) y rompían el
  quoting del shell: el primer bloque moría con IndentationError y el
  segundo dejaba "value": vacío (JSON inválido); las 3 pruebas de
  arranque quedaron missing y la geomean salió 12/15. Parser corregido
  en este commit (comillas quitadas de los comentarios + aviso en la
  cabecera) y verificado contra el texto real (segundo arranque: kernel
  1,271, userspace 17,871, graphical 17,002); valores del PRIMER arranque
  recuperados del raw guardado en /tmp/distrorl-boot.log del guest
  (kernel 1,267, userspace 13,819, graphical 4,042 — la cifra "reached
  after 4.042s in userspace" coincide con el graphical.target @ de
  critical-chain, verificado 17.002 = 17.002 en el segundo arranque),
  geomean recalculada 1330.21 (15/15, verificada independiente);
  (2) 1.ª CORRIDA ABORTADA: install-deps.sh no encontraba p7zip ni
  sysbench en los repos base de RHEL 10 y dnf abortaba TODA la
  transacción (gcc/make/fio/git también MISSING); install-deps.sh ahora
  habilita EPEL para almalinux (install_dnf_almalinux: 7zip 26.06 en vez
  de p7zip, sysbench de EPEL); 2.ª corrida con las 8 herramientas OK;
  (3) los clics QMP NO funcionan en Anaconda clásico (ni en el botón
  Continuar ni en los spokes del hub): todo por teclado; ADEMÁS, varios
  tabs en un solo send-key QMP cuentan como UNA pulsación (las teclas
  van como acorde, no en secuencia): cada Tab es una invocación propia
  de key.sh; el orden de Tab en el hub es por filas (Teclado, Origen,
  Destino, Soporte, Selección, KDUMP, Fecha, Red, Root, Usuario, Salir,
  Comenzar); al volver al hub el foco queda en el spoke visitado;
  (4) en la bienvenida, Tab x2 + Espacio cayó en «Salir» y abrió el
  diálogo de confirmación (se cerró con «No»); Tab x3 + Espacio llegó a
  «Continuar»;
  (5) en el spoke de root, el Espacio que activaba el radio dejó un
  carácter en el campo de contraseña (se limpió con Ctrl+A); al cerrar
  el spoke, un Espacio de más reabrió el spoke desde el hub (el foco
  estaba en Root) y otro Espacio cayó en Confirmar y dejó un espacio
  (contraseñas sin coincidir; reescrito con Ctrl+A + reoxlab);
  (6) el GRUB del DVD trae por defecto «Test this media & install»: se
  eligió «Install AlmaLinux 10.3» (flecha arriba + Enter) para no probar
  el medio de 10,8 GB;
  (7) al terminar la instalación, «Reiniciar sistema» no reinició: la VM
  quedó apagada (probable Salir en vez de Reiniciar por el foco); se
  arrancó con virsh start y llegó a GDM a la primera (CDROM ya
  desprendido con change-media --eject vivo + config);
  (8) GDM no acepta teclear la contraseña sin seleccionar antes el
  usuario (clic en la baldosa Reox); el teclado del live/instalado es
  latam: type-in-guest.py (US) teclea `-` como `'`; type-es.py (mapa
  español) sí produce `-` en latam (verificado: `sudo systemctl enable
  --now sshd`); tras el login, el resto por SSH;
  (9) packagekitd revivió tras el dnf (11:45) y se volvió a matar antes
  de la 2.ª corrida; gnome-software matado también;
  (10) el JSON salió como almalinux-20261202.json (sin -hal):
  renombrado a almalinux-20261202-hal.json (os-release correcto, sin
  corregir distro.id).
  Trabajo previo: hal-define.py ya traía almalinux en LOTES_4 (CDROM en
  SATA); helpers nuevos en /home/rixuko/distros/almalinux/ (shot.sh,
  key.sh, click.sh, type-es.py adaptado de nobara); install-deps.sh
  añade almalinux con EPEL (ver arriba).

- **rockylinux 10.3** (20261202): MEDIDA 2026-12-02 ~12:25, geomean 1385.96 (15/15).
  Instalación Anaconda clásico (~4 min de copia): idioma Español (México),
  teclado latam (según el indicador del instalador), zona America/Mexico_City
  (elegida en el mapa), destino vda 40 GiB «Automática», sin cifrado (LVM:
  raíz /dev/mapper/rl-root 34 GiB XFS, predeterminado de Rocky 10);
  usuario Reox/reox (wheel), root con contraseña reoxlab; ssh OK (la suite
  corrió por SSH). Kernel 6.12.0-264.16.1.el10_3.x86_64, gcc 14.4.1, glibc
  2.39, python 3.12.16, OpenSSL 3.5.9, DE gnome.
  ISO Rocky-10.3-x86_64-dvd1.iso (10.823.598.080 B) en
  /home/rixuko/distros/rockylinux/ (copia idéntica en Skynet); SHA256
  de2e4426cd5177ff9f4760bfa2b5b4dea44f771dfef5daeffde1680d6223e1d0
  verificado en HAL contra el .SHA256 oficial; ISO borrada de HAL tras
  medir (51G libres).
  Medianas: 7zip-1t 5623 MIPS, 7zip-mt 24101,5 MIPS, build 0,065 s,
  openssl 11771,78 MB/s, nbody 1,7498 s, mem-bw 29253,46 MiB/s, mem-lat
  44,2 ns, seq-read 8462,81 MiB/s (reps 8462/9570/8462), seq-write
  8258,06 MiB/s (reps 9142/3482/8258: varianza extrema, caveat Lote 2),
  rand-read 316981,86 IOPS, rand-write 35496,82 IOPS (reps 35496/41943/
  31659), sqlite 0,093 s (reps 0,226/0,091/0,093: primera rep alta),
  boot kernel 1,254 s, userspace 13,354 s, graphical 3,505 s. Host:
  Package 54 C antes, carga antes 0,16/0,46/0,51, máx durante 2,62/1,22/
  0,82, reposo (13 muestras, temp registrada en el JSON).
  Caveats: geomean 1385.96, la más alta del lote hasta ahora (almalinux
  1330.21, nobara 1142,65, ultramarine 678,02); el disco XFS sobre LVM NO
  repite el patrón Btrfs de nobara/ultramarine/openSUSE (seq-read 8462
  frente a ~8,5-9,3 GB/s en las demás; rand-read 317k frente a ~300k).
  nbody 1,7498 s, como almalinux 1,7486 s (ambas RHEL 10, las más rápidas
  de las 42 corridas de la campaña; las demás están en 2,19-2,85 s);
  7zip y openssl en el grupo Fedora/RHEL (5623/24101 MIPS, 11771 MB/s,
  como nobara/ultramarine/Fedora 45).
  Incidencias: (1) el JSON salió como rocky-20261202.json (sin -hal):
  renombrado a rocky-20261202-hal.json; distro.id traía «rocky» y se
  corrigió a «rockylinux» (convención del lote: el id es el nombre de la
  VM); faltaba host.temp_package_c_before y se añadió 54 (temperatura
  registrada en la medición); geomean sin cambios (1385.96, 15/15);
  (2) a diferencia de almalinux, aquí SÍ funcionaron los clics QMP en
  Anaconda (Continuar, mapa de México); el resto por teclado (Tab) en
  hub, destino, root y usuario (la secuencia de capturas muestra Tab xN
  + Espacio en cada spoke); (3) el reinicio tras la instalación funcionó
  a la primera (a diferencia de almalinux, que quedó apagada): arranque,
  GDM y escritorio GNOME 12:18-12:20; la bienvenida de Rocky 10.3 se
  omitió.
  Trabajo previo: hal-define.py ya traía rockylinux en LOTES_4 (CDROM en
  SATA); helpers nuevos en /home/rixuko/distros/rockylinux/ (shot.sh,
  key.sh, click.sh, type-es.py adaptado de nobara); install-deps.sh
  añade rocky al caso EPEL (ver arriba).

- **centosstream 10** (20261203): MEDIDA 2026-12-03 ~16:40, geomean 1429.09 (15/15).
  Instalación Anaconda clásico (~4 min de copia): idioma Español (México),
  teclado latam (según el indicador del instalador), zona America/Mexico_City
  (auto), destino vda 40 GiB «Automática», sin cifrado (LVM: raíz
  /dev/mapper/cs-root 34 GiB XFS, predeterminado de CentOS Stream 10);
  usuario Reox/reox (wheel), root con contraseña reoxlab; hostname fijado a
  centosstream con hostnamectl (el instalador lo dejó en
  localhost.localdomain). openssh-server 9.9p1-34.el10 ya venía instalado,
  solo se habilitó sshd, ssh OK. Kernel 6.12.0-284.el10.x86_64, gcc 14.4.1,
  glibc 2.39, python 3.12.16, OpenSSL 3.5.9, DE gnome.
  ISO CentOS-Stream-10-20261124.0-x86_64-dvd1.iso (10.950.148.096 B) traída
  de Skynet por LAN a /home/rixuko/distros/centosstream/; SHA256
  17cec1c482bafca469dba52ab1d5df5bc48be30c3798de83606deab70c06237e
  verificado en Skynet y en HAL contra el .SHA256SUM oficial; ISO borrada
  de HAL tras medir (48G libres).
  Medianas: 7zip-1t 5613 MIPS, 7zip-mt 24819,5 MIPS, build 0,065 s,
  openssl 11786,55 MB/s, nbody 1,7513 s, mem-bw 29226,28 MiB/s, mem-lat
  42,3 ns, seq-read 9941,75 MiB/s (reps 10138/9941/4675: varianza alta),
  seq-write 8325,2 MiB/s (reps 9846/169/8325: varianza extrema, caveat
  Lote 2), rand-read 314321,34 IOPS, rand-write 45119,45 IOPS, sqlite
  0,14 s (reps 0,416/0,131/0,14: primera rep alta), boot kernel 0,844 s,
  userspace 13,737 s, graphical 3,403 s. Host: Package 48 C antes, carga
  antes 0,39/0,35/0,37, máx durante 2,73/1,16/0,71, reposo (13 muestras,
  temp registrada en el JSON).
  Caveats: geomean 1429.09, la más alta del lote hasta ahora (rocky
  1385.96, almalinux 1330.21, nobara 1142,65, ultramarine 678,02); el disco
  XFS sobre LVM NO repite el patrón Btrfs de nobara/ultramarine/openSUSE
  (seq-read 9941, el más alto de las 43 corridas de la campaña; rand-read
  314k frente a ~300k). nbody 1,7513 s, como almalinux 1,7486 s y rocky
  1,7498 s (las tres RHEL 10, las más rápidas de la campaña; las demás
  están en 2,19-2,85 s); 7zip y openssl en el grupo Fedora/RHEL
  (5613/24819 MIPS, 11786 MB/s, como nobara/ultramarine/Fedora 45).
  Incidencias: (1) el JSON salió como centos-20261203.json (sin -hal):
  renombrado a centos-20261203-hal.json; distro.id traía «centos» y se
  corrigió a «centosstream» (convención del lote: el id es el nombre de
  la VM); faltaba host.temp_package_c_before y se añadió 48 (la que
  reportó el driver al arrancar: «Host frio: Package id 0 a 48 C»);
  geomean sin cambios (1429.09, 15/15); (2) los clics QMP NO seleccionan
  radios en Anaconda (como almalinux/nobara): el radio «Activar la cuenta
  de root» se seleccionó por teclado (Tab + flecha abajo + Espacio); el
  Espacio dejó un carácter en el campo de contraseña (limpiado con Ctrl+A,
  como almalinux); (3) el clic en «Creación de usuario» no abrió el spoke
  (dos intentos): se abrió por teclado (Tab desde Root + Espacio);
  (4) el clic en «Comenzar la instalación» tampoco arrancó la instalación:
  por teclado (Tab x2 + Espacio); (5) «Reiniciar sistema» apagó la VM en
  vez de reiniciar (como almalinux): CDROM desprendido con change-media
  --eject --config y virsh start; llegó a GDM a la primera; (6) la
  contraseña contiene el nombre de usuario («reoxlab» contiene «reox»):
  Anaconda exigió pulsar Hecho dos veces en el spoke de usuario;
  (7) el GRUB del DVD trae por defecto «Test this media & install»: se
  eligió «Install CentOS Stream 10» (flecha arriba + Enter) para no
  probar el medio de 10,2 GB; (8) packagekitd y gnome-software matados
  por SSH antes de la corrida (como almalinux).
  Trabajo previo: hal-define.py ya traía centosstream en LOTES_4 (CDROM
  en SATA); helpers nuevos en /home/rixuko/distros/centosstream/ (shot.sh,
  key.sh, click.sh, type-es.py adaptado de rockylinux); install-deps.sh
  añade centos al caso EPEL (aplicado ANTES de medir, lección de
  almalinux: corrida única con las 8 herramientas OK).

- **openmandriva 6.0** (20261203): MEDIDA 2026-12-03 ~17:25 (re-medición;
  primera corrida ~17:10 descartada, ver incidencias), geomean 1306.62 (15/15).
  Instalación Calamares (~2,5 min de copia): idioma español de México
  (México), teclado Spanish (Latin American)/Default, zona America/Mexico
  City, destino vda 40 GiB «Borrar disco» (GPT: Sistema EFI 300 MiB FAT32
  + raíz openmandriva 39,71 GiB ext4, sin swap, sin cifrado); usuario
  Reox/reox, «misma contraseña para la cuenta de administrador» (reoxlab),
  hostname openmandriva (puesto en el instalador). Kernel
  6.14.2-desktop-3omv2590, gcc 14.2.1, glibc 2.41, python 3.11.11, OpenSSL
  3.5.0, DE Plasma 6 (X11).
  ISO openmandriva-6.0-plasma6-x11.x86_64.iso (3.227.226.112 B) traída de
  Skynet por LAN a /home/rixuko/distros/openmandriva/; SHA256
  05acf723de074768512af81a8280a79ecfa8b0979a611700d8fb3cd3f7a1388c
  verificado en HAL contra el hash oficial; ISO borrada de HAL tras medir
  (32G libres; el qcow2 de trabajo ocupa ~13G y se recrea por distro).
  Medianas: 7zip-1t 5281,5 MIPS, 7zip-mt 21713,5 MIPS, build 0,068 s,
  openssl 119,6 MB/s, nbody 2,2525 s, mem-bw 19733,43 MiB/s, mem-lat
  41,3 ns, seq-read 8462,81 MiB/s (reps 8462/9394/7937), seq-write 4145,75
  MiB/s (reps 4015/4145/4196), rand-read 301314,94 IOPS, rand-write
  103125,1 IOPS (reps 103125/59932/103328), sqlite 0,082 s, boot kernel
  0,288 s, userspace 1,899 s, graphical 1,883 s. Host: Package 54 C antes,
  carga antes 0,33/0,74/0,69, máx durante 4,21/2,04/1,2, nota «carga
  moderada del host durante la corrida» (13 muestras, temp registrada en
  el JSON).
  Caveats: openssl 119,6 MB/s es REAL (no artefacto del test): el OpenSSL
  3.5.0 de OpenMandriva viene sin optimizaciones de ensamblador — su
  libcrypto NO tiene símbolos aesni (nm -D = 0; el build es Clang/LLVM +
  Polly, «CPUINFO: N/A») — así que AES-256-GCM corre en software puro,
  ~100x más lento que el resto de la campaña (~11800 MB/s). Boot userspace
  1,899 s y gráfico 1,883 s: el arranque más rápido de la campaña (los
  demás 13-17 s userspace); verificado en dos boots (1,463 s y 1,899 s).
  mem-bw 19733 MiB/s, ~32 % por debajo del grupo RHEL/Fedora (~29200);
  reproducido en spot check (19668). rand-write 103125 IOPS, ~2,5-3x el
  resto (35-45k); seq-write 4145 MB/s, la más baja del lote (los demás
  8200+), estable en la re-medición. 7zip en el grupo bajo (5281/21713,
  como nobara). nbody 2,2525 s, en el grupo no-RHEL (2,19-2,85 s).
  sqlite 0,082 s, el más rápido del lote. Disco ext4 sobre GPT (sin
  lastre Btrfs).
  Incidencias: (1) PRIMERA corrida inválida (geomean 2993,57 con 12/15):
  el gcc de OpenMandriva NO trae las cabeceras de la libc (stdio.h
  ausente) — nbody y latmem no compilaron (missing) y cpu-build quedó
  invalid; se añadió glibc-devel a install_dnf (en Fedora/RHEL es no-op,
  ya es dependencia de gcc) y se re-midió completa; la primera corrida
  queda descartada (JSON sobrescrito, nunca commiteado); (2) env.desktop
  salió «failsafe» en la re-medición porque la suite corrió sin sesión
  gráfica activa (la VM estaba en SDDM, sin login): corregido a «plasma»
  (el DE instalado, verificado: SDDM «Sesión de escritorio: Plasma
  (X11)»); faltaba también host.temp_package_c_before y se añadió 54 (la
  que reportó el driver al arrancar); geomean sin cambios por estos dos
  arreglos (1306,62, 15/15); (3) la IP del guest es 192.168.122.201
  (domifaddr + ARP + SSH coinciden; el .255 que se leyó en una captura
  era el broadcast de la red, no la IP del guest); (4) clics QMP en
  Calamares: el desplegable de idioma NO se abre con clic (hubo que usar
  type-ahead «espa» + flechas; la lista solo trae 3 variantes de español:
  España, Argentina, México); el botón Siguiente no respondía a clics ni
  a Espacio hasta medir su posición real por análisis de imagen (la
  pantalla es 1280x800, no 1024x768: las coordenadas de click.sh llevan
  factor x0,8 / y0,96); el clic en la flecha de Región cambió la región
  a Antarctica (Troll) — se corrigió con flecha arriba a America y
  type-ahead «mexico» a Mexico City; (5) «Reiniciar ahora» apagó la VM en
  vez de reiniciar (como almalinux/centos): CDROM desprendido con
  change-media --eject --config y virsh start; SDDM a la primera;
  (6) packagekitd/Discover no estaban corriendo (pkill sin efecto antes
  de cada corrida); (7) el instalador trae por defecto «No swap» y ext4;
  el live arranca en OM Welcome y hay que cerrar la ventana para ver el
  escritorio; el GRUB del live no muestra menú (arranca directo al live).
  Trabajo previo: hal-define.py ya traía openmandriva en LOTES_4;
  helpers en /home/rixuko/distros/openmandriva/ (shot.sh, key.sh,
  click.sh, ctrlkey.sh del 2026-11-26 + type-es.py y altkey.sh creados en
  esta sesión); install-deps.sh añade openmandriva al caso dnf y
  glibc-devel (ambos aplicados ANTES de la re-medición).

- **mageia 10** (20261203): MEDIDA 2026-12-03 ~18:23 (re-medición; primera
  corrida ~18:03 descartada, ver incidencias), geomean 1320.11 (15/15).
  Instalación DrakX (~4 min de copia): idioma Español (el único «Español»
  de la lista; la región quedó en España — es_ES), teclado Latinoamericano,
  zona America/Mexico_City (árbol por continente, type-ahead «mexico»),
  reloj RTC en UTC (opción por defecto), particionado «Usar el espacio
  libre» (GPT: EFI 299 MiB vfat /boot/EFI + raíz vda2 35,7 GiB ext4 + swap
  4 GiB), escritorio Plasma (por defecto), monitor PlugnPlay, usuario
  Reox/reox (wheel marcado en «Avanzado» para sudo), root con contraseña
  reoxlab, hostname mageia (fijado con hostnamectl; el instalador lo dejó
  en localhost), servicios 27 activados de 111. Kernel
  6.18.35-desktop-1.mga10, gcc 15.2.0, glibc 2.42, python 3.13.17, OpenSSL
  3.5.9, DE Plasma 6 (Wayland por defecto en SDDM).
  ISO Mageia-10-x86_64.iso (5.697.957.888 B) traída de Skynet por LAN a
  /home/rixuko/distros/mageia/; SHA256
  ba494179b78f4e703ba7cf7d3e177e891b225126d3d1e36158322c57dd730881
  verificado en HAL contra el SHA256SUMS oficial (el archivo lista además
  un SHA512 e02d5930… para el mismo nombre); ISO borrada de HAL tras medir
  (36G libres).
  Medianas (re-medición): 7zip-1t 5562,5 MIPS, 7zip-mt 23903,0 MIPS, build
  0,074 s, openssl 11346,9 MB/s, nbody 2,8356 s, mem-bw 29008,97 MiB/s,
  mem-lat 51,12 ns, seq-read 8827,59 MiB/s, seq-write 6965,99 MiB/s (reps
  7211/6965/441), rand-read 277694,92 IOPS, rand-write 72959,64 IOPS (reps
  87498/66686/72959), sqlite 0,079 s, boot kernel 1,232 s, userspace 9,155
  s, graphical 8,853 s. Host: Package 43 C antes, carga antes 0,19/0,17/
  0,28, máx durante 2,59/1,14/0,67, reposo (13 muestras, temp registrada
  en el JSON).
  Caveats: nbody 2,8356 s y mem-lat 51,12 ns, los más lentos de la campaña
  (el grupo no-RHEL está en 2,19-2,85 s y 41-44 ns); build 0,074 s,
  también el más lento (los demás 0,065-0,068 s); rand-write 72959 IOPS,
  ~2x el resto (35-45k) con varianza alta; seq-write con varianza extrema
  en ambas corridas (primera: mediana 540 con reps 540/3210/178;
  re-medición: mediana 6965 con reps 7211/6965/441) — una rep por corrida
  cae a ~200-450 MB/s sin explicación; 7zip 5562/23903 y openssl 11346 en
  el grupo normal; mem-bw 29008 en el grupo ~29200; sqlite 0,079 s entre
  los más rápidos; boot 9,155/8,853 s en el rango normal (11-17 s
  userspace). Disco ext4 sobre GPT con swap 4 GiB (sin lastre Btrfs).
  openssl 3.5.9 y glibc 2.42: el install-deps actualizó openssl 3.5.6 →
  3.5.9 y glibc 2.42-9 → 2.42-10 desde el repo de actualizaciones (el
  instalador configuró los repos en línea); la versión medida es la
  actualizada, no la del DVD — desviación menor del estado «tal como viene
  del ISO», anotada aquí.
  Incidencias: (1) PRIMERA corrida inválida (geomean 735,34 con 13/15):
  en Mageia 10 el paquete se llama 7zip (p7zip no existe); dnf5 instala
  el resto y deja 7z ausente sin abortar la transacción; se instaló 7zip
  26.02-1 (de updates; el DVD trae 25.01-2) y se añadió a install_dnf un
  fallback («si 7z sigue ausente, instalar 7zip», no-op en las demás);
  se re-midió completa; la primera corrida queda descartada (JSON
  sobrescrito, nunca commiteado); (2) el radio «No» de «¿Desea instalar
  las actualizaciones?» NO responde a ningún método (clic corto/largo,
  doble clic, etiqueta, flechas, Tab, Espacio, Alt+N) — DrakX quedó
  atascado en ese paso con «Sí» preseleccionado; instalar las
  actualizaciones habría cambiado el sistema del estado del DVD (kernel,
  openssl…), así que se ABORTÓ el instalador (virsh destroy) tras la
  copia de paquetes y la configuración del cargador (el resumen ya
  mostraba grub2-graphic en ESP); el sistema arrancó a SDDM a la primera
  (17:51) y quedó íntegro: sin actualizaciones instaladas, solo los repos
  en línea configurados; (3) openssh-server NO viene instalado en el
  perfil Plasma: se instaló con dnf (10.0p1-4.1.mga10, de updates) y se
  habilitó sshd; (4) shorewall (cortafuegos por defecto de Mageia)
  bloquea SSH y ping (INPUT DROP): «shorewall stop» deja una política
  DROP mínima (solo ESTABLISHED+lo); la solución fue abrir el puerto en
  el cortafuegos con la regla SSH(ACCEPT) net fw en
  /etc/shorewall/rules.drakx + shorewall restart (persistente, verificado
  tras reinicio: SSH OK sin tocar la GUI); (5) «reboot» apaga la VM en
  vez de reiniciar (como almalinux/centos/openmandriva): virsh start tras
  cada apagado; (6) el instalador pone la región en España (es_ES)
  aunque la zona sea America/Mexico_City: el «Español» de DrakX es es_ES,
  sin variante mexicana; (7) el campo «Nombre de conexión» se
  autorrellena con el nombre: al teclear «reox» quedó «reoxreox» y hubo
  que limpiarlo con Ctrl+A (como el espacio en la contraseña de
  Anaconda); (8) la contraseña contiene el nombre de usuario («reoxlab»
  contiene «reox»): DrakX muestra un escudo rojo de advertencia pero la
  acepta; (9) en KRunner, Enter NO lanza Konsole (como en OpenMandriva):
  hay que clicar la fila; (10) type-es.py NO tiene mapa para `$`, `*` ni
  `|` (además del ya conocido): el `$a` de sed llegó vacío y los pipes
  se omiten — para ediciones con `$` o pipes, usar SSH desde HAL;
  (11) la IP del guest es 192.168.122.142 (domifaddr + ARP + SSH
  coinciden; el .255 de las capturas es el broadcast); (12)
  packagekitd/Discover/mgaapplet: no estaban corriendo (pkill sin efecto
  antes de cada corrida); (13) el botón Siguiente de DrakX a veces
  necesita clic largo (~1 s) — los cortos fallan en el particionado y en
  «Anterior»; (14) la barra lateral de DrakX no es navegación clicable;
  (15) el reloj del live/instalador: RTC en UTC, local = UTC-6 (17:33
  local = 23:33 UTC); SDDM muestra la hora correcta de Ciudad de México.
  Trabajo previo: hal-define.py ya traía mageia en LOTES_4; helpers en
  /home/rixuko/distros/mageia/ (shot.sh, key.sh, click.sh, ctrlkey.sh,
  type-es.py, altkey.sh adaptados de openmandriva); install-deps.sh añade
  mageia al caso dnf + fallback 7zip (ambos aplicados ANTES de la
  re-medición).

- **pclinuxos 2026** (20261203): MEDIDA 2026-12-03 ~19:27, geomean 3257.4 (12/15).
  Instalación live-installer (~3 min, 100 %): idioma MX/es, teclado Spanish
  (Latin American), zona America/Mexico_City (clic en el mapa), tipo
  automática en /dev/vda (42 GB, sin swap ni /home separados), hostname
  pclinuxos, root y usuario Reox/reox; contraseña reoxlab1 (el instalador
  exige mínimo 8 caracteres; luego se cambió la de reox a reoxlab, la del
  driver, con passwd; root quedó en reoxlab1). Kernel 6.18.64-pclos1,
  gcc 16.2.0, glibc 2.44, python 3.13.18, OpenSSL 3.5.9, p7zip 17.05
  (RPM 17.06), fio 3.25, sysbench 1.0.20, DE Plasma 6.7.
  ISO pclinuxos64-kde-2026.11.iso (4.309.647.360 B) traída de Skynet por LAN
  a /home/rixuko/distros/pclinuxos/; SHA256
  8844514243f1923dd4f03a4e8bff89f52c4c0998aa4bd910eb0b836a91a85dbb
  verificado en HAL; ISO borrada de HAL tras medir (34G libres). El ISO
  quedó montado en /mnt/pclinuxos-iso (loop, ro) para el arranque live;
  desmontado tras medir; vmlinuz/initrd.gz del bypass borrados tras medir.
  Medianas: 7zip-1t 4943,0 MIPS, 7zip-mt 20495,0 MIPS, build 0,069 s,
  openssl 11643,23 MB/s, nbody 2,8396 s, mem-bw 29300,9 MiB/s, mem-lat
  50,22 ns, seq-read 9225,22 MiB/s, seq-write 3908,4 MiB/s (reps
  3953/373/3908), rand-read 302706,7 IOPS, rand-write 58816,24 IOPS (reps
  88412/48644/58816), sqlite 0,158 s (reps 1,586/0,158/0,152). Boot:
  ausente (3/3 missing, sin systemd-analyze). Host: Package 49 C antes,
  carga antes 0,96/0,93/0,53, máx durante 2,7/1,55/0,88, reposo
  (13 muestras, temp registrada en el JSON).
  Geomean 3257.4 (12/15): NO comparable con las demás (n=15) — los 3 boot
  (puntajes bajos, menos-es-mejor invertido con (1/x)*100) arrastran la
  geomean hacia abajo en las demás; en base 12 sin boot: centos 3774,27,
  rocky 3754,66, mageia 3692,97, almalinux 3622,90, pclinuxos 3257,40,
  openmandriva 2490,28. PCLinuxOS queda por debajo del grupo RHEL/Mageia
  y por encima de OpenMandriva. Verificado recalculando la geomean desde
  las medianas (3257.4 exacto) y la de mageia/openmandriva (1320.11 y
  1306.62 exactos): la fórmula se aplica bien; la diferencia es solo el
  n=12 vs n=15.
  Caveats: sqlite 0,158 s, ~2x más lento que el resto (0,079-0,082 s) y
  el más lento de la campaña; seq-write y rand-write con varianza alta
  (una rep por prueba cae mucho: seq-write 373 MB/s, rand-write 48644
  IOPS); 7zip-1t/mt los más bajos del lote (4943/20495 vs 5562/23903 de
  mageia); openssl 11643 MB/s CON AES-NI (a diferencia de OpenMandriva,
  119,6 sin ensamblador); mem-bw 29300,9 y mem-lat 50,22 en el grupo
  normal; nbody 2,8396 s en el grupo 2,83-2,85; disco raíz /dev/root 39G
  11G 26G 30% /.
  Incidencias: (1) PRIMERA corrida inválida (fio y sysbench MISSING, sin
  geomean): el driver ejecuta install-deps.sh con sudo -S (ya como root)
  y el script volvía a llamar a sudo; en PCLinuxOS root NO está en
  sudoers («root is not in the sudoers file») y el dnf falló; se añadió
  a install-deps.sh un no-op de sudo cuando EUID=0 (válido para todas
  las distros) y se re-midió completa; la primera corrida queda
  descartada (JSON nunca commiteado); (2) el instalador exige
  contraseñas de mínimo 8 caracteres: se usó reoxlab1 para root y
  usuario; luego se cambió la de reox a reoxlab (la del driver); (3) el
  GRUB UEFI del live no responde al teclado QMP ni a clics absolutos:
  bypass por kernel directo (vmlinuz + initrd.gz del ISO, cmdline
  livecd=livecd root=/dev/rd/3 vga=788 keyb=us quiet splash=verbose);
  (4) el diálogo inicial del live (finish-install, Perl) no responde a
  clics QMP (absolutos ni relativos), Enter, Tab ni Espacio: se cerró
  con xdotool desde la consola del guest (tty2); sin gestor de ventanas
  en esa sesión, los clics QMP no llegan; xdotool (XTest) sí funciona;
  (5) la sesión Plasma live no arrancó kwin ni plasmashell (pantalla
  negra tras cerrar el diálogo): el instalador se lanzó desde consola
  (live-installer, Python); (6) PCLinuxOS NO usa systemd (SysV, sin
  systemctl) ni apt/synaptic/urpmi (solo rpm 6.1.0, sin /etc/apt/): el
  gestor es DNF5 (dnf/dnf5/microdnf) con repos Main, KDE 6, MATE y
  XFce4; install-deps.sh añade pclinuxos al caso dnf (mismos paquetes
  RPM que Fedora; p7zip existe y provee 7z); (7) openssh-server NO viene
  instalado: se instaló con dnf (9.8p1-2pclos2024) y se arrancó con
  service sshd start (chkconfig sshd on); (8) reox sin sudo sin
  contraseña: se añadió /etc/sudoers.d/reox (NOPASSWD: ALL, visudo OK);
  (9) el cambio de VT por QMP no funciona en el instalado (la pantalla
  se queda en el registro de arranque de tty8): usar chvt 7 (la sesión X
  está en vt7; el greeter SDDM usa vt8); (10) SDDM en vt8, tty1 consola
  de texto; (11) «Reiniciar» apaga la VM (como las demás): virsh start
  tras el apagado; (12) type-es.py NO tiene mapa para «|» (además de
  «$», «*», «+» ya conocidos): el pipe se omite — para comandos con
  pipes, usar SSH desde HAL; (13) el instalador autorrellena el usuario
  desde el nombre («reoxreox», corregido con triple clic, como en
  Mageia); (14) la IP del guest es 192.168.122.114.
  Trabajo previo: hal-define.py ya traía pclinuxos en LOTES_4; helpers en
  /home/rixuko/distros/pclinuxos/ (shot.sh, key.sh, click.sh, ctrlkey.sh,
  type-es.py, altkey.sh adaptados de openmandriva/mageia); install-deps.sh
  añade pclinuxos al caso dnf + no-op sudo como root (ambos aplicados
  ANTES de la re-medición).

- **opensuseleap 16.1** (20261203): MEDIDA 2026-12-03 ~20:04, geomean 1292.76 (15/15).
  Instalación Agama (~10 min, 4932 paquetes, 6.22 GiB): modo Leap 16.1
  Standard, licencia aceptada, idioma Spanish (Mexico), teclado Spanish
  (Latin American), zona Americas/Mexico City, escritorio KDE Applications
  and Plasma Desktop (+ Office Software y Multimedia auto-seleccionados),
  usuario Reox/reox con contraseña reoxlab, root deshabilitado, hostname
  Static opensuseleap, NTP Default, disco vda 40 GiB (Btrfs con
  subvolúmenes openSUSE). Kernel 6.12.0-160100.8-default, gcc 15.3.0,
  glibc 2.40, python 3.13.13, OpenSSL 3.5.0, p7zip 26.02, fio 3.38,
  sysbench 1.0.20, DE Plasma (X11 en SDDM).
  ISO Leap-16.1-offline-installer-x86_64.install.iso (4.516.216.832 B)
  traída de Skynet por LAN a /home/rixuko/distros/opensuseleap/; SHA512
  c95738ba232a36eb31dfdf3e5f663beb672232410894ab04b1bfe0c7a803a622868a90fe631fc6c89418eca9ad181979b8817a52fdec3c203a9a5b7b997ba051
  verificado en HAL; ISO borrada de HAL tras medir (48G libres).
  Medianas: 7zip-1t 7125,0 MIPS, 7zip-mt 30151,0 MIPS, build 0,076 s,
  openssl 11403,94 MB/s, nbody 2,2214 s, mem-bw 29215,43 MiB/s, mem-lat
  43,35 ns, seq-read 5475,94 MiB/s, seq-write 1257,98 MiB/s (reps
  1257/262/1292), rand-read 156503,88 IOPS, rand-write 17897,45 IOPS,
  sqlite 0,082 s, boot kernel 0,403 s, userspace 3,483 s, graphical
  3,483 s. Host: Package 49 C antes, carga antes 0,29/0,6/0,66, máx
  durante 2,41/1,2/0,91, reposo (14 muestras, temp registrada en el JSON).
  Caveats: 7zip-1t/mt los más altos de la campaña (7125/30151); nbody
  2,2214 s el más rápido del lote; build 0,076 s el más lento del lote;
  disco el más lento de la campaña (seq-read 5475, seq-write 1257,
  rand-read 156k, rand-write 17,9k) — raíz Btrfs con subvolúmenes
  (/.snapshots, /var, /home, /opt, /srv, /root, /usr/local, /boot/grub2),
  lastre CoW como nobara/ultramarine; boot kernel 0,403 s el más rápido
  de la campaña, userspace 3,483 s (initrd 6,655 s, el grueso; total
  10,542 s); userspace y graphical idénticos (3,483 s, graphical.target
  alcanzado al terminar userspace, según el raw de systemd-analyze);
  openssl 11403 con AES-NI; mem-bw 29215 y mem-lat 43,35 en el grupo
  normal; sqlite 0,082 normal.
  Incidencias: (1) openssh-server SÍ viene instalado (10.3p1) pero sshd
  no está habilitado: «systemctl enable --now sshd» (con sudo, que pide
  contraseña; el driver usa «echo reoxlab | sudo -S»); el cortafuegos
  (firewalld) permite SSH sin tocarlo; (2) reox sin sudo sin contraseña
  (sudo pide contraseña; no se añadió NOPASSWD, el driver no lo
  necesita); (3) el enlace «Software» del resumen no responde a clics
  en el borde izquierdo del texto (ni a clic largo ni doble clic): hay
  que clicar el centro exacto del texto (medido por píxeles: x445-543,
  y303-316); el botón «Select a desktop» también exige puntería (su
  rectángulo real es y378-417, no y368); lección: medir el rectángulo
  por píxeles antes de clicar botones de Agama; (4) «Software» y
  «Language and region» NO están en el orden de tabulación (Tab los
  salta; Shift+Tab desde Install now va a Authentication y luego a
  Storage); «Language and region» y «Authentication» sí responden al
  ratón; (5) Agama avisa «The password is shorter than 8 characters»
  con reoxlab (7) pero NO bloquea: aceptó la contraseña; (6) el
  hostname por defecto es Transient «agama»: se fijó a Static
  «opensuseleap»; (7) «Reboot» apaga la VM (como las demás): virsh
  start tras el apagado; CDROM expulsado antes de arrancar; (8)
  type-es.py no tiene mapa para «^» ni «|» (además de «$», «*», «+»):
  los omite — para comandos con pipes o regex con «^», usar SSH desde
  HAL (o «cat /etc/os-release» sin grep); (9) el «pkill -f
  DiscoverNotifier» por SSH se mata a sí mismo (el patrón casa con la
  línea del propio ssh): la sesión muere con 255; verificar después
  con un SSH nuevo; (10) DiscoverNotifie (notificador de
  actualizaciones) corría en el guest: se mató antes de medir (junto a
  packagekitd); (11) la IP del guest es 192.168.122.193; (12) en
  KRunner, clicar la fila (Enter no lanza, como en OpenMandriva/
  Mageia); (13) SDDM muestra «Sesión de escritorio: Plasma (X11)».
  Trabajo previo: hal-define.py ya traía opensuseleap en LOTES_4 (ISO y
  CDROM SATA); helpers en /home/rixuko/distros/opensuseleap/ (shot.sh,
  key.sh, click.sh, ctrlkey.sh, type-es.py, altkey.sh adaptados de
  openmandriva); install-deps.sh NO necesitó cambios (el caso
  «opensuse*» ya cubre ID=opensuse-leap; zypper instaló 50 paquetes
  incl. fio 3.38).

## Lote 4 cerrado (9/9)

- Lote 4 cerrado 2026-12-03 ~20:07: 9/9 medidas y commiteadas.
  Geomean: nobara 1142.65, ultramarine 678.02, almalinux 1330.21,
  rockylinux 1385.96, centosstream 1429.09, openmandriva 1306.62,
  mageia 1320.11, pclinuxos 3257.4 (12/15, no comparable con n=15;
  en base 12 sin boot: 3257.4, por debajo de centos 3774,27 y por
  encima de openmandriva 2490,28), opensuseleap 1292.76.
  Campaña: 47/82 (38 antes del Lote 4 + 9 del lote; la tabla agregada
  trae 47 corridas).
