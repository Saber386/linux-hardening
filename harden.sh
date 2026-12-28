#!/usr/bin/env bash
# Usage: sudo bash harden.sh          apply the settings
#        sudo bash harden.sh --undo   restore the previous settings
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Run with sudo"; exit 1; }

SYSCTL=/etc/sysctl.d/99-local-hardening.conf
RESOLVED=/etc/systemd/resolved.conf.d/99-no-llmnr.conf
PREVIOUS=/var/lib/linux-hardening/previous.conf

if [ "${1:-}" = "--undo" ]; then
  rm -f "$SYSCTL" "$RESOLVED"
  if [ -f "$PREVIOUS" ]; then
    sysctl -p "$PREVIOUS"
    rm -f "$PREVIOUS"
  fi
  if systemctl is-active -q systemd-resolved; then
    systemctl restart systemd-resolved
  fi
  echo "Settings undone."
  exit 0
fi

# Remember the original values once, so --undo can restore them
if [ ! -f "$PREVIOUS" ]; then
  mkdir -p "$(dirname "$PREVIOUS")"
  sysctl kernel.yama.ptrace_scope kernel.dmesg_restrict kernel.kptr_restrict > "$PREVIOUS"
fi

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
