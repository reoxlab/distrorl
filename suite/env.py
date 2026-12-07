#!/usr/bin/env python3
"""DistroRL env.py: huella del entorno del guest. Imprime un JSON.
Uso: python3 env.py
Sin dependencias fuera de la stdlib."""
import json, os, platform, re, subprocess, sys


def sh(cmd):
    """Ejecuta un comando de shell y devuelve su salida (stdout) sin
    saltos de linea al final.
    Parametros: cmd (cadena con el comando).
    Devuelve: la salida como cadena, o "" si el comando falla o no existe.
    Supuesto: los errores van a /dev/null; un "" significa "dato ausente",
    no necesariamente "comando ausente"."""
    try:
        return subprocess.check_output(cmd, shell=True, text=True,
                                       stderr=subprocess.DEVNULL).strip()
    except Exception:
        return ""


def ver(cmd, pattern=r"(\d+\.\d+[\.\d]*)"):
    """Extrae un numero de version de la salida de un comando.
    Parametros: cmd (comando a ejecutar), pattern (regex con un grupo de
    captura para la version; por defecto, algo como 1.2 o 1.2.3).
    Devuelve: la version capturada, o la primera linea de la salida
    truncada a 80 caracteres si no hay coincidencia, o "" si no hay salida.
    Caso limite: si la herramienta imprime la version en stderr (p. ej.
    python3 --version en versiones viejas), sh() no la ve; por eso los
    comandos llevan 2>&1 cuando hace falta."""
    out = sh(cmd)
    m = re.search(pattern, out)
    return m.group(1) if m else (out.splitlines()[0][:80] if out else "")


osrel = {}
try:
    with open("/etc/os-release") as f:
        for line in f:
            if "=" in line:
                k, v = line.strip().split("=", 1)
                # Gentoo usa comillas simples en os-release: se quitan ambas.
                osrel[k] = v.strip('"\'')
except OSError:
    pass

cpu = ""
try:
    with open("/proc/cpuinfo") as f:
        for line in f:
            if line.startswith("model name"):
                cpu = line.split(":", 1)[1].strip()
                break
except OSError:
    pass

mem_total = ""
try:
    with open("/proc/meminfo") as f:
        for line in f:
            if line.startswith("MemTotal"):
                mem_total = line.split()[1] + " kB"
                break
except OSError:
    pass

# Deteccion del escritorio: la sesion SSH no trae XDG_CURRENT_DESKTOP,
# asi que se busca el proceso del escritorio en ejecucion. Es mas fiable
# que listar los archivos .desktop de las sesiones (ese metodo devuelve
# la primera por orden alfabetico, que puede ser una sesion instalada
# pero no usada: cinnamon-wayland en Ubuntu Unity, lightdm-xsession en
# Ubuntu MATE). El orden importa: los procesos mas especificos van
# primero (p. ej. mate-session antes que el generico lightdm).
_PROCESOS_ESCRITORIO = (
    ("mate-session", "mate"),
    ("ukui-session", "ukui"),
    ("cinnamon-session", "cinnamon"),
    ("gnome-shell", "gnome"),
    # NixOS envuelve los binarios: el comm de GNOME Shell es
    # ".gnome-shell-wr" (truncado de ".gnome-shell-wrapped") y el
    # pgrep -x anterior no casa (nixos 2026-12-07: escritorio "none"
    # con GNOME+GDM corriendo). Solo existe en NixOS, sin efecto en
    # el resto de distros.
    (".gnome-shell-wr", "gnome"),
    ("flwm_topside", "flwm"),
    ("flwm", "flwm"),
    ("plasmashell", "plasma"),
    ("budgie-wm", "budgie-desktop"),
    ("xfce4-session", "xfce"),
    ("lxqt-session", "lxqt"),
    ("unity-panel-service", "unity"),
    ("compiz", "unity"),
)
desktop = (os.environ.get("XDG_CURRENT_DESKTOP", "")
           or os.environ.get("DESKTOP_SESSION", ""))
if not desktop:
    for _proc, _nombre in _PROCESOS_ESCRITORIO:
        if sh(f"pgrep -x {_proc} >/dev/null 2>&1 && echo si"):
            desktop = _nombre
            break
if not desktop:
    sessions = sh("ls /usr/share/wayland-sessions/ /usr/share/xsessions/ "
                  "2>/dev/null | grep -E 'desktop$' | head -1")
    desktop = sessions.replace(".desktop", "") if sessions else "none"

env = {
    "distro_id": osrel.get("ID", ""),
    "distro_name": osrel.get("NAME", ""),
    "distro_version": osrel.get("VERSION_ID", osrel.get("VERSION", "")),
    "distro_pretty": osrel.get("PRETTY_NAME", ""),
    "kernel": platform.release(),
    "cpu_model": cpu,
    "cpu_count": os.cpu_count(),
    "mem_total": mem_total,
    "gcc": ver("gcc --version 2>/dev/null | head -1"),
    "glibc": ver("ldd --version 2>/dev/null | head -1"),
    "python3": ver("python3 --version 2>&1"),
    "openssl": ver("openssl version 2>/dev/null"),
    "p7zip": ver("7z 2>/dev/null | head -2 | tail -1"),
    "fio": ver("fio --version 2>/dev/null"),
    "sysbench": ver("sysbench --version 2>/dev/null"),
    "desktop": desktop,
    "disk_root": sh("df -h / 2>/dev/null | tail -1"),
}
print(json.dumps(env, indent=2, ensure_ascii=False))
