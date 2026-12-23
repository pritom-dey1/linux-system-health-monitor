#!/usr/bin/env bash
# ==============================================================================
# Terminal Color & Formatting Definitions
# ==============================================================================

init_colors() {
    local enable_color="${1:-true}"

    if [[ "$enable_color" == "true" && -t 1 && -z "${NO_COLOR:-}" ]]; then
        C_RESET='\033[0m'
        C_BOLD='\033[1m'
        C_DIM='\033[2m'
        C_RED='\033[0;31m'
        C_GREEN='\033[0;32m'
        C_YELLOW='\033[1;33m'
        C_BLUE='\033[0;34m'
        C_CYAN='\033[0;36m'
        C_WHITE='\033[1;37m'
        C_BG_GREEN='\033[42;30m'
        C_BG_YELLOW='\033[43;30m'
        C_BG_RED='\033[41;37m'
    else
        C_RESET=''
        C_BOLD=''
        C_DIM=''
        C_RED=''
        C_GREEN=''
        C_YELLOW=''
        C_BLUE=''
        C_CYAN=''
        C_WHITE=''
        C_BG_GREEN=''
        C_BG_YELLOW=''
        C_BG_RED=''
    fi
}

strip_ansi() {
    sed -r 's/\x1B\[[0-9;]*[mK]//g'
}
