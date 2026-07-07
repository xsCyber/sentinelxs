#!/usr/bin/env bash
# ============================================================
# Check 03: Network & Listening Ports
# ============================================================

start_section "network" "sec_network"

capture_shell "network" "ss -tulpn"          "ss -tulpn 2>/dev/null"
capture_shell "network" "established"        "ss -tnp state established 2>/dev/null"
capture_shell "network" "listen on 0.0.0.0"  "ss -tulpn 2>/dev/null | grep '0\.0\.0\.0'"

LISTEN_ALL="$(ss -tulpn 2>/dev/null | grep -c '0\.0\.0\.0')"

declare -A RISKY_PORTS=(
    [21]="FTP - unencrypted"
    [23]="Telnet - unencrypted"
    [25]="SMTP"
    [110]="POP3 - unencrypted"
    [143]="IMAP - unencrypted"
    [445]="SMB"
    [3306]="MySQL"
    [3389]="RDP"
    [5432]="PostgreSQL"
    [6379]="Redis"
    [27017]="MongoDB"
)

FOUND_RISKY=0
while read -r line; do
    port="$(echo "$line" | grep -oE '0\.0\.0\.0:[0-9]+' | cut -d: -f2 | head -1)"
    [ -z "$port" ] && continue
    if [ -n "${RISKY_PORTS[$port]}" ]; then
        FOUND_RISKY=$((FOUND_RISKY + 1))
        add_finding "net.risky.$port" "network" "critical" \
            "🚨 Risky port exposed: $port (${RISKY_PORTS[$port]})" \
            "Port $port is listening on 0.0.0.0 and accessible from the network. Review if this exposure is necessary."
    fi
done < <(ss -tulpn 2>/dev/null | grep '0\.0\.0\.0')

if [ "$LISTEN_ALL" -eq 0 ]; then
    add_finding "net.listen.0" "network" "ok" \
        "🟢 No ports listening on 0.0.0.0" \
        "The host does not expose any service to the external network"
elif [ "$FOUND_RISKY" -eq 0 ]; then
    add_finding "net.listen.some" "network" "warning" \
        "🟡 $LISTEN_ALL port(s) listening on 0.0.0.0" \
        "No known risky ports found, but review each listener to ensure it is necessary"
fi

DNS_SERVERS="$(grep -oE 'nameserver [0-9.]+' /etc/resolv.conf 2>/dev/null | awk '{print $2}' | tr '\n' ' ')"
[ -n "$DNS_SERVERS" ] && add_finding "net.dns" "network" "info" "🌐 DNS servers in use" "$DNS_SERVERS"

GW="$(ip route show default 2>/dev/null | awk '{print $3}' | head -1)"
[ -n "$GW" ] && add_finding "net.gw" "network" "info" "🚪 Default gateway" "$GW"

end_section "network"
