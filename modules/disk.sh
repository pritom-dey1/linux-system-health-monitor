#!/usr/bin/env bash
# ==============================================================================
# Module: Disk & Inode Usage
# ==============================================================================

run_disk() {
    print_section "DISK & STORAGE"

    printf "  ${C_BOLD}%-20s %-10s %-10s %-10s %-6s %-26s %s${C_RESET}\n" \
        "Mount" "Size" "Used" "Avail" "Use%" "Usage" "Status"

    local fs size used avail pct mount pct_num status bar
    while read -r fs size used avail pct mount; do
        [[ -z "$mount" ]] && continue
        pct_num="${pct%\%}"
        [[ "$pct_num" =~ ^[0-9]+$ ]] || continue

        status="$(evaluate_threshold "$pct_num" "$DISK_WARN_THRESHOLD" "$DISK_CRIT_THRESHOLD")"
        bar="$(draw_bar "$pct_num" "$status")"
        record_status "$status" "Disk ${mount}: ${pct} used (${used}/${size})"

        printf "  %-20s %-10s %-10s %-10s %-6s %b %b\n" \
            "$mount" "$size" "$used" "$avail" "$pct" "$bar" "$(status_badge "$status")"
    done < <(
        df -hP -x tmpfs -x devtmpfs -x squashfs -x overlay -x efivarfs 2>/dev/null | awk 'NR>1 {print $1, $2, $3, $4, $5, $6}'
    )

    # Check inode usage and only report issues or the highest mount
    local max_inode_pct=0 max_inode_mount="/" ipct ipct_num imount istatus
    while read -r ipct imount; do
        [[ -z "$imount" ]] && continue
        ipct_num="${ipct%\%}"
        [[ "$ipct_num" =~ ^[0-9]+$ ]] || continue
        if (( ipct_num > max_inode_pct )); then
            max_inode_pct="$ipct_num"
            max_inode_mount="$imount"
        fi
    done < <(
        df -iP -x tmpfs -x devtmpfs -x squashfs -x overlay -x efivarfs 2>/dev/null | awk 'NR>1 {print $5, $6}'
    )

    istatus="$(evaluate_threshold "$max_inode_pct" "$INODE_WARN_THRESHOLD" "$INODE_CRIT_THRESHOLD")"
    record_status "$istatus" "Highest inode usage (${max_inode_mount}): ${max_inode_pct}%"
    printf "\n"
    print_kv "Peak Inode Usage" "${max_inode_pct}% on ${max_inode_mount}" "$(status_badge "$istatus")"
}
