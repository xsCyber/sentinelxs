#!/usr/bin/env bash
# ============================================================
# Check 07: Sensitive Files
# SUID/SGID, world-writable, recently modified, hidden files
# ============================================================

start_section "files" "sec_files"

# Known-good SUID binaries (baseline)
KNOWN_SUID='(su|sudo|passwd|mount|umount|newgrp|gpasswd|ping|chsh|chfn|pkexec|fusermount|fusermount3|ntfs-3g|bwrap|dbus-daemon-launch-helper|polkit-agent-helper-1|chrome-sandbox|snap-confine)$'

capture_shell "files" "SUID binaries"        "find / -perm -4000 -type f 2>/dev/null | head -50"
capture_shell "files" "SGID binaries"        "find / -perm -2000 -type f 2>/dev/null | head -30"
capture_shell "files" "world-writable dirs"  "find / -type d -perm -0002 ! -path '/proc/*' ! -path '/sys/*' ! -path '/tmp*' ! -path '/var/tmp*' ! -path '/dev/*' 2>/dev/null | head -20"
capture_shell "files" "hidden in /tmp"       "find /tmp /dev/shm /var/tmp -name '.*' -type f 2>/dev/null | head -20"
capture_shell "files" "recently modified"    "find /bin /sbin /usr/bin /usr/sbin -mtime -7 -ls 2>/dev/null | head -20"

# --- Smart analysis ---

# 1. Count SUID files
SUID_COUNT=$(find / -perm -4000 -type f 2>/dev/null | wc -l)
add_finding "file.suid.count" "files" "info" \
    "🔧 SUID binaries" "$SUID_COUNT SUID file(s) - normal, but check if the count changed suddenly"

# 2. Unknown/suspicious SUID binaries (not in the baseline)
UNKNOWN_SUID=$(find / -perm -4000 -type f 2>/dev/null | \
    awk -F/ '{print $NF}' | \
    grep -vE "$KNOWN_SUID" | head -10 | tr '\n' ' ')
if [ -n "$UNKNOWN_SUID" ]; then
    add_finding "file.suid.unknown" "files" "warning" \
        "🟡 SUID binaries outside baseline" \
        "Review these unusual SUID files: $UNKNOWN_SUID"
fi

# 3. Files owned by nobody/no user (limit scope to system paths only)
ORPHAN=$(find /etc /home /root /var /opt /usr/local -xdev \( -nouser -o -nogroup \) 2>/dev/null | wc -l)
if [ "$ORPHAN" -gt 20 ]; then
    add_finding "file.orphan" "files" "warning" \
        "🟡 $ORPHAN file(s) without a valid owner" \
        "Files without a user/group owner may indicate deleted accounts or attacker artifacts"
elif [ "$ORPHAN" -gt 0 ]; then
    add_finding "file.orphan.few" "files" "info" \
        "ℹ️ $ORPHAN orphan file(s) in system paths" "Small number - likely leftovers from removed packages"
fi

# 4. Hidden files in temp directories (very suspicious)
# Exclude known-legitimate files (Chromium, XFCE, X server locks, etc.)
KNOWN_HIDDEN='\.(org\.chromium|xfsm|X[0-9]+-lock|X11-unix|ICE-unix|font-unix|Test-unix|XIM-unix|esd-|pulse-)'
HIDDEN_TMP=$(find /tmp /dev/shm /var/tmp -name ".*" -type f 2>/dev/null | grep -vE "$KNOWN_HIDDEN" | wc -l)
if [ "$HIDDEN_TMP" -gt 0 ]; then
    HIDDEN_LIST=$(find /tmp /dev/shm /var/tmp -name ".*" -type f 2>/dev/null | grep -vE "$KNOWN_HIDDEN" | head -5 | tr '\n' ' ')
    add_finding "file.hidden.tmp" "files" "critical" \
        "🚨 Suspicious hidden files in temporary directories" \
        "$HIDDEN_TMP unknown hidden file(s) found - often used as backdoors: $HIDDEN_LIST"
else
    add_finding "file.hidden.tmp.ok" "files" "ok" \
        "🟢 No suspicious hidden files in temp directories" "/tmp, /dev/shm, and /var/tmp are clean (known session files excluded)"
fi

# 5. Recently modified system binaries (last 7 days)
RECENT_BIN=$(find /bin /sbin /usr/bin /usr/sbin -mtime -7 -type f 2>/dev/null | wc -l)
if [ "$RECENT_BIN" -gt 50 ]; then
    add_finding "file.recent.high" "files" "info" \
        "ℹ️ Recently modified system binaries: $RECENT_BIN" \
        "Likely a recent apt upgrade - verify against your update history"
elif [ "$RECENT_BIN" -gt 0 ]; then
    add_finding "file.recent" "files" "info" \
        "ℹ️ Recently modified system binaries: $RECENT_BIN" \
        "System binaries changed in the last 7 days"
fi

# 6. World-writable files (excluding pentesting tools wordlists and known safe paths)
PENTEST_PATHS='/usr/share/(sniper|wordlists|wfuzz|dirb|nikto|metasploit|seclists|john|hashcat|responder|impacket|exploitdb|payloadsallthethings)'
WW_FILES=$(find /etc /usr /root -type f -perm -0002 2>/dev/null | grep -vE "$PENTEST_PATHS" | wc -l)
if [ "$WW_FILES" -gt 0 ]; then
    WW_LIST=$(find /etc /usr /root -type f -perm -0002 2>/dev/null | grep -vE "$PENTEST_PATHS" | head -5 | tr '\n' ' ')
    add_finding "file.ww" "files" "critical" \
        "🚨 World-writable files in system paths" \
        "$WW_FILES file(s) writable by any user: $WW_LIST"
else
    add_finding "file.ww.ok" "files" "ok" \
        "🟢 No world-writable system files" "System paths (/etc, /usr, /root) are properly protected"
fi

end_section "files"
