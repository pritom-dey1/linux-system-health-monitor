#!/usr/bin/env bash
# ==============================================================================
# Module: Systemd Services Health
# ==============================================================================

run_services() {
    print_section "CRITICAL SERVICES"

    if ! command_exists systemctl || [[ ! -d /run/systemd/system ]]; then
        print_kv "Service Manager" "systemd not active on this host" "$(status_badge "SKIP")"
        return
    fi

    local services="${MONITOR_SERVICES:-}"
    if [[ -z "$services" ]]; then
        print_kv "Services" "None configured in monitor.conf" "$(status_badge "SKIP")"
        return
    fi

    local svc load_state active_state status
    for svc in $services; do
        load_state="$(systemctl show -p LoadState --value "${svc}.service" 2>/dev/null || echo 'not-found')"
        if [[ "$load_state" != "loaded" ]]; then
            print_kv "$svc" "Not installed" "$(status_badge "SKIP")"
            continue
        fi

        active_state="$(systemctl is-active "${svc}.service" 2>/dev/null || echo 'inactive')"
        if [[ "$active_state" == "active" ]]; then
            status="OK"
        else
            status="CRIT"
        fi

        record_status "$status" "Service ${svc}: ${active_state}"
        print_kv "$svc" "$active_state" "$(status_badge "$status")"
    done
}
