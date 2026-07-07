#!/usr/bin/env bash
# ============================================================
# Check 12: Security Logs Analysis
# ============================================================

start_section "logs" "sec_logs"

# Detect the auth log path (varies by distro)
if [ -f /var/log/auth.log ]; then
    AUTH_LOG="/var/log/auth.log"
elif [ -f /var/log/secure ]; then
    AUTH_LOG="/var/log/secure"
else
    AUTH_LOG=""
fi

capture_shell "logs" "auth.log tail"        "tail -50 $AUTH_LOG 2>/dev/null"
capture_shell "logs" "syslog tail"          "tail -30 /var/log/syslog 2>/dev/null"
capture_shell "logs" "kern.log tail"        "tail -20 /var/log/kern.log 2>/dev/null"
capture_shell "logs" "journalctl errors"    "journalctl -p err --no-pager -n 30 2>/dev/null"

# --- Smart analysis ---

if [ -z "$AUTH_LOG" ] || [ ! -r "$AUTH_LOG" ]; then
    # Try journalctl as fallback
    JC_AUTH=$(journalctl -u ssh -u sshd --no-pager 2>/dev/null | grep -c "Failed password")
    if [ "$JC_AUTH" -gt 0 ]; then
        add_finding "log.journal" "logs" "info" \
            "ℹ️ Using journalctl for SSH log analysis" \
            "$JC_AUTH failed SSH login attempts found in journal"
    else
        add_finding "log.noaccess" "logs" "info" \
            "ℹ️ Auth log not available" "Neither /var/log/auth.log nor /var/log/secure found - using journalctl fallback"
    fi
    end_section "logs"
    return 0 2>/dev/null || true
fi

# 1. Failed SSH login attempts
FAILED_SSH=$(grep -c "Failed password" "$AUTH_LOG" 2>/dev/null)
if [ "$FAILED_SSH" -gt 100 ]; then
    add_finding "log.ssh.brute" "logs" "critical" \
        "🚨 High volume of failed SSH login attempts: $FAILED_SSH" \
        "Likely a brute-force attack in progress - consider installing fail2ban"
elif [ "$FAILED_SSH" -gt 20 ]; then
    add_finding "log.ssh.some" "logs" "warning" \
        "🟡 $FAILED_SSH failed SSH login attempts" \
        "Suspicious activity - review the source IPs"
elif [ "$FAILED_SSH" -gt 0 ]; then
    add_finding "log.ssh.few" "logs" "info" \
        "ℹ️ $FAILED_SSH failed SSH attempt(s)" "Normal background noise for internet-facing hosts"
else
    add_finding "log.ssh.none" "logs" "ok" \
        "🟢 No failed SSH login attempts" "The auth log is clean"
fi

# 2. Top source IPs of failures
TOP_IPS=$(grep "Failed password" "$AUTH_LOG" 2>/dev/null | \
    grep -oE 'from [0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' | \
    sort | uniq -c | sort -rn | head -3 | \
    awk '{print $3"("$1"x)"}' | tr '\n' ' ')
if [ -n "$TOP_IPS" ]; then
    add_finding "log.ssh.ips" "logs" "info" \
        "🌐 Top failed SSH source IPs" "$TOP_IPS"
fi

# 3. sudo abuse (many failed sudo)
FAILED_SUDO=$(grep -c "sudo.*authentication failure" "$AUTH_LOG" 2>/dev/null)
if [ "$FAILED_SUDO" -gt 5 ]; then
    add_finding "log.sudo.fail" "logs" "warning" \
        "🟡 $FAILED_SUDO failed sudo attempts" \
        "May indicate a user trying to escalate without permission"
fi

# 4. Successful root logins
ROOT_LOGINS=$(grep -c "session opened for user root" "$AUTH_LOG" 2>/dev/null)
if [ "$ROOT_LOGINS" -gt 0 ]; then
    add_finding "log.root.logins" "logs" "info" \
        "🔑 Root session events: $ROOT_LOGINS" "Number of root sessions opened - review if unexpected"
fi

# 5. journalctl errors
JC_ERRORS=$(journalctl -p err --no-pager --since "24 hours ago" 2>/dev/null | wc -l)
if [ "$JC_ERRORS" -gt 50 ]; then
    add_finding "log.jc.errors" "logs" "warning" \
        "🟡 High error rate in journal: $JC_ERRORS in last 24h" \
        "Review system logs for repeated errors"
fi

# 6. New user creations from logs
NEW_USERS=$(grep -c "useradd\|adduser\[" "$AUTH_LOG" 2>/dev/null)
if [ "$NEW_USERS" -gt 0 ]; then
    add_finding "log.newuser" "logs" "info" \
        "👤 User creation events: $NEW_USERS" \
        "Users were created recently - verify all creations were intentional"
fi

end_section "logs"
