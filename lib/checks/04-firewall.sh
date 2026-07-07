#!/usr/bin/env bash
# ============================================================
# Check 04: Firewall
# ============================================================

start_section "firewall" "sec_firewall"

capture_shell "firewall" "ufw status"    "ufw status verbose 2>/dev/null"
capture_shell "firewall" "iptables"      "iptables -L -n -v 2>/dev/null"
capture_shell "firewall" "nftables"      "nft list ruleset 2>/dev/null"
capture_shell "firewall" "ufw enabled?"  "systemctl is-enabled ufw.service 2>/dev/null"

FW_STATUS="none"
FW_DETAIL=""

if ufw status 2>/dev/null | grep -q "Status: active"; then
    FW_STATUS="active"
    FW_DETAIL="UFW is active and enforcing rules"
elif [ -n "$(nft list ruleset 2>/dev/null)" ]; then
    FW_STATUS="active"
    FW_DETAIL="nftables rules are loaded"
elif iptables -S 2>/dev/null | grep -qvE "^-P (INPUT|FORWARD|OUTPUT) ACCEPT$"; then
    FW_STATUS="active"
    FW_DETAIL="Custom iptables rules are in place"
elif systemctl is-enabled ufw.service 2>/dev/null | grep -q "enabled"; then
    FW_STATUS="probable"
    FW_DETAIL="UFW service is enabled at boot but current status could not be verified"
fi

case "$FW_STATUS" in
    active)
        add_finding "fw.active" "firewall" "ok" \
            "🛡️ Firewall is active" "$FW_DETAIL"
        ;;
    probable)
        add_finding "fw.probable" "firewall" "warning" \
            "⚠️ Firewall status unclear" "$FW_DETAIL"
        ;;
    none)
        add_finding "fw.none" "firewall" "critical" \
            "🚨 No active firewall detected" \
            "Neither UFW, iptables, nor nftables have active rules. The host is exposed to the network."
        ;;
esac

end_section "firewall"
