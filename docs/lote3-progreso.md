# Lote 3 — Progreso (derivadas Debian/Ubuntu, 10 distros)

Coordinador 2026-12-01 ~12:24 CST. Repo HAL /home/rixuko/distrorl, dev 04eaa89 (Lote 2 cerrado).
Lote 3: emmabuntus, peppermint, primtux, voyager, linuxmint, popos, zorinos, elementaryos, kdeneon, tuxedos.
Push vía rsync HAL→Magi + push desde Magi. WP 1489 (emmabuntus) NO tocar.

## Hechas y commiteadas (10/10)

| Distro | Geomean | Commit | Notas |
|---|---|---|---|
| emmabuntus DE 6 | 1616.24 | 92b5df7 | Calamares; os-release dice Debian 13 (corregido a emmabuntus en el JSON) |
| peppermint | 1473.09 | 0777945 | Calamares; os-release correcto (PeppermintOS Debian, ID=peppermint) |
| primtux 9 | 1467.76 | 4cd02cc | Ubiquity; os-release dice linuxmint (corregido a primtux en el JSON); grub reparado a mano |
| voyager 26.04.1 | 1311.69 | f48214f | Subiquity; os-release dice ubuntu (corregido a voyager en el JSON) |
| linuxmint 22.3 | 1538.08 | e509067 | Ubiquity; os-release correcto (ID=linuxmint); grub reparado a mano |
| popos 24.04 | 1134.56 | ebcde08 | Instalador COSMIC; os-release ID=pop (corregido a popos en el JSON); fecha de la suite 20261202 por reloj UTC (corregida a 20261201) |
| zorinos 18.1 | 1266.98 | 1734e3a | Ubiquity; os-release ID=zorin correcto (renombrado a zorinos en el JSON); fecha 20261201 correcta |
| elementaryos 8.1 | 1473.36 | 170ba29 | Instalador propio; os-release ID=elementary (renombrado a elementaryos en el JSON); setup sin zona horaria (UTC->CST); LVM sin cifrado |
| kdeneon User Edition | 1195.54 | 48b7b01 | Calamares; os-release ID=neon correcto (renombrado a kdeneon en el JSON); pilotado por xdotool vía SSH (sesión live Wayland) |
| tuxedos 24.04.5 LTS | 1521.53 | 68b1816 | Calamares (tux-install.sh); os-release ID=tuxedo correcto (renombrado a tuxedos en el JSON); 1.er intento falló rsync 24 (apt en el live); 2.º intento con live en silencio OK |

## En curso

- **emmabuntus DE 6** (WP 1489): MEDIDA 2026-12-01 ~13:28, geomean 1616.24 (15/15).
  Instalación Calamares (~2 min): idioma es, zona America/Mexico_City, teclado Spanish/Predeterminado,
  Borrar disco /dev/vda (GPT: EFI 300 MiB FAT32 + ext4 35,73 GiB + swap 3,97 GiB), usuario Reox/reox,
  hostname emmabuntus, contraseña reoxlab1 cambiada a reoxlab; openssh-server instalado, ssh activo.
  Medianas: 7zip-1t 7112,5 MIPS, 7zip-mt 29638 MIPS, build 0,065 s, openssl 11354,75 MB/s,
  nbody 2,2545 s, mem-bw 29245 MiB/s, mem-lat 45,2 ns, seq-read 9061,95 MiB/s,
  seq-write 6095,24 MiB/s (reps 2178/7529/6095: alta varianza, lección Lote 2),
  rand-read 310965 IOPS, rand-write 78721 IOPS, sqlite 0,086 s, boot kernel 2,645 s,
  userspace 2,164 s, graphical 2,164 s. Host: Package 53 °C, carga 0,07-0,33, reposo.
  Incidencias: (1) el diálogo de bienvenida de Emmabuntüs y la app «Bienvenida» roban el foco
  y bloquean los clics en Calamares: se cierran/matan por PID antes de instalar;
  (2) Alt+S apaga el invitado limpiamente (2 veces, 12:39 y 13:00 UTC): NUNCA usar Alt+letra;
  (3) el reboot de Calamares falla (systemctl I/O error tras desmontar) y `virsh reboot` no
  responde: hace falta `virsh reset` + `virsh start`;
  (4) el JSON salió como debian-20261201.json (os-release miente): renombrado a
  emmabuntus-20261201-hal.json y distro.id corregido a emmabuntus.
  Teclado del live en español (type-es.py); clics QMP funcionan en radios y diálogos modales,
  no en los botones Siguiente/Instalar de la ventana principal (navegación por Tab+Espacio/Enter).

