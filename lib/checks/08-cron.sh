#!/usr/bin/env bash
# ============================================================
# Check 08: Scheduled Tasks (cron + systemd timers)
# ============================================================

start_section "cron" "sec_cron"

capture_shell "cron" "/etc/crontab"           "cat /etc/crontab 2>/dev/null"
capture_shell "cron" "/etc/cron.d"            "ls -la /etc/cron.d/ 2>/dev/null && cat /etc/cron.d/* 2>/dev/null"
capture_shell "cron" "hourly / daily / etc"   "ls -la /etc/cron.hourly/ /etc/cron.daily/ /etc/cron.weekly/ /etc/cron.monthly/ 2>/dev/null"
capture_shell "cron" "user crontabs"          "for u in \$(cut -d: -f1 /etc/passwd); do echo \"--- \$u ---\"; crontab -u \"\$u\" -l 2>/dev/null; done"
capture_shell "cron" "at jobs"                "atq 2>/dev/null"

# --- Smart analysis ---

# 1. Cron jobs pointing to /tmp, /dev/shm, /var/tmp (very suspicious)
SUSP_CRON=$(cat /etc/crontab /etc/cron.d/* 2>/dev/null | grep -vE "^#|^$" | grep -E "/tmp/|/dev/shm/|/var/tmp/" | head -5)
if [ -n "$SUSP_CRON" ]; then
    add_finding "cron.temp" "cron" "critical" \
        "🚨 Cron jobs executing from temporary directories" \
        "Cron jobs referencing /tmp, /dev/shm, or /var/tmp are highly suspicious"
fi

# 2. Count total cron jobs
CRON_COUNT=$(cat /etc/crontab /etc/cron.d/* 2>/dev/null | grep -vE "^#|^$|SHELL=|PATH=|MAILTO=|HOME=" | wc -l)
add_finding "cron.count" "cron" "info" \
    "⏰ System cron jobs" "$CRON_COUNT job(s) in /etc/crontab and /etc/cron.d/"

# 3. User crontabs count
USER_CRON_TOTAL=0
for u in $(cut -d: -f1 /etc/passwd); do
    N=$(crontab -u "$u" -l 2>/dev/null | grep -vcE "^#|^$")
    USER_CRON_TOTAL=$((USER_CRON_TOTAL + N))
done
add_finding "cron.user" "cron" "info" \
    "👤 User cron entries" "$USER_CRON_TOTAL total entries across all users"

# 4. Cron jobs running every minute (persistence indicator)
MINUTE_CRON=$(cat /etc/crontab /etc/cron.d/* 2>/dev/null | grep -E "^\* \* \* \* \*|^\*/1 \* \* \* \*" | wc -l)
if [ "$MINUTE_CRON" -gt 0 ]; then
    add_finding "cron.minute" "cron" "warning" \
        "🟡 Cron jobs running every minute: $MINUTE_CRON" \
        "Jobs running every minute are unusual and may indicate persistence mechanisms"
fi

# 5. Downloading with wget/curl in cron (common in malware)
DL_CRON=$(cat /etc/crontab /etc/cron.d/* 2>/dev/null | grep -E "wget|curl" | grep -vE "^#" | head -3)
if [ -n "$DL_CRON" ]; then
    add_finding "cron.download" "cron" "warning" \
        "🟡 Cron jobs downloading files" \
        "Cron jobs using wget/curl may fetch malicious payloads - review carefully"
fi

# 6. at queue
AT_JOBS=$(atq 2>/dev/null | wc -l)
if [ "$AT_JOBS" -gt 0 ]; then
    add_finding "cron.at" "cron" "info" \
        "📅 'at' scheduled jobs" "$AT_JOBS one-time job(s) scheduled via atq"
fi

end_section "cron"
