#!/usr/bin/env bash
# ==============================================================================
# Common Helper Functions
# ==============================================================================

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

ensure_dirs() {
    mkdir -p "$LOG_DIR" "$REPORT_DIR"
}

print_banner() {
    local version="${1:-1.0.0}"
    local timestamp
    timestamp="$(date '+%Y-%m-%d %H:%M:%S %Z')"

    printf "%b\n" "${C_CYAN}${C_BOLD}==============================================================================${C_RESET}"
    printf "%b\n" "${C_WHITE}${C_BOLD}                    LINUX SYSTEM HEALTH MONITOR  v${version}${C_RESET}"
    printf "%b\n" "${C_DIM}                    Generated: ${timestamp}${C_RESET}"
    printf "%b\n" "${C_CYAN}${C_BOLD}==============================================================================${C_RESET}"
}

print_section() {
    local title="$1"
    printf "\n%b\n" "${C_BLUE}${C_BOLD}▸ ${title}${C_RESET}"
    printf "%b\n" "${C_DIM}------------------------------------------------------------------------------${C_RESET}"
}

print_kv() {
    local key="$1"
    local value="$2"
    local extra="${3:-}"
    if [[ -n "$extra" ]]; then
        printf "  ${C_BOLD}%-22s${C_RESET} : %s  %b\n" "$key" "$value" "$extra"
    else
        printf "  ${C_BOLD}%-22s${C_RESET} : %s\n" "$key" "$value"
    fi
}

# Compare two floats: returns 0 if $1 >= $2, 1 otherwise
float_ge() {
    awk -v a="$1" -v b="$2" 'BEGIN { exit !(a >= b) }'
}

# Return status string: OK | WARN | CRIT
evaluate_threshold() {
    local value="$1"
    local warn="$2"
    local crit="$3"

    if float_ge "$value" "$crit"; then
        echo "CRIT"
    elif float_ge "$value" "$warn"; then
        echo "WARN"
    else
        echo "OK"
    fi
}

# Draw a colored ASCII progress bar for a percentage value (0-100)
draw_bar() {
    local percent="$1"
    local status="${2:-OK}"
    local width="${BAR_WIDTH:-24}"
    local filled empty bar color i

    filled="$(awk -v p="$percent" -v w="$width" 'BEGIN {
        n = int((p / 100) * w + 0.5);
        if (n < 0) n = 0;
        if (n > w) n = w;
        print n;
    }')"
    empty=$(( width - filled ))

    case "$status" in
        CRIT) color="$C_RED" ;;
        WARN) color="$C_YELLOW" ;;
        *)    color="$C_GREEN" ;;
    esac

    bar=""
    for (( i = 0; i < filled; i++ )); do bar+="█"; done
    for (( i = 0; i < empty; i++ )); do bar+="░"; done

    printf "%b[%s]%b" "$color" "$bar" "$C_RESET"
}

status_badge() {
    local status="$1"
    case "$status" in
        OK)   printf "%b[OK]%b"   "$C_GREEN"  "$C_RESET" ;;
        WARN) printf "%b[WARN]%b" "$C_YELLOW" "$C_RESET" ;;
        CRIT) printf "%b[CRIT]%b" "$C_RED"    "$C_RESET" ;;
        SKIP) printf "%b[SKIP]%b" "$C_DIM"    "$C_RESET" ;;
        *)    printf "[%s]" "$status" ;;
    esac
}

record_status() {
    local status="$1"
    local message="$2"

    case "$status" in
        WARN)
            WARN_COUNT=$(( WARN_COUNT + 1 ))
            log_warn "$message"
            ;;
        CRIT)
            CRIT_COUNT=$(( CRIT_COUNT + 1 ))
            log_error "$message"
            ;;
        OK)
            log_info "$message"
            ;;
    esac
}

print_summary() {
    local overall="HEALTHY"
    local badge_color="$C_BG_GREEN"

    if (( CRIT_COUNT > 0 )); then
        overall="CRITICAL"
        badge_color="$C_BG_RED"
    elif (( WARN_COUNT > 0 )); then
        overall="WARNING"
        badge_color="$C_BG_YELLOW"
    fi

    printf "\n%b\n" "${C_CYAN}${C_BOLD}==============================================================================${C_RESET}"
    printf "  ${C_BOLD}OVERALL HEALTH STATUS${C_RESET} : %b %s %b   (Warnings: %b%d%b | Critical: %b%d%b)\n" \
        "$badge_color" "$overall" "$C_RESET" \
        "$C_YELLOW" "$WARN_COUNT" "$C_RESET" \
        "$C_RED" "$CRIT_COUNT" "$C_RESET"
    printf "%b\n" "${C_CYAN}${C_BOLD}==============================================================================${C_RESET}"
}
