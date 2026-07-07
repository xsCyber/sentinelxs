#!/usr/bin/env bash
# i18n - English strings (fixed)

declare -A I18N

i18n_load() {
    I18N[scanning]="Scanning"
    I18N[done]="Done"
    I18N[sev_critical]="Critical"
    I18N[sev_warning]="Warning"
    I18N[sev_ok]="OK"
    I18N[sev_info]="Info"

    # Sections
    I18N[sec_system]="System Information"
    I18N[sec_processes]="Running Processes"
    I18N[sec_network]="Network & Ports"
    I18N[sec_firewall]="Firewall"
    I18N[sec_users]="Users & Privileges"
    I18N[sec_services]="Services"
    I18N[sec_files]="Sensitive Files"
    I18N[sec_cron]="Scheduled Tasks"
    I18N[sec_ssh]="SSH Configuration"
    I18N[sec_packages]="Packages"
    I18N[sec_kernel]="Kernel & Modules"
    I18N[sec_logs]="Security Logs"

    # Report labels
    I18N[report_title]="Security Audit Report"
    I18N[security_score]="Security Score"
    I18N[label_hostname]="Hostname"
    I18N[label_kernel]="Kernel"
    I18N[label_user]="User"
    I18N[label_date]="Date"
    I18N[label_uptime]="Uptime"
    I18N[search_placeholder]="Search the report..."
    I18N[export_pdf]="Export PDF"
    I18N[show_raw]="Show raw output"
    I18N[footer_note]="Read-only report — does not modify the system nor send data"
}

t() {
    echo "${I18N[$1]:-$1}"
}
