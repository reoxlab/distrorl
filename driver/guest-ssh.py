#!/usr/bin/env python3
"""SSH a un guest de DistroRL con password (reox/reoxlab) via pexpect.
Uso: guest-ssh.py <ip> "<comando>"  [timeout_s]
Imprime la salida del comando. Sin dependencias fuera de la stdlib+pexpect."""
import sys, pexpect
ip, cmd = sys.argv[1], sys.argv[2]
timeout = int(sys.argv[3]) if len(sys.argv) > 3 else 120
child = pexpect.spawn("ssh", ["-o", "StrictHostKeyChecking=no",
    "-o", "UserKnownHostsFile=/dev/null", "-o", "LogLevel=ERROR",
    "-o", "ConnectTimeout=15", f"reox@{ip}", cmd],
    encoding="utf-8", timeout=timeout)
child.logfile_read = sys.stdout
try:
    i = child.expect([r"(?i)password:", "Are you sure you want to continue",
                      pexpect.EOF, pexpect.TIMEOUT])
    if i == 1:
        child.sendline("yes")
        child.expect(r"(?i)password:")
        child.sendline("reoxlab")
    elif i == 0:
        child.sendline("reoxlab")
    child.expect(pexpect.EOF)
except pexpect.TIMEOUT:
    print("\n[TIMEOUT guest-ssh]", file=sys.stderr)
    sys.exit(2)
child.close()
sys.exit(child.exitstatus or 0)
