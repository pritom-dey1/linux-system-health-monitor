#!/usr/bin/env bash
# ==============================================================================
# Module: Memory & Swap Usage
# ==============================================================================

run_memory() {
    print_section "MEMORY & SWAP"

    local mem_total mem_used mem_avail mem_pct mem_status mem_bar
    local swap_total swap_used swap_pct swap_status swap_bar

    read -r mem_total mem_used mem_avail mem_pct < <(
        free -m | awk 'NR==2 {
            total=$2; used=$3; avail=$7;
            pct = (total > 0) ? (used / total) * 100 : 0;
            printf "%d %d %d %.1f\n", total, used, avail, pct;
        }'
    )

    mem_status="$(evaluate_threshold "$mem_pct" "$MEM_WARN_THRESHOLD" "$MEM_CRIT_THRESHOLD")"
    mem_bar="$(draw_bar "$mem_pct" "$mem_status")"
    record_status "$mem_status" "Memory usage: ${mem_pct}% (${mem_used}Mi / ${mem_total}Mi)"

    print_kv "RAM Usage" "${mem_used} MiB / ${mem_total} MiB (${mem_pct}%)" "${mem_bar} $(status_badge "$mem_status")"
    print_kv "RAM Available" "${mem_avail} MiB"

    read -r swap_total swap_used swap_pct < <(
        free -m | awk 'NR==3 {
            total=$2; used=$3;
            pct = (total > 0) ? (used / total) * 100 : 0;
            printf "%d %d %.1f\n", total, used, pct;
        }'
    )

    if (( swap_total > 0 )); then
        swap_status="$(evaluate_threshold "$swap_pct" "$SWAP_WARN_THRESHOLD" "$SWAP_CRIT_THRESHOLD")"
        swap_bar="$(draw_bar "$swap_pct" "$swap_status")"
        record_status "$swap_status" "Swap usage: ${swap_pct}% (${swap_used}Mi / ${swap_total}Mi)"
        print_kv "Swap Usage" "${swap_used} MiB / ${swap_total} MiB (${swap_pct}%)" "${swap_bar} $(status_badge "$swap_status")"
    else
        print_kv "Swap Usage" "Not configured" "$(status_badge "SKIP")"
    fi
}
