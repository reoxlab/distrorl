#!/usr/bin/env python3
"""DistroRL env.py: huella del entorno del guest. Imprime un JSON.
Uso: python3 env.py
Sin dependencias fuera de la stdlib."""
import json, os, platform, re, subprocess, sys


def sh(cmd):
    try:
        return subprocess.check_output(cmd, shell=True, text=True,
                                       stderr=subprocess.DEVNULL).strip()
    except Exception:
        return ""


def ver(cmd, pattern=r"(\d+\.\d+[\.\d]*)"):
    out = sh(cmd)
    m = re.search(pattern, out)
    return m.group(1) if m else (out.splitlines()[0][:80] if out else "")


osrel = {}
try:
    with open("/etc/os-release") as f:
        for line in f:
            if "=" in line:
                k, v = line.strip().split("=", 1)
                osrel[k] = v.strip('"')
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

desktop = (os.environ.get("XDG_CURRENT_DESKTOP", "")
           or os.environ.get("DESKTOP_SESSION", ""))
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
