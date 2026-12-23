#!/usr/bin/env bash
# ==============================================================================
# Module: Network Connectivity & Interfaces
# ==============================================================================

run_network() {
    print_section "NETWORK"

    local gateway dns_servers listen_ports ping_target ping_timeout net_status

    if command_exists ip; then
        gateway="$(ip route show default 2>/dev/null | awk '/default/{print $3 " (" $5 ")"; exit}')"
    fi
    gateway="${gateway:-N/A}"

    if [[ -r /etc/resolv.conf ]]; then
        dns_servers="$(awk '/^nameserver/{printf "%s ", $2}' /etc/resolv.conf | xargs)"
    fi
    dns_servers="${dns_servers:-N/A}"

    if command_exists ss; then
        listen_ports="$(ss -tulnH 2>/dev/null | wc -l | tr -d ' ')"
    else
        listen_ports="N/A"
    fi

    print_kv "Default Gateway" "$gateway"
    print_kv "DNS Server(s)" "$dns_servers"
    print_kv "Listening Ports" "$listen_ports"

    if command_exists ip; then
        local iface ip_addr
        while read -r iface ip_addr; do
            [[ -z "$iface" || "$iface" == "lo" ]] && continue
            print_kv "Interface (${iface})" "$ip_addr"
        done < <(ip -4 -o addr show 2>/dev/null | awk '{print $2, $4}')
    fi

    ping_target="${PING_TARGET:-1.1.1.1}"
    ping_timeout="${PING_TIMEOUT:-2}"

    if command_exists ping; then
        if ping -c 1 -W "$ping_timeout" "$ping_target" >/dev/null 2>&1; then
            net_status="OK"
            print_kv "Internet (${ping_target})" "Reachable" "$(status_badge "$net_status")"
            log_info "Network connectivity to ${ping_target}: reachable"
        else
            net_status="WARN"
            print_kv "Internet (${ping_target})" "Unreachable (offline or ICMP blocked)" "$(status_badge "$net_status")"
            record_status "$net_status" "Network connectivity check to ${ping_target} failed"
        fi
    else
        print_kv "Internet (${ping_target})" "ping command unavailable" "$(status_badge "SKIP")"
    fi
}
