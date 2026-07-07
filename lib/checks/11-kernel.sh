#!/usr/bin/env bash
# ============================================================
# Check 11: Kernel & Loaded Modules
# ============================================================

start_section "kernel" "sec_kernel"

capture_shell "kernel" "uname -a"          "uname -a"
capture_shell "kernel" "loaded modules"    "lsmod 2>/dev/null | head -40"
capture_shell "kernel" "module count"      "lsmod 2>/dev/null | tail -n +2 | wc -l"
capture_shell "kernel" "sysctl security"   "sysctl -a 2>/dev/null | grep -E 'kernel.randomize|kernel.dmesg|kernel.kptr|kernel.yama' | head -20"
capture_shell "kernel" "aslr status"       "cat /proc/sys/kernel/randomize_va_space 2>/dev/null"

# --- Smart analysis ---

# 1. Kernel version
KVER=$(uname -r)
add_finding "kern.ver" "kernel" "info" \
    "🐧 Kernel version" "$KVER"

# 2. Loaded modules count
MODULES=$(lsmod 2>/dev/null | tail -n +2 | wc -l)
add_finding "kern.mods" "kernel" "info" \
    "🔧 Loaded kernel modules" "$MODULES module(s) currently loaded"

# 3. ASLR (Address Space Layout Randomization)
ASLR=$(cat /proc/sys/kernel/randomize_va_space 2>/dev/null)
case "$ASLR" in
    2)
        add_finding "kern.aslr.ok" "kernel" "ok" \
            "🟢 Full ASLR enabled (value=2)" "Randomization enabled for stack, heap, and shared libraries"
        ;;
    1)
        add_finding "kern.aslr.partial" "kernel" "warning" \
            "🟡 Partial ASLR (value=1)" "Increase to 2 for full randomization: sysctl -w kernel.randomize_va_space=2"
        ;;
    0)
        add_finding "kern.aslr.off" "kernel" "critical" \
            "🚨 ASLR is disabled" "Enable with: sysctl -w kernel.randomize_va_space=2"
        ;;
esac

# 4. dmesg restriction (leaks kernel pointers to non-root users)
DMESG_RESTRICT=$(cat /proc/sys/kernel/dmesg_restrict 2>/dev/null)
if [ "$DMESG_RESTRICT" = "0" ]; then
    add_finding "kern.dmesg" "kernel" "warning" \
        "🟡 dmesg accessible to non-root users" \
        "Enable with: sysctl -w kernel.dmesg_restrict=1"
elif [ "$DMESG_RESTRICT" = "1" ]; then
    add_finding "kern.dmesg.ok" "kernel" "ok" \
        "🟢 dmesg restricted to root" "Kernel logs are protected"
fi

# 5. kptr_restrict (kernel pointer leaks)
KPTR=$(cat /proc/sys/kernel/kptr_restrict 2>/dev/null)
if [ "$KPTR" = "0" ]; then
    add_finding "kern.kptr" "kernel" "warning" \
        "🟡 Kernel pointers exposed" \
        "Enable with: sysctl -w kernel.kptr_restrict=1 (or 2)"
fi

# 6. Uncommon/potentially malicious modules
# Legitimate modules generally are loaded from /lib/modules; check for out-of-tree ones
OOT_MODULES=$(find /tmp /home /var/tmp -name "*.ko" 2>/dev/null | head -5 | tr '\n' ' ')
if [ -n "$OOT_MODULES" ]; then
    add_finding "kern.mod.suspicious" "kernel" "critical" \
        "🚨 Kernel modules found outside standard locations" \
        "Suspicious .ko files: $OOT_MODULES"
fi

# 7. Check kernel age (very rough)
KERNEL_BUILD=$(uname -v | grep -oE '[0-9]{4}' | head -1)
CURRENT_YEAR=$(date +%Y)
if [ -n "$KERNEL_BUILD" ] && [ $((CURRENT_YEAR - KERNEL_BUILD)) -gt 2 ]; then
    add_finding "kern.old" "kernel" "warning" \
        "🟡 Kernel appears outdated" "Build year: $KERNEL_BUILD - consider upgrading"
fi

end_section "kernel"
