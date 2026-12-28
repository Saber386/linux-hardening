#!/usr/bin/env bash
# Read-only check: changes nothing and needs no sudo.
set -uo pipefail
ok()   { echo "[ OK ] $1"; }
warn() { echo "[WARN] $1"; }

at_least_one() {
  local value
  value="$(cat "/proc/sys/${1//.//}" 2>/dev/null || echo 0)"
  if [ "$value" -ge 1 ]; then ok "$1 = $value"; else warn "$1 = $value"; fi
}
at_least_one kernel.yama.ptrace_scope
at_least_one kernel.dmesg_restrict
at_least_one kernel.kptr_restrict

if ss -tulnH | grep -q ':5355 '; then warn "LLMNR port 5355 is open"; else ok "LLMNR port 5355 is closed"; fi
