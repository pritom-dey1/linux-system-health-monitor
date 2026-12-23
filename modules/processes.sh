#!/usr/bin/env bash
# ==============================================================================
# Module: Processes & Top Resource Consumers
# ==============================================================================

run_processes() {
    print_section "PROCESSES"

    local top_n="${TOP_PROCESS_COUNT:-5}"
    local total_procs zombie_procs zombie_status

    total_procs="$(ps -e --no-headers 2>/dev/null | wc -l | tr -d ' ')"
    zombie_procs="$(ps -eo stat= 2>/dev/null | awk '$1 ~ /^Z/ {count++} END {print count+0}')"

    if (( zombie_procs > 5 )); then
        zombie_status="CRIT"
    elif (( zombie_procs > 0 )); then
        zombie_status="WARN"
    else
        zombie_status="OK"
    fi
    record_status "$zombie_status" "Zombie processes: ${zombie_procs}"

    print_kv "Total Processes" "$total_procs"
    print_kv "Zombie Processes" "$zombie_procs" "$(status_badge "$zombie_status")"

    printf "\n  ${C_BOLD}Top %d Processes by CPU:${C_RESET}\n" "$top_n"
    printf "  ${C_DIM}%-8s %-10s %-7s %-7s %s${C_RESET}\n" "PID" "USER" "%CPU" "%MEM" "COMMAND"
    ps -eo pid=,user=,%cpu=,%mem=,comm= --sort=-%cpu 2>/dev/null | head -n "$top_n" | \
        awk '{printf "  %-8s %-10s %-7s %-7s %s\n", $1, $2, $3, $4, $5}'

    printf "\n  ${C_BOLD}Top %d Processes by Memory:${C_RESET}\n" "$top_n"
    printf "  ${C_DIM}%-8s %-10s %-7s %-7s %s${C_RESET}\n" "PID" "USER" "%MEM" "%CPU" "COMMAND"
    ps -eo pid=,user=,%mem=,%cpu=,comm= --sort=-%mem 2>/dev/null | head -n "$top_n" | \
        awk '{printf "  %-8s %-10s %-7s %-7s %s\n", $1, $2, $3, $4, $5}'
}
