#!/usr/bin/env bash
# ============================================================
# Check 09: SSH Configuration Deep Audit
# ============================================================

start_section "ssh" "sec_ssh"

capture_shell "ssh" "sshd_config"          "cat /etc/ssh/sshd_config 2>/dev/null"
capture_shell "ssh" "sshd_config.d"        "cat /etc/ssh/sshd_config.d/*.conf 2>/dev/null"
capture_shell "ssh" "authorized_keys"      "for h in /root /home/*; do echo \"--- \$h ---\"; cat \"\$h/.ssh/authorized_keys\" 2>/dev/null; done"
capture_shell "ssh" "sshd runtime"         "sshd -T 2>/dev/null | head -50"
capture_shell "ssh" "ssh service"          "systemctl status ssh sshd --no-pager 2>/dev/null | head -20"

# Helper: get effective sshd setting
_ssh_get() {
    sshd -T 2>/dev/null | awk -v k="$1" 'tolower($1)==tolower(k){print $2; exit}'
}

# Is SSH installed at all?
if [ ! -f /etc/ssh/sshd_config ]; then
    add_finding "ssh.not.installed" "ssh" "info" \
        "ℹ️ SSH server not installed" "No sshd_config found on this system"
    end_section "ssh"
    return 0 2>/dev/null || true
fi

# 1. PermitRootLogin
PRL="$(_ssh_get PermitRootLogin)"
case "$PRL" in
    yes)
        add_finding "ssh.root.yes" "ssh" "critical" \
            "🚨 SSH root login allowed (PermitRootLogin yes)" \
            "Direct root login over SSH is a critical risk - set to 'no' or 'prohibit-password'"
        ;;
    prohibit-password|without-password)
        add_finding "ssh.root.keys" "ssh" "ok" \
            "🟢 Root SSH login: key-based only ($PRL)" "Direct password root login is disabled"
        ;;
    no)
        add_finding "ssh.root.no" "ssh" "ok" \
            "🟢 Root SSH login disabled (PermitRootLogin no)" "Root cannot log in via SSH"
        ;;
esac

# 2. PasswordAuthentication
PAUTH="$(_ssh_get PasswordAuthentication)"
if [ "$PAUTH" = "yes" ]; then
    add_finding "ssh.pass.auth" "ssh" "warning" \
        "🟡 SSH password authentication enabled" \
        "Password auth is enabled - key-based authentication is strongly recommended"
elif [ "$PAUTH" = "no" ]; then
    add_finding "ssh.pass.auth.ok" "ssh" "ok" \
        "🟢 SSH password authentication disabled" "Key-based authentication only - excellent"
fi

# 3. PermitEmptyPasswords
PEP="$(_ssh_get PermitEmptyPasswords)"
if [ "$PEP" = "yes" ]; then
    add_finding "ssh.empty" "ssh" "critical" \
        "🚨 SSH allows empty passwords" \
        "PermitEmptyPasswords=yes is extremely dangerous - disable immediately"
fi

# 4. Non-default port (defense in depth)
PORT="$(_ssh_get Port)"
if [ -n "$PORT" ] && [ "$PORT" != "22" ]; then
    add_finding "ssh.port" "ssh" "info" \
        "🔌 SSH running on custom port: $PORT" "Non-default port reduces automated scanning noise"
else
    add_finding "ssh.port.default" "ssh" "info" \
        "🔌 SSH running on default port 22" "Custom ports can reduce automated attack noise"
fi

# 5. Protocol version
PROTO="$(_ssh_get Protocol)"
if [ "$PROTO" = "1" ]; then
    add_finding "ssh.proto1" "ssh" "critical" \
        "🚨 SSH Protocol 1 enabled" "SSH v1 is broken - use v2 only"
fi

# 6. MaxAuthTries (brute-force resistance)
MAT="$(_ssh_get MaxAuthTries)"
if [ -n "$MAT" ] && [ "$MAT" -gt 6 ]; then
    add_finding "ssh.maxauth" "ssh" "warning" \
        "🟡 MaxAuthTries is high ($MAT)" "Lower to 3-6 to reduce brute-force effectiveness"
fi

# 7. X11 forwarding
X11="$(_ssh_get X11Forwarding)"
if [ "$X11" = "yes" ]; then
    add_finding "ssh.x11" "ssh" "info" \
        "ℹ️ X11 forwarding enabled" "Only needed for GUI apps over SSH - disable if not used"
fi

# 8. Authorized keys count
AUTH_KEYS_COUNT=0
for h in /root /home/*; do
    [ -f "$h/.ssh/authorized_keys" ] && \
        AUTH_KEYS_COUNT=$((AUTH_KEYS_COUNT + $(grep -cE "^(ssh-|ecdsa-)" "$h/.ssh/authorized_keys" 2>/dev/null || echo 0)))
done
if [ "$AUTH_KEYS_COUNT" -gt 0 ]; then
    add_finding "ssh.keys" "ssh" "info" \
        "🔑 Total authorized SSH keys: $AUTH_KEYS_COUNT" \
        "Review authorized_keys files periodically to remove unused keys"
fi

# 9. Is SSH service actually running?
if systemctl is-active ssh sshd 2>/dev/null | grep -q "^active$"; then
    add_finding "ssh.running" "ssh" "info" \
        "🟢 SSH service is active" "sshd is currently running and accepting connections"
else
    add_finding "ssh.stopped" "ssh" "info" \
        "ℹ️ SSH service not running" "sshd is not currently active"
fi

end_section "ssh"
