#!/usr/bin/env bash
# ==============================================================================
# Module: CPU & Load Average
# ==============================================================================

_get_cpu_usage() {
    local sample_sec="${CPU_SAMPLE_SECONDS:-1}"

    if [[ ! -r /proc/stat ]]; then
        echo "0.0"
        return
    fi

    local cpu1 user1 nice1 sys1 idle1 iowait1 irq1 softirq1 steal1
    local cpu2 user2 nice2 sys2 idle2 iowait2 irq2 softirq2 steal2

    read -r cpu1 user1 nice1 sys1 idle1 iowait1 irq1 softirq1 steal1 _ < /proc/stat
    sleep "$sample_sec"
    read -r cpu2 user2 nice2 sys2 idle2 iowait2 irq2 softirq2 steal2 _ < /proc/stat

    awk -v u1="$user1" -v n1="$nice1" -v s1="$sys1" -v i1="$idle1" -v io1="$iowait1" -v ir1="$irq1" -v si1="$softirq1" -v st1="$steal1" \
        -v u2="$user2" -v n2="$nice2" -v s2="$sys2" -v i2="$idle2" -v io2="$iowait2" -v ir2="$irq2" -v si2="$softirq2" -v st2="$steal2" \
        'BEGIN {
            idle_prev = i1 + io1;
            idle_curr = i2 + io2;
            non_idle_prev = u1 + n1 + s1 + ir1 + si1 + st1;
            non_idle_curr = u2 + n2 + s2 + ir2 + si2 + st2;
            total_diff = (idle_curr + non_idle_curr) - (idle_prev + non_idle_prev);
            idle_diff = idle_curr - idle_prev;
            if (total_diff <= 0) {
                printf "0.0";
            } else {
                printf "%.1f", ((total_diff - idle_diff) / total_diff) * 100;
            }
        }'
}

run_cpu() {
    print_section "CPU & LOAD AVERAGE"

    local cpu_model cores cpu_usage cpu_status cpu_bar
    local load1 load5 load15 load_warn load_crit load_status

    if [[ -r /proc/cpuinfo ]]; then
        cpu_model="$(awk -F: '/model name/{sub(/^[ \t]+/, "", $2); print $2; exit}' /proc/cpuinfo)"
    fi
    cpu_model="${cpu_model:-Unknown CPU}"

    if command_exists nproc; then
        cores="$(nproc)"
    else
        cores="$(grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo 1)"
    fi

    cpu_usage="$(_get_cpu_usage)"
    cpu_status="$(evaluate_threshold "$cpu_usage" "$CPU_WARN_THRESHOLD" "$CPU_CRIT_THRESHOLD")"
    cpu_bar="$(draw_bar "$cpu_usage" "$cpu_status")"
    record_status "$cpu_status" "CPU usage: ${cpu_usage}% (warn=${CPU_WARN_THRESHOLD}%, crit=${CPU_CRIT_THRESHOLD}%)"

    read -r load1 load5 load15 _ < /proc/loadavg
    load_warn="$(awk -v c="$cores" -v m="$LOAD_WARN_MULTIPLIER" 'BEGIN { printf "%.2f", c * m }')"
    load_crit="$(awk -v c="$cores" -v m="$LOAD_CRIT_MULTIPLIER" 'BEGIN { printf "%.2f", c * m }')"
    load_status="$(evaluate_threshold "$load1" "$load_warn" "$load_crit")"
    record_status "$load_status" "Load average (1m): ${load1} (warn=${load_warn}, crit=${load_crit})"

    print_kv "CPU Model" "$cpu_model"
    print_kv "CPU Cores" "$cores"
    print_kv "CPU Usage" "${cpu_usage}%" "${cpu_bar} $(status_badge "$cpu_status")"
    print_kv "Load Avg (1/5/15m)" "${load1} / ${load5} / ${load15}" "$(status_badge "$load_status")"
}
