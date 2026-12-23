#!/usr/bin/env bash
# ==============================================================================
# Module: System Information
# ==============================================================================

run_system_info() {
    print_section "SYSTEM INFORMATION"

    local hostname_val os_name kernel_ver arch uptime_val boot_time ip_addrs users_count timezone_val

    hostname_val="$(hostname 2>/dev/null || uname -n)"

    if [[ -r /etc/os-release ]]; then
        os_name="$(awk -F= '/^PRETTY_NAME=/{gsub(/"/, "", $2); print $2}' /etc/os-release)"
    else
        os_name="$(uname -o 2>/dev/null || echo 'Unknown Linux')"
    fi

    kernel_ver="$(uname -r)"
    arch="$(uname -m)"
    uptime_val="$(uptime -p 2>/dev/null | sed 's/^up //' || uptime)"
    boot_time="$(uptime -s 2>/dev/null || echo 'N/A')"
    ip_addrs="$(hostname -I 2>/dev/null | xargs || echo 'N/A')"
    users_count="$(who 2>/dev/null | wc -l | tr -d ' ')"
    timezone_val="$(date '+%Z (UTC%:z)')"

    print_kv "Hostname" "$hostname_val"
    print_kv "Operating System" "$os_name"
    print_kv "Kernel Version" "$kernel_ver"
    print_kv "Architecture" "$arch"
    print_kv "System Uptime" "$uptime_val"
    print_kv "Last Boot Time" "$boot_time"
    print_kv "IP Address(es)" "$ip_addrs"
    print_kv "Logged-in Users" "$users_count"
    print_kv "Timezone" "$timezone_val"
}
