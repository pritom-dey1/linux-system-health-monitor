#!/usr/bin/env bash
# ==============================================================================
# Linux System Health Monitor
# A modular, production-ready system health monitoring CLI for Linux.
# ==============================================================================

set -euo pipefail

VERSION="1.0.0"

# Resolve script directory even when invoked via symlink or another directory
SOURCE="${BASH_SOURCE[0]}"
while [[ -h "$SOURCE" ]]; do
    DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"
    SOURCE="$(readlink "$SOURCE")"
    [[ "$SOURCE" != /* ]] && SOURCE="${DIR}/${SOURCE}"
done
BASE_DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"

# Default runtime options
CONFIG_FILE="${BASE_DIR}/config/monitor.conf"
SAVE_REPORT=false
QUIET_MODE=false
FORCE_NO_COLOR=false
SELECTED_MODULE=""

# Health counters
WARN_COUNT=0
CRIT_COUNT=0
TMP_OUT=""

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Linux System Health Monitor v${VERSION}
Checks system info, CPU/load, memory/swap, disk/inodes, network, processes, and services.

Options:
  -r, --report          Save a plain-text report to the reports/ directory
  -m, --module <name>   Run a single module only:
                        system_info | cpu | memory | disk | network | processes | services
  -c, --config <path>   Use a custom configuration file
  -q, --quiet           Suppress console output (useful for cron with --report)
      --no-color        Disable ANSI color output
  -v, --version         Show version information
  -h, --help            Show this help message

Exit Codes:
  0  Healthy (no warnings or critical alerts)
  1  Warning (one or more warning alerts detected)
  2  Critical (one or more critical alerts detected)
  3  Usage or configuration error

Examples:
  ./monitor.sh
  ./monitor.sh --report
  ./monitor.sh --module disk
  ./monitor.sh --report --quiet
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -r|--report)
                SAVE_REPORT=true
                shift
                ;;
            -m|--module)
                if [[ -z "${2:-}" ]]; then
                    echo "Error: --module requires a module name." >&2
                    exit 3
                fi
                SELECTED_MODULE="$2"
                shift 2
                ;;
            -c|--config)
                if [[ -z "${2:-}" ]]; then
                    echo "Error: --config requires a file path." >&2
                    exit 3
                fi
                CONFIG_FILE="$2"
                shift 2
                ;;
            -q|--quiet)
                QUIET_MODE=true
                shift
                ;;
            --no-color)
                FORCE_NO_COLOR=true
                shift
                ;;
            -v|--version)
                echo "Linux System Health Monitor v${VERSION}"
                exit 0
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                echo "Error: Unknown option '$1'" >&2
                echo "Run '$(basename "$0") --help' for usage." >&2
                exit 3
                ;;
        esac
    done
}

load_dependencies() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        echo "Error: Configuration file not found: $CONFIG_FILE" >&2
        exit 3
    fi

    # shellcheck source=config/monitor.conf
    source "$CONFIG_FILE"

    # shellcheck source=utils/colors.sh
    source "${BASE_DIR}/utils/colors.sh"
    # shellcheck source=utils/logger.sh
    source "${BASE_DIR}/utils/logger.sh"
    # shellcheck source=utils/helpers.sh
    source "${BASE_DIR}/utils/helpers.sh"

    local module
    for module in system_info cpu memory disk network processes services; do
        # shellcheck disable=SC1090
        source "${BASE_DIR}/modules/${module}.sh"
    done

    ensure_dirs

    local color_enabled="${ENABLE_COLOR:-true}"
    if [[ "$FORCE_NO_COLOR" == "true" || "$QUIET_MODE" == "true" ]]; then
        color_enabled="false"
    fi
    init_colors "$color_enabled"
}

run_checks() {
    print_banner "$VERSION"
    log_info "===== Health check started (module=${SELECTED_MODULE:-all}) ====="

    if [[ -n "$SELECTED_MODULE" ]]; then
        case "$SELECTED_MODULE" in
            system_info) run_system_info ;;
            cpu)         run_cpu ;;
            memory)      run_memory ;;
            disk)        run_disk ;;
            network)     run_network ;;
            processes)   run_processes ;;
            services)    run_services ;;
            *)
                echo "Error: Unknown module '${SELECTED_MODULE}'." >&2
                echo "Valid modules: system_info, cpu, memory, disk, network, processes, services" >&2
                exit 3
                ;;
        esac
    else
        run_system_info
        run_cpu
        run_memory
        run_disk
        run_network
        run_processes
        run_services
    fi

    print_summary
    log_info "===== Health check completed (warnings=${WARN_COUNT}, critical=${CRIT_COUNT}) ====="
}

main() {
    parse_args "$@"
    load_dependencies

    if [[ "$SAVE_REPORT" == "true" ]]; then
        local report_file
        report_file="${REPORT_DIR}/health_report_$(date '+%Y%m%d_%H%M%S').txt"
        TMP_OUT="$(mktemp)"
        trap '[[ -n "${TMP_OUT:-}" ]] && rm -f "$TMP_OUT"' EXIT

        run_checks > "$TMP_OUT"
        strip_ansi < "$TMP_OUT" > "$report_file"

        if [[ "$QUIET_MODE" == "false" ]]; then
            cat "$TMP_OUT"
            printf "\n  ${C_GREEN}Report saved:${C_RESET} %s\n" "$report_file"
        fi
        log_info "Saved health report to ${report_file}"
    elif [[ "$QUIET_MODE" == "true" ]]; then
        run_checks >/dev/null
    else
        run_checks
    fi

    if (( CRIT_COUNT > 0 )); then
        exit 2
    elif (( WARN_COUNT > 0 )); then
        exit 1
    else
        exit 0
    fi
}

main "$@"
