#!/usr/bin/env bash
# ============================================================
# Check 01: System Information
# ============================================================

start_section "system" "sec_system"

capture_cmd    "system" "hostname"    hostname
capture_cmd    "system" "uname -a"    uname -a
capture_shell  "system" "os-release"  "cat /etc/os-release 2>/dev/null"
capture_cmd    "system" "uptime"      uptime
capture_cmd    "system" "id"          id

HOSTNAME_VAL="$(hostname)"
KERNEL_VAL="$(uname -r)"
UPTIME_VAL="$(uptime -p 2>/dev/null || uptime)"
OS_NAME="$(grep -oP '^PRETTY_NAME="\K[^"]+' /etc/os-release 2>/dev/null)"

add_finding "sys.host"   "system" "info" "🖥️ Hostname: $HOSTNAME_VAL" "Kernel: $KERNEL_VAL"
[ -n "$OS_NAME" ] && add_finding "sys.os" "system" "info" "🐧 Operating System" "$OS_NAME"
add_finding "sys.uptime" "system" "info" "⏱️ Uptime" "$UPTIME_VAL"
add_finding "sys.root"   "system" "ok"   "🔑 Running with root privileges" "Full scan capabilities enabled"

end_section "system"
