#!/usr/bin/env bash
# ============================================================
# SentinelXS - Linux Security Audit Tool
# Version: 1.0.0
# License: MIT
# ============================================================

set -o pipefail

# -------- Paths --------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$SCRIPT_DIR/lib"
CHECKS_DIR="$LIB_DIR/checks"

# -------- Fixed configuration --------
LANG_MODE="en"
THEME="cyberpunk"
MODE="full"
FORMAT="html"
OUTPUT_DIR=""

# -------- Load libraries --------
source "$LIB_DIR/colors.sh"
source "$LIB_DIR/i18n.sh"
source "$LIB_DIR/report.sh"
source "$LIB_DIR/analyzer.sh"

# -------- Parse arguments --------
usage() {
    cat <<EOF
${C_CYAN}SentinelXS${C_RESET} - Linux Security Audit Tool v1.0.0

Usage: sudo $0 [OPTIONS]

Options:
  -m, --mode <quick|full>          Scan depth (default: full)
  -f, --format <html|json|txt|all> Output format (default: html)
  -o, --output <dir>               Output directory
  -h, --help                       Show this help

Examples:
  sudo $0                          # Full HTML report
  sudo $0 -m quick                 # Quick scan
  sudo $0 -f all                   # All formats (HTML + JSON + TXT)

Note: This tool requires root privileges. Run with sudo.
EOF
    exit 0
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -m|--mode)    MODE="$2"; shift 2 ;;
        -f|--format)  FORMAT="$2"; shift 2 ;;
        -o|--output)  OUTPUT_DIR="$2"; shift 2 ;;
        -h|--help)    usage ;;
        *) echo "Unknown option: $1"; usage ;;
    esac
done

# -------- Load language (English fixed) --------
i18n_load "en"

# -------- Root check (MANDATORY) --------
if [[ $EUID -ne 0 ]]; then
    echo ""
    echo -e "${C_RED}╔══════════════════════════════════════════════════════════════╗${C_RESET}"
    echo -e "${C_RED}║  [!] ERROR: Root privileges required                         ║${C_RESET}"
    echo -e "${C_RED}║      SentinelXS must be run with sudo for accurate results   ║${C_RESET}"
    echo -e "${C_RED}╚══════════════════════════════════════════════════════════════╝${C_RESET}"
    echo ""
    echo -e "${C_YELLOW}    Please run:  ${C_CYAN}sudo $0${C_RESET}"
    echo ""
    exit 1
fi

# -------- Detect real user (the one who invoked sudo) --------
REAL_USER="${SUDO_USER:-$USER}"
REAL_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"
[ -z "$REAL_HOME" ] && REAL_HOME="/home/$REAL_USER"

# -------- Setup output --------
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
[ -z "$OUTPUT_DIR" ] && OUTPUT_DIR="$REAL_HOME/Desktop/SentinelXS-$TIMESTAMP"
mkdir -p "$OUTPUT_DIR/raw"

# -------- Banner --------
print_banner() {
    echo -e "${C_GREEN}"
    cat <<'EOF'
  ____             _   _            _ __  ______
 / ___|  ___ _ __ | |_(_)_ __   ___| |\ \/ / ___|
 \___ \ / _ \ '_ \| __| | '_ \ / _ \ | \  /\___ \
  ___) |  __/ | | | |_| | | | |  __/ | /  \ ___) |
 |____/ \___|_| |_|\__|_|_| |_|\___|_|/_/\_\____/
EOF
    echo -e "${C_RESET}"
    echo -e "${C_CYAN}  Linux Security Audit Tool  |  v1.0.0${C_RESET}"
    echo -e "${C_MUTED}  Host: $(hostname)  |  Kernel: $(uname -r)  |  $(date '+%Y-%m-%d %H:%M:%S')${C_RESET}"
    echo -e "${C_MUTED}  Invoked by: $REAL_USER  |  Output: $OUTPUT_DIR${C_RESET}"
    echo ""
}

# -------- Init report data --------
init_report_data
print_banner

# -------- Run checks --------
CHECK_FILES=(
    "01-system.sh"
    "02-processes.sh"
    "03-network.sh"
    "04-firewall.sh"
    "05-users.sh"
    "06-services.sh"
    "07-files.sh"
    "08-cron.sh"
    "09-ssh.sh"
    "10-packages.sh"
    "11-kernel.sh"
    "12-logs.sh"
)

if [ "$MODE" = "quick" ]; then
    CHECK_FILES=(
        "01-system.sh"
        "03-network.sh"
        "04-firewall.sh"
        "05-users.sh"
        "09-ssh.sh"
    )
fi

for check in "${CHECK_FILES[@]}"; do
    if [ -f "$CHECKS_DIR/$check" ]; then
        source "$CHECKS_DIR/$check"
    fi
done

# -------- Generate reports --------
echo ""
echo -e "${C_BLUE}[*] Generating report(s)...${C_RESET}"

case "$FORMAT" in
    html)  generate_html_report ;;
    json)  generate_json_report ;;
    txt)   generate_txt_report ;;
    all)   generate_html_report; generate_json_report; generate_txt_report ;;
esac

# -------- Compute score --------
compute_security_score

# -------- Fix ownership so real user can read/edit the files --------
if [ -n "$REAL_USER" ] && [ "$REAL_USER" != "root" ]; then
    chown -R "$REAL_USER:$REAL_USER" "$OUTPUT_DIR" 2>/dev/null
fi

# -------- Summary --------
echo ""
echo -e "${C_GREEN}╔══════════════════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_GREEN}║                ✅  Scan Completed Successfully              ║${C_RESET}"
echo -e "${C_GREEN}╚══════════════════════════════════════════════════════════════╝${C_RESET}"
echo ""
echo -e "  📊 Security Score: ${C_CYAN}${SECURITY_SCORE}/100${C_RESET}"
echo -e "  🔴 Critical: ${COUNT_CRITICAL}   🟡 Warning: ${COUNT_WARNING}   🟢 OK: ${COUNT_OK}   🔵 Info: ${COUNT_INFO}"
echo ""
echo -e "  📁 Report directory: ${C_YELLOW}$OUTPUT_DIR${C_RESET}"
if [ "$FORMAT" = "html" ] || [ "$FORMAT" = "all" ]; then
    echo -e "  🌐 HTML report: ${C_YELLOW}$OUTPUT_DIR/report.html${C_RESET}"
fi
echo ""

# -------- Auto-open HTML as the real (non-root) user --------
if [ "$FORMAT" = "html" ] || [ "$FORMAT" = "all" ]; then
    HTML_FILE="$OUTPUT_DIR/report.html"
    if [ -n "$REAL_USER" ] && [ "$REAL_USER" != "root" ] && [ -f "$HTML_FILE" ]; then
        REAL_UID="$(id -u "$REAL_USER" 2>/dev/null)"
        if [ -n "$REAL_UID" ]; then
            # Open the report as the real user in their own session
            sudo -u "$REAL_USER" \
                DISPLAY="${DISPLAY:-:0}" \
                XDG_RUNTIME_DIR="/run/user/$REAL_UID" \
                DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$REAL_UID/bus" \
                xdg-open "$HTML_FILE" >/dev/null 2>&1 &
        fi
    fi
fi
