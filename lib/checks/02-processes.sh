#!/usr/bin/env bash
# ============================================================
# Check 02: Running Processes
# Detects suspicious processes from temp dirs, hidden processes, high CPU
# ============================================================

start_section "processes" "sec_processes"

capture_shell "processes" "ps auxf (top 30)"          "ps auxf 2>/dev/null | head -30"
capture_shell "processes" "top CPU consumers"         "ps aux --sort=-%cpu 2>/dev/null | head -10"
capture_shell "processes" "top memory consumers"      "ps aux --sort=-%mem 2>/dev/null | head -10"
capture_shell "processes" "processes from temp dirs"  "ls -la /proc/*/exe 2>/dev/null | grep -E '/tmp|/dev/shm|/var/tmp'"

# --- Smart analysis ---

# 1. Processes running from /tmp, /dev/shm, /var/tmp (HIGH RISK)
SUSP_TEMP=$(ls -la /proc/*/exe 2>/dev/null | grep -E "/tmp|/dev/shm|/var/tmp" | wc -l)
if [ "$SUSP_TEMP" -gt 0 ]; then
    SUSP_LIST=$(ls -la /proc/*/exe 2>/dev/null | grep -E "/tmp|/dev/shm|/var/tmp" | awk '{print $NF}' | tr '\n' ' ')
    add_finding "proc.temp" "processes" "critical" \
        "🚨 $SUSP_TEMP process(es) running from temporary directories" \
        "Executables in /tmp, /dev/shm, or /var/tmp are highly suspicious. Paths: $SUSP_LIST"
else
    add_finding "proc.temp.clean" "processes" "ok" \
        "🟢 No processes from temporary directories" \
        "No executables found running from /tmp, /dev/shm, or /var/tmp"
fi

# 2. Processes with deleted binaries (common malware trick)
DELETED_BINS=$(ls -la /proc/*/exe 2>/dev/null | grep -c "(deleted)")
if [ "$DELETED_BINS" -gt 0 ]; then
    add_finding "proc.deleted" "processes" "critical" \
        "🚨 $DELETED_BINS process(es) running from deleted binaries" \
        "Processes whose executable file has been deleted are a classic malware technique to hide evidence"
fi

# 3. Total process count
TOTAL_PROC=$(ps aux 2>/dev/null | wc -l)
add_finding "proc.count" "processes" "info" \
    "📊 Total running processes" "$((TOTAL_PROC - 1)) processes currently active"

# 4. High CPU usage processes (> 80%)
HIGH_CPU=$(ps aux 2>/dev/null | awk 'NR>1 && $3>80 && $11!~/ps$/ && $11!~/awk$/ {print $11}' | head -3 | tr '\n' ' ')
if [ -n "$HIGH_CPU" ]; then
    add_finding "proc.highcpu" "processes" "warning" \
        "🟡 High CPU usage detected" \
        "Processes consuming >80% CPU: $HIGH_CPU"
fi

# 5. Processes without a controlling terminal that are not standard daemons
# (informational)
NOTTY=$(ps ax 2>/dev/null | awk '$2 == "?" {print}' | wc -l)
add_finding "proc.notty" "processes" "info" \
    "🔧 Background processes (no TTY)" \
    "$NOTTY processes without a controlling terminal (normal for daemons)"

end_section "processes"