- **peppermint** (20261201): MEDIDA 2026-12-01 ~14:05, geomean 1473.09 (15/15).
  Instalación Calamares (~3 min): idioma es, zona America/Mexico_City, teclado Spanish,
  Borrar disco /dev/vda (GPT: EFI 300 MiB FAT32 + ext4 39,71 GiB, sin swap), usuario Reox/reox,
  hostname peppermint, contraseña reoxlab; openssh-server instalado a mano y activado, ssh OK.
  Medianas: 7zip-1t 7167,5 MIPS, 7zip-mt 29880,5 MIPS, build 0,061 s, openssl 11378,66 MB/s,
  nbody 2,2368 s, mem-bw 29304,37 MiB/s, mem-lat 41,62 ns, seq-read 9061,95 MiB/s,
  seq-write 1002,94 MiB/s (reps 1002/4196/520: varianza extrema, caveat Lote 2),
  rand-read 309862 IOPS, rand-write 58737 IOPS, sqlite 0,085 s, boot kernel 1,876 s,
  userspace 1,977 s, graphical 1,977 s. Host: Package 49-50 °C, carga antes 1,05/0,85/0,55,
  máx durante 2,39, reposo. Kernel 6.12.107+deb13-amd64, xfce-wayland.
  Incidencias: (1) el botón Instalar de Calamares NO responde a clics QMP ni xdotool
  (el puntero cae ~29 px por encima del botón; causa exacta sin establecer): se lanzó
  con teclado Mayús+Tab x2 + Espacio (lección emmabuntus confirmada);
  (2) install-deps.sh no reconocía ID=peppermint (sin ID_LIKE): la 1.ª corrida no instaló
  dependencias; se añadió peppermint al caso apt y se re-corrió el driver;
  (3) tras instalar, la VM rearrancó el live (boot cdrom primero): CDROM desprendido
  con --config + destroy + start, y el sistema instalado arrancó bien;
  (4) al elegir español en Calamares el teclado del live pasa a español: setxkbmap us
  antes de teclear en terminal; (5) la app Bienvenida roba el foco: matada por PID.


