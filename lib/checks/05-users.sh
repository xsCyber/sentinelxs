#!/usr/bin/env bash
# ============================================================
# Check 05: Users & Privileges
# Detects: multiple UID 0, empty passwords, sudoers, active sessions
# ============================================================

start_section "users" "sec_users"

capture_shell "users" "/etc/passwd"           "cat /etc/passwd"
capture_shell "users" "UID 0 accounts"        "awk -F: '(\$3 == 0) {print \$1}' /etc/passwd"
capture_shell "users" "users with sudo"       "grep -E '^sudo|^wheel|^admin' /etc/group 2>/dev/null"
capture_shell "users" "sudoers file"          "grep -v '^#' /etc/sudoers 2>/dev/null | grep -v '^$'"
capture_shell "users" "sudoers.d"             "ls -la /etc/sudoers.d/ 2>/dev/null && cat /etc/sudoers.d/* 2>/dev/null"
capture_shell "users" "current sessions"      "who"
capture_shell "users" "last 20 logins"        "last -20 2>/dev/null"
capture_shell "users" "failed logins"         "lastb -10 2>/dev/null || echo 'lastb requires root'"

# --- Smart analysis ---

# 1. Multiple UID 0 accounts (should only be root)
UID0_ACCOUNTS=$(awk -F: '($3 == 0) {print $1}' /etc/passwd | tr '\n' ' ')
UID0_COUNT=$(echo "$UID0_ACCOUNTS" | wc -w)
if [ "$UID0_COUNT" -gt 1 ]; then
    add_finding "usr.uid0.multi" "users" "critical" \
        "🚨 Multiple accounts with UID 0 detected" \
        "Only 'root' should have UID 0. Found: $UID0_ACCOUNTS"
elif [ "$UID0_COUNT" -eq 1 ] && [ "$(echo "$UID0_ACCOUNTS" | tr -d ' ')" = "root" ]; then
    add_finding "usr.uid0.ok" "users" "ok" \
        "🟢 Only 'root' has UID 0" "No unauthorized privileged accounts detected"
fi

# 2. Accounts with empty password fields in /etc/shadow
if [ -r /etc/shadow ]; then
    EMPTY_PASS=$(awk -F: '($2 == "" ) {print $1}' /etc/shadow | tr '\n' ' ')
    if [ -n "$EMPTY_PASS" ]; then
        add_finding "usr.empty.pass" "users" "critical" \
            "🚨 Account(s) with empty passwords" \
            "The following accounts can log in without a password: $EMPTY_PASS"
    else
        add_finding "usr.empty.pass.ok" "users" "ok" \
            "🟢 No accounts with empty passwords" "All accounts require authentication"
    fi

    # 3. Accounts with password never expires - only check accounts with valid shell (real users)
    OLD_PASS=""
    while IFS=: read -r user _ uid _ _ _ shell; do
        # Only real users: UID >= 1000, has valid shell (not nologin/false)
        if [ "$uid" -ge 1000 ] 2>/dev/null && ! echo "$shell" | grep -qE '(nologin|false|sync)$'; then
            AGE=$(awk -F: -v u="$user" '$1==u {print $5}' /etc/shadow 2>/dev/null)
            if [ -z "$AGE" ] || [ "$AGE" -gt 365 ] 2>/dev/null; then
                OLD_PASS="$OLD_PASS $user"
            fi
        fi
    done < /etc/passwd
    if [ -n "$OLD_PASS" ]; then
        add_finding "usr.pass.old" "users" "warning" \
            "🟡 Real user accounts with weak password aging" \
            "Password never expires or > 365 days:$OLD_PASS"
    fi
fi

# 4. Human users (UID >= 1000, excluding nobody)
HUMAN_USERS=$(awk -F: '($3 >= 1000 && $3 < 65534) {print $1}' /etc/passwd | tr '\n' ' ')
HUMAN_COUNT=$(echo "$HUMAN_USERS" | wc -w)
add_finding "usr.human" "users" "info" \
    "👥 Human user accounts: $HUMAN_COUNT" "$HUMAN_USERS"

# 5. Users with sudo/wheel/admin group membership
SUDO_USERS=$(getent group sudo 2>/dev/null | cut -d: -f4)
[ -z "$SUDO_USERS" ] && SUDO_USERS=$(getent group wheel 2>/dev/null | cut -d: -f4)
if [ -n "$SUDO_USERS" ]; then
    add_finding "usr.sudo" "users" "info" \
        "🔑 Users with sudo access" "$SUDO_USERS"
fi

# 6. NOPASSWD in sudoers (dangerous)
NOPASSWD=$(grep -rhE 'NOPASSWD' /etc/sudoers /etc/sudoers.d/ 2>/dev/null | grep -v '^#' | head -3)
if [ -n "$NOPASSWD" ]; then
    add_finding "usr.nopasswd" "users" "warning" \
        "🟡 NOPASSWD sudo rules detected" \
        "Rules allowing sudo without password prompt exist. Review carefully."
fi

# 7. Active login sessions
SESSIONS=$(who | wc -l)
if [ "$SESSIONS" -gt 0 ]; then
    SESS_INFO=$(who | awk '{print $1"@"$2}' | tr '\n' ' ')
    add_finding "usr.sessions" "users" "info" \
        "🖥️ Active sessions: $SESSIONS" "$SESS_INFO"
fi

# 8. Recent failed login attempts
FAILED=$(lastb -20 2>/dev/null | grep -vE '^btmp|^$' | wc -l)
if [ "$FAILED" -gt 10 ]; then
    add_finding "usr.failed.high" "users" "warning" \
        "🟡 High number of failed login attempts" \
        "$FAILED failed attempts in recent logs - possible brute-force attack"
elif [ "$FAILED" -gt 0 ]; then
    add_finding "usr.failed.some" "users" "info" \
        "ℹ️ Recent failed login attempts" "$FAILED failed login attempt(s) in the log"
fi

end_section "users"
