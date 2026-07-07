#!/usr/bin/env bash
# ============================================================
# Check 10: Packages & Updates
# ============================================================

start_section "packages" "sec_packages"

capture_shell "packages" "installed count"     "dpkg -l 2>/dev/null | grep -c '^ii'"
capture_shell "packages" "last installed (20)" "grep ' install ' /var/log/dpkg.log 2>/dev/null | tail -20"
capture_shell "packages" "last upgraded (20)"  "grep ' upgrade ' /var/log/dpkg.log 2>/dev/null | tail -20"
capture_shell "packages" "held packages"       "apt-mark showhold 2>/dev/null"

# --- Smart analysis ---

# 1. Total packages
PKG_COUNT=$(dpkg -l 2>/dev/null | grep -c "^ii")
if [ "$PKG_COUNT" -gt 0 ]; then
    add_finding "pkg.count" "packages" "info" \
        "📦 Installed packages" "$PKG_COUNT package(s) installed via dpkg"
fi

# 2. Available updates (apt-get)
if command -v apt-get >/dev/null 2>&1; then
    UPDATES=$(apt-get -s upgrade 2>/dev/null | grep -c "^Inst")
    SEC_UPDATES=$(apt-get -s upgrade 2>/dev/null | grep "^Inst" | grep -ci security)

    if [ "$SEC_UPDATES" -gt 0 ]; then
        add_finding "pkg.sec.updates" "packages" "critical" \
            "🚨 $SEC_UPDATES security update(s) pending" \
            "Run 'apt update && apt upgrade' to apply security patches"
    elif [ "$UPDATES" -gt 20 ]; then
        add_finding "pkg.updates.many" "packages" "warning" \
            "🟡 $UPDATES package updates available" \
            "System is behind on updates - schedule an upgrade"
    elif [ "$UPDATES" -gt 0 ]; then
        add_finding "pkg.updates.some" "packages" "info" \
            "ℹ️ $UPDATES package update(s) available" \
            "Minor updates pending"
    else
        add_finding "pkg.updates.ok" "packages" "ok" \
            "🟢 All packages up to date" "No pending updates"
    fi
fi

# 3. Last installation activity
LAST_INSTALL=$(grep " install " /var/log/dpkg.log 2>/dev/null | tail -1 | awk '{print $1, $2, $4}')
if [ -n "$LAST_INSTALL" ]; then
    add_finding "pkg.last" "packages" "info" \
        "🕒 Last package installed" "$LAST_INSTALL"
fi

# 4. Held packages (may block security updates)
HELD=$(apt-mark showhold 2>/dev/null | wc -l)
if [ "$HELD" -gt 0 ]; then
    HELD_LIST=$(apt-mark showhold 2>/dev/null | tr '\n' ' ')
    add_finding "pkg.held" "packages" "warning" \
        "🟡 $HELD package(s) are held back" \
        "Held packages may block security updates: $HELD_LIST"
fi

# 5. Snap / Flatpak (for full picture)
if command -v snap >/dev/null 2>&1; then
    SNAP_COUNT=$(snap list 2>/dev/null | tail -n +2 | wc -l)
    [ "$SNAP_COUNT" -gt 0 ] && add_finding "pkg.snap" "packages" "info" \
        "📦 Snap packages" "$SNAP_COUNT snap(s) installed"
fi

if command -v flatpak >/dev/null 2>&1; then
    FLAT_COUNT=$(flatpak list --app 2>/dev/null | wc -l)
    [ "$FLAT_COUNT" -gt 0 ] && add_finding "pkg.flatpak" "packages" "info" \
        "📦 Flatpak apps" "$FLAT_COUNT flatpak app(s) installed"
fi

end_section "packages"
