#!/usr/bin/env bash
# ============================================================
# Check 06: Services & Daemons
# Detects failed services, exposed services, unusual daemons
# ============================================================

start_section "services" "sec_services"

capture_shell "services" "running services"  "systemctl list-units --type=service --state=running --no-pager 2>/dev/null | head -50"
capture_shell "services" "enabled services"  "systemctl list-unit-files --state=enabled --no-pager 2>/dev/null | head -30"
capture_shell "services" "failed services"   "systemctl --failed --no-pager 2>/dev/null"
capture_shell "services" "systemd timers"    "systemctl list-timers --no-pager 2>/dev/null | head -20"

# --- Smart analysis ---

# 1. Failed services (systemd)
FAILED_SVC=$(systemctl --failed --no-pager 2>/dev/null | grep -c "failed")
if [ "$FAILED_SVC" -gt 0 ]; then
    FAILED_LIST=$(systemctl --failed --no-pager 2>/dev/null | awk '/failed/ {print $2}' | tr '\n' ' ')
    add_finding "svc.failed" "services" "warning" \
        "🟡 $FAILED_SVC failed service(s)" \
        "Failed units may indicate misconfiguration or attack: $FAILED_LIST"
else
    add_finding "svc.failed.ok" "services" "ok" \
        "🟢 No failed services" "All systemd services are healthy"
fi

# 2. Count running services
RUNNING=$(systemctl list-units --type=service --state=running --no-pager 2>/dev/null | grep -c "\.service")
add_finding "svc.running" "services" "info" \
    "⚙️ Running services" "$RUNNING active service(s)"

# 3. Watch for known risky services
RISKY_SERVICES=("telnet.socket" "rsh.socket" "rlogin.socket" "vsftpd" "tftp.socket")
FOUND_RISKY=""
for svc in "${RISKY_SERVICES[@]}"; do
    if systemctl is-active "$svc" 2>/dev/null | grep -q "^active$"; then
        FOUND_RISKY="$FOUND_RISKY $svc"
    fi
done
if [ -n "$FOUND_RISKY" ]; then
    add_finding "svc.risky" "services" "critical" \
        "🚨 Insecure/legacy services running" \
        "The following services should be disabled:$FOUND_RISKY"
fi

# 4. Systemd timers (potential persistence)
TIMER_COUNT=$(systemctl list-timers --no-pager 2>/dev/null | grep -c "\.timer")
add_finding "svc.timers" "services" "info" \
    "⏰ Systemd timers" "$TIMER_COUNT timer(s) scheduled"

end_section "services"
