#!/usr/bin/env bash
# analyzer.sh — Smart analysis engine + Security Score
#
# Data model (associative arrays):
#   FINDINGS_SEV[id]     : critical | warning | ok | info
#   FINDINGS_TITLE[id]   : short title
#   FINDINGS_DETAIL[id]  : one-line explanation
#   FINDINGS_SECTION[id] : section key (e.g. "network")
#   SECTION_META[key]    : extra key=value metadata per section
#   SECTION_RAW[key]     : raw output attached to section
#
# Counters:
#   COUNT_CRITICAL, COUNT_WARNING, COUNT_OK, COUNT_INFO
#   SECURITY_SCORE (0-100)

declare -A FINDINGS_SEV
declare -A FINDINGS_TITLE
declare -A FINDINGS_DETAIL
declare -A FINDINGS_SECTION
declare -A SECTION_META
declare -A SECTION_RAW
declare -a FINDING_IDS
declare -a SECTION_ORDER

COUNT_CRITICAL=0
COUNT_WARNING=0
COUNT_OK=0
COUNT_INFO=0
SECURITY_SCORE=100

init_report_data() {
    COUNT_CRITICAL=0
    COUNT_WARNING=0
    COUNT_OK=0
    COUNT_INFO=0
}

# add_finding <id> <section> <severity> <title> <detail>
add_finding() {
    local id="$1" section="$2" sev="$3" title="$4" detail="$5"
    FINDINGS_SEV[$id]="$sev"
    FINDINGS_TITLE[$id]="$title"
    FINDINGS_DETAIL[$id]="$detail"
    FINDINGS_SECTION[$id]="$section"
    FINDING_IDS+=("$id")

    case "$sev" in
        critical) COUNT_CRITICAL=$((COUNT_CRITICAL + 1)) ;;
        warning)  COUNT_WARNING=$((COUNT_WARNING + 1)) ;;
        ok)       COUNT_OK=$((COUNT_OK + 1)) ;;
        info)     COUNT_INFO=$((COUNT_INFO + 1)) ;;
    esac
}

# set_section_meta <section> <key> <value>
set_section_meta() {
    SECTION_META["$1|$2"]="$3"
}

# get_section_meta <section> <key>
get_section_meta() {
    echo "${SECTION_META[$1|$2]}"
}

# start_section <key> <title_key>
start_section() {
    local key="$1" title_key="$2"
    SECTION_ORDER+=("$key")
    SECTION_META["$key|title"]="$(t "$title_key")"
    echo -e "${C_CYAN}[*] $(t scanning): $(t "$title_key")${C_RESET}"
}

# end_section <key>
end_section() {
    echo -e "${C_GREEN}[✓] $(t done): $(t "sec_$1" 2>/dev/null || echo "$1")${C_RESET}"
}

# append_raw <section> <text>
append_raw() {
    local section="$1"
    shift
    SECTION_RAW[$section]="${SECTION_RAW[$section]}$*
"
}

# capture_cmd <section> <label> <command...>
capture_cmd() {
    local section="$1" label="$2"
    shift 2
    append_raw "$section" "=== $label ==="
    local out
    out="$("$@" 2>&1)"
    append_raw "$section" "$out"
    append_raw "$section" ""
}

# capture_shell <section> <label> <shell_string>
capture_shell() {
    local section="$1" label="$2" cmd="$3"
    append_raw "$section" "=== $label ==="
    local out
    out="$(bash -c "$cmd" 2>&1)"
    append_raw "$section" "$out"
    append_raw "$section" ""
}

# compute_security_score
# Formula: 100 - (critical*15) - (warning*3)
compute_security_score() {
    local score=$((100 - COUNT_CRITICAL * 15 - COUNT_WARNING * 3))
    [ $score -lt 0 ] && score=0
    SECURITY_SCORE=$score
}
