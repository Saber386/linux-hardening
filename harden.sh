#!/usr/bin/env bash
# Usage: sudo bash harden.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Run with sudo"; exit 1; }

SYSCTL=/etc/sysctl.d/99-local-hardening.conf
RESOLVED=/etc/systemd/resolved.conf.d/99-no-llmnr.conf

echo "Kernel settings"
cat > "$SYSCTL" <<'CONF'
# Programs may only debug their own child processes
kernel.yama.ptrace_scope = 1
# Only admins can read kernel logs
kernel.dmesg_restrict = 1
# Hide kernel memory addresses from normal programs
kernel.kptr_restrict = 1
CONF
sysctl -p "$SYSCTL"

if systemctl is-active -q systemd-resolved; then
  echo "Turn off LLMNR"
  mkdir -p "$(dirname "$RESOLVED")"
  printf '[Resolve]\nLLMNR=no\n' > "$RESOLVED"
  systemctl restart systemd-resolved
fi
