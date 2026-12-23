#!/usr/bin/env bash
# ==============================================================================
# Structured Logging Utilities
# ==============================================================================

_write_log() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp="$(date '+%Y-%m-%d %H:%M:%S')"

    if [[ -n "${LOG_FILE:-}" ]]; then
        mkdir -p "$(dirname "$LOG_FILE")" 2>/dev/null || true
        printf "[%s] [%-5s] %s\n" "$timestamp" "$level" "$message" >> "$LOG_FILE" 2>/dev/null || true
    fi
}

log_info()  { _write_log "INFO"  "$1"; }
log_warn()  { _write_log "WARN"  "$1"; }
log_error() { _write_log "ERROR" "$1"; }