- **primtux 9** (20261201): MEDIDA 2026-12-01 ~16:40, geomean 1467.76 (15/15).
  Instalación Ubiquity (~25 min con incidencias): idioma es, zona America/Mexico_City,
  teclado Spanish, Borrar disco /dev/vda (GPT: EFI 537 MiB FAT32 + ext4 42,4 GiB,
  swapfile 2 GiB), sin página de usuario (usuarios preinstalados Jerry/Koda/Léon/Poe,
  contraseña tuxprof); usuario reox creado en chroot (admin, contraseña reoxlab);
  openssh-server instalado en chroot y activado, ssh OK. Hostname primtux.
  Base Linux Mint 22.3 (zena, Ubuntu noble). Kernel 6.17.0-14-generic, gcc 13.3.0,
  glibc 2.39, python 3.12.3, OpenSSL 3.0.13, DE xfce.
  Medianas: 7zip-1t 5192 MIPS, 7zip-mt 22565 MIPS, build 0,062 s, openssl 12658,4 MB/s,
  nbody 2,1978 s, mem-bw 29219,09 MiB/s, mem-lat 51,48 ns, seq-read 8325,2 MiB/s,
  seq-write 3657,14 MiB/s, rand-read 289023 IOPS, rand-write 47097 IOPS, sqlite 0,134 s,
  boot kernel 2,577 s, userspace 1,539 s, graphical 1,524 s. Host: Package 47-49 °C,
  carga antes 0,40/0,18/0,15, máx durante 4,93 (nota «carga moderada»: el pico fue al
  final de la corrida, tras las pruebas de CPU, que corrieron con carga 0,4-2,6).
  7zip y mem-lat quedan en el grupo bajo de la campaña (~5200 MIPS, ~51 ns, como
  Debian 12, Fedora, PureOS, Trisquel): variación real entre distros, no artefacto.
  Incidencias: (1) os-release miente: ID=linuxmint (NAME PrimTux, VERSION 9): el JSON
  salió como linuxmint-20261201.json; renombrado a primtux-20261201-hal.json y
  distro.id corregido a primtux (install-deps.sh no necesitó cambios: ID_LIKE debian
  cae al caso apt); (2) ubi-partman falló con exit 10 al volver atrás desde la página
  de zona horaria y re-entrar al disco (segundo pase de partman): «Continue anyway»,
  el primer pase ya había escrito las particiones; (3) grub-install falló al final
  («no se puede encontrar el directorio EFI»): la ESP no estaba montada en
  /target/boot/efi por el crash de partman. Reparado a mano: montaje de la ESP +
  binds + grub-install --force --target x86_64-efi + update-grub en chroot desde
  una segunda sesión live (la primera sesión quedó con /dev/pts roto: sudo
  «impossible d'allouer le pty»; en sesión nueva sudo funcionó);
  (4) chpasswd y passwd rechazan reoxlab (< 8 caracteres, PAM): contraseña puesta
  con usermod -p y hash SHA-512 generado en el invitado (openssl passwd -6);
  (5) /usr del sistema instalado pertenece a poe:poe con modo 2775 (herencia del
  squashfs): cosmético, no afecta la medición; (6) el greeter instalado no responde
  a clics QMP ni a teclado (ni flechas/Tab): el acceso fue por TTY3 (Ctrl+Alt+F3;
  la GUI vive en tty7). El teclado de la consola es AZERTY con símbolos remapeados
  (QEMU): '-' = tecla /, '/' = Mayús+7, '$' = Mayús+4, '(' = Mayús+8,
  ')' = Mayús+9, letras/dígitos US; (7) el primer arranque desde disco quedó en
  pantalla negra ~4 min (el greeter tardó en aparecer); tras reset+start arrancó
  bien. El apagado ACPI abre el diálogo de sesión (hay que elegir
  Éteindre/Redémarrer); virsh shutdown solo no apaga; (8) el CDROM seguía en la
  config viva tras eject --config (solo afecta al próximo start): hace falta eject
  sin --config o destroy+start. El orden NVRAM prioriza el disco tras grub-install:
  con el ISO insertado ya no arranca el live solo.
  Teclado del live AZERTY por defecto: setxkbmap us antes de teclear; los clics QMP
  no funcionan en los botones inferiores de Ubiquity (Tab+Espacio/Enter), sí en
  listas, radios y diálogos modales. Zona horaria: clic en el mapa para abrir el
  desplegable y elegir Mexico City.


- **voyager 26.04.1** (20261201): MEDIDA 2026-12-01 ~17:19, geomean 1311.69 (15/15).
  Instalación Subiquity (~6 min de copia): idioma es, zona America/Mexico_City, teclado Spanish,
  Borrar disco /dev/vda (GPT: EFI vda1 FAT32 + ext4 vda2 39G «Voyager 26.04.1 LTS», sin swap),
  usuario Reox/reox, hostname voyager, contraseña reoxlab; openssh-server instalado a mano
  y activado, ssh OK. Base Ubuntu 26.04 (resolute). Kernel 7.0.0-30-generic, gcc 15.2.0,
  glibc 2.43, python 3.14.4, OpenSSL 3.5.5, DE gnome.
  Medianas: 7zip-1t 6702 MIPS, 7zip-mt 27247,5 MIPS, build 0,072 s, openssl 11307,66 MB/s,
  nbody 2,854 s, mem-bw 29150,95 MiB/s, mem-lat 59,69 ns, seq-read 8325,2 MiB/s,
  seq-write 4031,5 MiB/s, rand-read 303759 IOPS, rand-write 87732 IOPS, sqlite 0,079 s,
  boot kernel 0,282 s, userspace 18,368 s, graphical 18,323 s. Host: Package 52-53 °C,
  carga antes 0,84/0,57/0,63, máx durante 2,43, reposo.
  Caveats: geomean 1311.69, el más bajo del lote 3 (emmabuntus 1616, peppermint 1473,
  primtux 1468); CPU ~10% bajo los hermanos y mem-lat la peor del lote (59,69 ns); nbody
  con 1 rep atípica (5,3101 s frente a 2,8508/2,854); arranque userspace 18,37 s frente a
  ~2 s en las demás (kernel 0,282 s, el más rápido): posible carga de primer arranque
  (snap, update-notifier) durante la medición; no se re-midió (protocolo: 3 reps mediana,
  n=1 en arranque).
  Incidencias: (1) os-release miente: ID=ubuntu (NAME Ubuntu, PRETTY «Voyager 26.04.1 LTS»):
  el JSON salió como ubuntu-20261201.json; renombrado a voyager-20261201-hal.json y
  distro.id corregido a voyager (install-deps.sh no necesitó cambios: ID=ubuntu cae directo
  al caso apt); (2) los clics QMP caen proporcionalmente cortos (land = aim x 0,96):
  click3.sh (~/distros/voyager/click3.sh) compensa con factor 34132 en X/Y; el +29 px fijo
  de peppermint NO sirve aquí; (3) el botón «Reiniciar ahora» del instalador no responde
  ni a clics ni a Enter: destroy + start con el CDROM ya desprendido (--config) para
  arrancar desde disco; (4) el teclado del live/instalado es español: type-in-guest.py (US)
  sale mutilado (/ sale -, ; sale '); type-es.py (~/distros/voyager/type-es.py) mapea a la
  distribución española; setxkbmap us no sirve en Wayland; (5) la página de zona horaria
  no tiene desplegable: se elige pinchando en el mapa (Mexico City ~305,440); (6) «systemctl
  enable --now ssh» en el GUI dispara un diálogo polkit de recarga de systemd que falla
  («Reload daemon failed: Method call timed out») y la autenticación por GUI no prosperó:
  ssh quedó activo pero no habilitado; habilitado después por SSH (systemctl enable ssh,
  OK); (7) apt update: 2 PPAs de Voyager fallan (ppa.launchpadcontent.net,
  canonical-desktop-team/myna y yannubuntu/boot-repair, «La red es inaccesible»): no fatal,
  los archivos principales sí actualizan; (8) diálogo Apport «Ubuntu 26.04 ha experimentado
  un error interno» tras instalar openssh-server: descartado con «No enviar»; (9) la ventana
  de Accesibilidad se abrió sola durante la instalación (cerrada, sin efecto); (10) el
  instalador ofreció actualizarse («Existe una actualización disponible para el instalador»):
  omitido.

- **linuxmint 22.3** (20261201): MEDIDA 2026-12-01 ~18:04, geomean 1538.08 (15/15).
  Instalación Ubiquity (~6 min de copia + reparación GRUB): idioma es, zona America/Mexico_City,
  teclado Spanish, Borrar disco /dev/vda (GPT: EFI vda1 512 MiB FAT32 + ext4 vda2 39,5 GiB,
  swapfile 2 GiB), usuario Reox/reox, hostname linuxmint, contraseña reoxlab;
  openssh-server instalado a mano y activado, ssh OK. Base Ubuntu 24.04 (noble).
  Kernel 6.14.0-37-generic, gcc 13.3.0, glibc 2.39, python 3.12.3, OpenSSL 3.0.13,
  DE cinnamon-wayland.
  Medianas: 7zip-1t 5228 MIPS, 7zip-mt 22759 MIPS, build 0,07 s, openssl 12653,89 MB/s,
  nbody 2,1981 s, mem-bw 29281,89 MiB/s, mem-lat 49,65 ns, seq-read 8677,97 MiB/s,
  seq-write 3792,59 MiB/s (reps 3792/407/3835: una rep baja, varianza conocida),
  rand-read 285559,91 IOPS, rand-write 72575,86 IOPS, sqlite 0,131 s
  (reps 0,678/0,131/0,13: primera rep alta), boot kernel 2,49 s, userspace 1,38 s,
  graphical 1,371 s. Host: Package 48-50 °C, carga antes 0,49/0,38/0,44,
  máx durante 2,38, reposo.
  7zip y mem-lat en el grupo bajo del lote (como primtux, misma base Mint 22.3/noble).
  Incidencias: (1) os-release CORRECTO (ID=linuxmint, ID_LIKE ubuntu debian): el JSON
  salió bien a la primera; install-deps.sh necesitó añadir linuxmint al caso apt
  (ID_LIKE ubuntu no contiene debian, el fallback no lo detectaba); (2) los clics no
  seleccionan filas en las listas de Ubiquity (caen ~una fila arriba): idioma y teclado
  se eligieron por teclado (flechas / tecleo con type-ahead); (3) Escape en la página de
  zona horaria retrocede dos páginas y el segundo pase de ubi-partman falló con exit 10
  (igual que primtux): «Continue anyway», el primer pase ya había escrito las
  particiones; la zona horaria se reseteó a Madrid y hubo que reelegirla;
  (4) grub-install falló al final («no se puede encontrar el directorio EFI»): la ESP
  no estaba montada en /target/boot/efi por el crash de partman. Reparado en la misma
  sesión live: montaje ESP + binds + grub-install --force --target x86_64-efi +
  update-grub en chroot; entrada EFI «Ubuntu» (shimx64.efi) primera en BootOrder;
  (5) la zona horaria se elige pinchando en el mapa (Mexico City ~362,358; el campo de
  texto no acepta tecleo); (6) el icono «Install Linux Mint» no responde a doble clic
  QMP: instalador lanzado por SSH desde el live (openssh-server + xdotool instalados
  en el live) con el comando del .desktop; (7) la descarga HTTP del ISO desde
  kernel.org iba a ~0,4 MiB/s: se completó por torrent oficial a 22 MiB/s; sha256
  a081ab202cfda17f6924128dbd2de8b63518ac0531bcfe3f1a1b88097c459bd4 verificado;
  ISO movida al catálogo /home/rixuko/isos/.

- **popos 24.04** (20261201): MEDIDA 2026-12-01 ~18:26, geomean 1134.56 (15/15).
  Instalación con el instalador COSMIC (~4 min: particionado + copia + acabado):
  idioma es (Español/México), teclado Spanish, Clean Install /dev/vda 40 GiB
  (root /dev/vda3 31 GiB), usuario Reox/reox, hostname pop-os (el instalador
  NO pregunta hostname), contraseña reoxlab (avisa <8 caracteres pero la
  acepta); sin cifrado de disco; openssh-server instalado a mano y activado,
  ssh OK. Base Ubuntu 24.04 (noble). Kernel 7.0.11-76070011-generic,
  gcc 13.3.0, glibc 2.39, python 3.12.3, OpenSSL 3.0.13, DE cosmic.
  ISO pop-os_24.04_amd64_generic_28.iso (3.526.164.480 B) traída de Skynet
  por LAN (/mnt/hdd1/distros/popos/); sha256
  8d78e500fc95da765a91cddcf2ab7ba71ce4e7997e4f008456d4d872ee8f8221 verificado
  en ambos lados. Host: Package 54 °C antes, carga antes 0,85/0,79/0,83,
  máx durante 2,67, reposo; 49 °C tras apagar la VM.
  Medianas: 7zip-1t 5194 MIPS, 7zip-mt 21974,5 MIPS, build 0,062 s,
  openssl 12653,59 MB/s, nbody 2,2028 s, mem-bw 29203,77 MiB/s,
  mem-lat 51,62 ns, seq-read 8752,14 MiB/s, seq-write 615,38 MiB/s
  (reps 615/3938/308: varianza extrema, caveat Lote 2),
  rand-read 236592,06 IOPS, rand-write 59308,6 IOPS, sqlite 0,133 s
  (reps 0,795/0,133/0,133: primera rep alta), boot kernel 2,268 s,
  userspace 4,861 s, graphical 4,641 s.
  Caveats: geomean 1134.56, el más bajo del lote 3 (voyager 1311.69 era el
  mínimo) y 3.º más bajo de las 34 corridas de la campaña (Ubuntu 1059,81
  y PureOS 1084,28 por debajo); 7zip y mem-lat en el grupo bajo del lote
  (como primtux/linuxmint, misma base noble); rand-read también bajo
  (236k frente a ~285-310k en las demás); userspace 4,86 s frente a ~2 s
  en las demás (posible carga de primer arranque COSMIC durante la
  medición; no se re-midió, protocolo: 3 reps mediana, n=1 en arranque).
  Incidencias: (1) el instalador COSMIC no responde a clics QMP en los
  botones (Select en idioma no avanzaba) pero SÍ en filas de lista y
  tarjetas: navegación por teclado (flechas/Enter); Tab cicla por las
  filas de la lista en vez de saltar al botón; (2) teclado del
  live/instalado en español: type.py (US) mutila el guion (apt'get):
  usar type-es.py (mapa español, ~/distros/popos/type-es.py); key.sh con
  c-c NO es Ctrl+C válido (qcode inexistente): el Ctrl+C real es
  virsh send-key popos KEY_LEFTCTRL KEY_C; (3) la suite selló fecha
  20261202 (reloj del invitado en UTC, pasada la medianoche): JSON
  renombrado a popos-20261201-hal.json, date corregido a 20261201 y
  distro.id pop->popos, con nota en el JSON; (4) el instalador ofrece
  cifrado de disco con Encrypt destacado: elegido Don't Encrypt (el
  cifrado afectaría los benchmarks de disco); (5) install-deps.sh no
  necesitó cambios: ID=pop con ID_LIKE ubuntu debian cae al caso apt;
  (6) el botón de reinicio del instalador no se usó: destroy + start con
  el CDROM ya desprendido (--config); arranque desde disco al greeter
  COSMIC a la primera; (7) la bienvenida de COSMIC (Le damos la
  bienvenida) se abrió al primer inicio de sesión: no roba el foco de
  la terminal, se ignoró.

- **zorinos 18.1** (20261201): MEDIDA 2026-12-01 ~19:05, geomean 1266.98 (15/15).
  Instalación Ubiquity (~10 min de copia + terceros): idioma es, zona America/Mexico_City
  (Mexico City), teclado Spanish, Borrar disco /dev/vda (GPT: EFI vda1 512 MiB FAT32 +
  ext4 vda2 39 GiB, sin swap), usuario Reox/reox, hostname zorinos, contraseña reoxlab;
  sin cifrado (Funcionalidades avanzadas: Ninguna seleccionada); Descargar
  actualizaciones desmarcado, programas de terceros marcados; openssh-server instalado
  a mano y activado, ssh OK. Base Ubuntu 24.04 (noble). Kernel 7.0.0-44-generic,
  gcc 13.3.0, glibc 2.39, python 3.12.3, OpenSSL 3.0.13, DE gnome.
  ISO Zorin-OS-18.1-Core-64-bit.iso (3.909.091.328 B) traída de Skynet por LAN;
  sha256 44649b97bd307fc4c8529205d098ebbf98575a1e1ba2ee7d7005b697af1721d5 verificado
  en ambos lados. Host: Package 56 C antes, 70 C máx durante la medición,
  carga antes 0,66/1,2/1,6, máx durante 2,89/1,82/1,75, nota reposo (13 muestras).
  Medianas: 7zip-1t 5214,5 MIPS, 7zip-mt 22411,5 MIPS, build 0,063 s,
  openssl 12627,09 MB/s, nbody 2,1928 s, mem-bw 29262,13 MiB/s, mem-lat 51,33 ns,
  seq-read 8605,04 MiB/s, seq-write 4357,45 MiB/s (reps 4357/382/4571: varianza
  extrema, caveat Lote 2), rand-read 308404,71 IOPS, rand-write 67337,27 IOPS
  (reps 101645/52240/67337: varianza alta), sqlite 0,155 s (reps 1,054/0,155/0,139:
  primera rep alta), boot kernel 2,115 s, userspace 6,475 s, graphical 6,42 s.
  Caveats: geomean 1266.98, 2.o más bajo del lote 3 (solo popos 1134,56 por debajo;
  voyager 1311,69 era el mínimo); 7zip y mem-lat en el grupo bajo del lote
  (como primtux/linuxmint/popos, misma base noble); userspace 6,48 s frente a ~2 s
  en las demás (posible carga de primer arranque GNOME durante la medición;
  no se re-midió, protocolo: 3 reps mediana, n=1 en arranque).
  Incidencias: (1) key.sh heredado de popos usa qcodes QMP en MAYUSCULAS
  (KEY_TAB, KEY_ENTER...): QMP los ignora en silencio (devuelve {} sin error);
  los qcodes válidos son minúsculos (tab, spc, ret, shift, ctrl, alt): con ellos
  el teclado funciona y los botones inferiores se alcanzan por Tab/Espacio;
  (2) los clics QMP caen ~23 px a la izquierda y ~25 px arriba (Tijuana en vez
  de Mexico City en el mapa): compensar +23/+25 al pinchar (Mexico City ~335,417);
  (3) un Espacio cayó en el campo de hostname y lo invalidó (Ubiquity lo vació
  con Solo puede contener letras...): reescrito tras Ctrl+A+Supr;
  (4) el botón Reiniciar ahora del instalador no responde: destroy + start con
  el CDROM ya desprendido (--config); arranque desde disco al greeter a la primera;
  (5) GNOME Software empezó a instalar actualizaciones en segundo plano tras el
  primer inicio y su diálogo polkit robó el foco del terminal (la contraseña
  tecleada falló ahí): cancelado, packagekit detenido y gnome-software matado
  antes de medir (ojo: pkill -f con el patrón en la propia línea de comandos se
  mata a sí mismo y corta el SSH, usar pkill -x); (6) install-deps.sh: añadido
  zorin al caso apt (ID_LIKE trae ubuntu debian, el fallback ya lo cubría;
  explícito por seguridad); (7) la zona horaria se elige pinchando en el mapa;
  (8) el reloj del invitado quedó en CST tras elegir la zona (fecha del JSON
  20261201 correcta, sin corrección); (9) el JSON salió como zorin-20261201.json
  (os-release ID=zorin correcto): renombrado a zorinos-20261201-hal.json y
  distro.id corregido a zorinos, con nota en el JSON.

- **elementaryos 8.1** (20261201): MEDIDA 2026-12-01 ~20:00, geomean 1473.36 (15/15).
  Instalación con el instalador propio de elementary OS 8 (io.elementary.installer):
  idioma es, teclado Español (España), Borrar disco e instalar /dev/vda (LVM:
  data-root ext4 36 GiB + EFI, sin swap), usuario Reox/reox, hostname elementaryos,
  contraseña reoxlab; controladores propietarios de terceros NO incluidos; sin cifrado
  (No cifrar); openssh-server instalado a mano y activado, ssh OK. Base Ubuntu 24.04.4
  LTS (noble). Kernel 6.17.0-14-generic, gcc 13.3.0, glibc 2.39, python 3.12.3,
  OpenSSL 3.0.13, DE pantheon-wayland.
  ISO elementaryos-8.1-stable-amd64.20260219.iso (3.335.405.568 B) traída de Skynet
  por LAN; sha256 bda93040d08c05911fb159f8150bf8f4ef2db6567ef6e2acd197cb6f395d3446
  verificado en ambos lados (SHA oficial no verificado: la búsqueda no lo devolvió).
  Host: Package 50 C antes, carga antes 0,85/0,48/0,61, máx durante 2,5/1,36/0,95,
  nota reposo (14 muestras).
  Medianas: 7zip-1t 5229,0 MIPS, 7zip-mt 22510,5 MIPS, build 0,064 s,
  openssl 12641,85 MB/s, nbody 2,1964 s, mem-bw 29258,66 MiB/s, mem-lat 50,3 ns,
  seq-read 8752,14 MiB/s, seq-write 3047,62 MiB/s (reps 3908/3048/1486: varianza
  alta, caveat Lote 2), rand-read 258779,86 IOPS, rand-write 44161,73 IOPS
  (reps 70242/44162/35411: varianza alta), sqlite 0,144 s (reps 0,552/0,134/0,144:
  primera rep alta), boot kernel 2,126 s, userspace 1,36 s, graphical 1,347 s.
  Caveats: geomean 1473,36, prácticamente empatada con peppermint 1473,09 (2.a del
  lote tras emmabuntus 1616,24); userspace 1,36 s, el más rápido del lote (zorinos
  6,48 s era el lento); seq-write y rand-write con varianza alta entre reps
  (mediana robusta, protocolo 3 reps).
  Incidencias: (1) el instalador NO responde a clics de puntero (ni QMP
  input-send-event, ni xdotool click, ni eventos de ratón AT-SPI): pilotado por
  AT-SPI (python3-gi, Atspi) + teclado QMP (qcodes minúsculos); (2) los clics QMP
  caen ~7% arriba en Y (para pinchar en la coordenada de captura Y hay que apuntar
  Y/0,925; p. ej. Seleccionar ~968,695); (3) el setup de primer arranque es el mismo
  instalador (idioma/teclado/cuenta; sin pregunta de zona horaria): quedó UTC,
  puesta a America/Mexico_City con timedatectl antes de medir; (4) el greeter
  muestra «Cuenta desactivada» pero la cuenta funciona (login TTY y SSH OK);
  (5) el mapa de teclado de la consola no era US (los caracteres |, =, $, - salían
  mal en TTY3):  antes de teclear comandos; el layout X11 quedó
  en es; (6) install-deps.sh: añadido elementary al caso apt (ID_LIKE trae ubuntu
  debian, el fallback ya lo cubría; explícito por seguridad); (7) el botón de
  reinicio del instalador no se usó: tras «retire el medio» la VM se apagó sola;
  start con el CDROM ya expulsado; arranque desde disco al setup a la primera;
  (8) el JSON salió como elementary-20261201.json (os-release ID=elementary
  correcto): renombrado a elementaryos-20261201-hal.json y distro.id corregido a
  elementaryos, con nota en el JSON; (9) el disco usa LVM (data-root) por defecto,
  sin cifrado.

- **kdeneon User Edition** (20261201): MEDIDA 2026-12-01 ~20:36, geomean 1195.54 (15/15).
  Instalación Calamares 3.4.2 (~3 min de copia): idioma español de México (México),
  zona America/Mexico_City (auto por es_MX), teclado Spanish, Borrar disco /dev/vda
  (GPT: EFI vda1 300 MiB FAT32 + ext4 vda2 39,71 GiB, swapfile 512 MiB), sin cifrado;
  usuario Reox/reox, hostname kdeneon, contraseña reoxlab (con Require strong passwords
  desmarcado); openssh-server instalado a mano y activado, ssh OK. Base Ubuntu 24.04
  (noble). Kernel 7.0.0-38-generic, gcc 13.3.0, glibc 2.39, python 3.12.3,
  OpenSSL 3.0.13, DE plasma (Plasma 6.8.1, Wayland).
  ISO neon-user-desk-20261025-1825.iso (3.377.463.296 B) traída de Skynet por LAN;
  sha256 0ed36989556a7a27bb88296c198f305d5629a294d38f5f1b704047265be31015 verificado
  en ambos lados. VM creada con hal-define.py (kdeneon añadido a LOTES_3; disco
  compartido recreado vacío, CDROM SATA).
  Host: Package 51-52 C antes, carga antes 0,82/0,77/0,61, máx durante 2,83/1,48/0,95,
  nota reposo (14 muestras); 51 C tras apagar la VM.
  Medianas: 7zip-1t 5207,5 MIPS, 7zip-mt 22657,5 MIPS, build 0,066 s,
  openssl 12636,38 MB/s, nbody 2,1906 s, mem-bw 29175,35 MiB/s, mem-lat 50,33 ns,
  seq-read 8462,81 MiB/s (reps 8463/9062/7474), seq-write 342,82 MiB/s
  (reps 343/2775/173: varianza extrema, caveat Lote 2), rand-read 302009,22 IOPS,
  rand-write 90801,52 IOPS (reps 91339/42542/90802: varianza alta), sqlite 0,137 s
  (reps 1,738/0,136/0,137: primera rep alta), boot kernel 2,03 s, userspace 3,433 s,
  graphical 3,419 s.
  Caveats: geomean 1195.54, 2.o más bajo del lote 3 (solo popos 1134,56 por debajo);
  7zip y mem-lat en el grupo bajo del lote (como primtux/linuxmint/popos, misma base
  noble); userspace 3,43 s frente a ~2 s en las demás (posible carga de primer arranque
  Plasma durante la medición; no se re-midió, protocolo: 3 reps mediana, n=1 en
  arranque); seq-write con varianza extrema entre reps (mediana robusta, protocolo
  3 reps).
  Incidencias: (1) Calamares no responde a clics QMP en Siguiente/Instalar (sí en
  combos, listas, radios y diálogos): Bienvenido y Ubicación se avanzaron por teclado
  (Mayús+Tab x2 + Espacio); en Teclado esa receta abrió el diálogo About (el foco
  cae distinto por página): se avanzó con Tab hasta Atrás + Tab + Espacio;
  (2) la sesión live es Wayland (kwin_wayland + XWayland :0): se instaló
  xdotool + openssh-server en el live por TTY2 (usuario neon sin contraseña,
  loadkeys us, contraseña neon:neon para SSH) y se pilotó Calamares por SSH con
  xdotool; el puntero XWayland mapea a pantalla con X = (sx+694)/1,59, Y = sy
  (calibrado en Atrás/Siguiente/Cancelar; script ~/distros/kdeneon/xclick.sh);
  los dos primeros clics sin calibrar cayeron en Atrás y retrocedieron dos páginas
  (Ubicación y Teclado; sin pérdida, las selecciones se conservaron);
  (3) el desplegable de idioma se maneja por type-ahead («e»/«s» + flechas): el
  primer clic cayó en español (Argentina); corregido a español de México (México)
  por teclado (Abajo + Enter); (4) los clics xdotool en los campos de Usuarios no
  enfocaban (el tecleo se acumuló en Nombre y las contraseñas no coincidían):
  campos rellenados con clics QMP + Ctrl+A + type.py (QMP) o type-es.py (teclado
  español); (5) «Require strong passwords» bloqueaba reoxlab (7 caracteres):
  desmarcado, Instalar se habilitó con aviso amarillo; (6) el botón «Hecho» sí
  respondió al clic xdotool; tras «Please remove the installation medium» se
  expulsó el CDROM en vivo y con --config y Enter apagó la VM; arranque desde
  disco al greeter a la primera; (7) install-deps.sh: añadido neon al caso apt
  (ID_LIKE trae ubuntu debian, el fallback ya lo cubría; explícito por seguridad);
  (8) el JSON salió como neon-20261201.json (os-release ID=neon correcto):
  renombrado a kdeneon-20261201-hal.json y distro.id corregido a kdeneon, con
  notas en el JSON; (9) la Bienvenida (plasma-welcome) y la notificación de
  actualización a KDE neon 26.04.1 LTS se descartaron sin actualizar;
  DiscoverNotifier y packagekit detenidos antes de medir (pkill -x no caza
  nombres de más de 15 caracteres: DiscoverNotifier se mató por PID 1848);
  (10) el teclado del live es español: type-es.py (mapa español); la consola TTY
  necesitó loadkeys us antes de teclear.

- **tuxedos 24.04.5 LTS** (20261201): MEDIDA 2026-12-01 ~21:28, geomean 1521.53 (15/15).
  Instalación Calamares vía tux-install.sh (~3 min de copia): idioma español de España,
  zona America/Mexico_City (clic en el mapa), teclado Spanish, Borrar disco /dev/vda
  (GPT: EFI vda1 300 MiB FAT32 + ext4 vda2 39,71 GiB), sin cifrado (Standard installation,
  diálogo LUKS2 rechazado); usuario Reox/reox, hostname tuxedos, contraseña reoxlab;
  sesión Wayland (kwin-wayland). Base Ubuntu 24.04 (noble). Kernel 7.0.0-113038-tuxedo
  (propio de TUXEDO), gcc 13.3.0, glibc 2.39, python 3.12.3, OpenSSL 3.0.13,
  DE plasma (Plasma, Wayland).
  ISO TUXEDO-OS-202610191505.iso (5.006.731.264 B) traída de Skynet por LAN;
  sha256 25d5db9daceea96d332fea826f166890615abfd5f93b943019330e911bd19f26 verificado
  en ambos lados. VM creada con hal-define.py (tuxedos añadido a LOTES_3; disco
  compartido recreado vacío, CDROM SATA).
  Host: Package 51 C antes, carga antes 0,79/0,36/0,39, máx durante 2,97/1,49/0,84,
  nota reposo (13 muestras); 50 C tras apagar la VM.
  Medianas: 7zip-1t 5204 MIPS, 7zip-mt 22517 MIPS, build 0,063 s,
  openssl 12612 MB/s, nbody 2,2006 s, mem-bw 29234,73 MiB/s, mem-lat 49,15 ns,
  seq-read 8982,46 MiB/s (reps 8982/9481/8904), seq-write 1635,78 MiB/s
  (reps 1636/3737/284: varianza extrema, caveat Lote 2), rand-read 302706,7 IOPS,
  rand-write 99636,64 IOPS (reps 106780/67355/99637: varianza alta), sqlite 0,084 s,
  boot kernel 2,1 s, userspace 1,726 s, graphical 1,702 s.
  Caveats: geomean 1521.53, 3.ª del lote 3 (solo emmabuntus 1616,24 y linuxmint 1538,08
  por encima); seq-write con varianza extrema entre reps (mediana robusta, protocolo
  3 reps); rand-write también con varianza alta.
  Incidencias: (1) la primera corrida del instalador (autostart) se cerró tras la
  página de teclado sin mensaje ni log (el progreso «Configurando locales / Instalar
  paquetes» llegó al 50% y la ventana desapareció); se relanzó desde terminal con
  sudo -H /usr/bin/tux-install.sh; (2) el primer intento de instalación falló en
  unpackfs: «No se pudo desempaquetar la imagen /tmp/calamares — Falló la sincronización
  mediante rsync con el código de error 24» (log /var/log/tux-install-log, job 12/39);
  la causa más probable es el apt update que corría en la sesión live durante la copia
  (los espejos de TUXEDO iban a ~200 kB/s y aún descargaban listas); reintento con la
  sesión live en silencio (packagekitd y DiscoverNotifier matados, sin apt) completó
  la instalación en ~3 min; (3) Calamares no responde a clics QMP en Siguiente/Instalar
  (sí en radios, combos y diálogos): se avanzó con clic en Siguiente + Tab (foco en
  Atrás) + Tab + Espacio; (4) el instalador no trae openssh-server: instalado a mano
  en el sistema instalado y habilitado (ssh activo en :22) antes de medir;
  DiscoverNotifier y packagekit detenidos antes de medir; (5) tras «Hemos terminado»
  el instalador apagó la VM (no reinició): arranque desde disco con el CDROM ya
  desprendido (virsh detach-disk + start); (6) install-deps.sh no necesitó cambios:
  ID=tuxedo no está en el caso apt pero ID_LIKE trae «ubuntu debian» y el fallback
  lo cubre; (7) el JSON salió como tuxedo-20261201.json (os-release ID=tuxedo
  correcto): renombrado a tuxedos-20261201-hal.json y distro.id corregido a tuxedos,
  con notas en el JSON.

## Lote 3 cerrado (10/10)

- Lote 3 cerrado 2026-12-01 ~21:30: 10/10 medidas (15/15 cada una).
  Geomean: emmabuntus 1616.24, linuxmint 1538.08, tuxedos 1521.53, elementaryos 1473.36, peppermint 1473.09, primtux 1467.76, voyager 1311.69, zorinos 1266.98, kdeneon 1195.54, popos 1134.56.
