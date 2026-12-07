#! /usr/bin/env bash

run_net() {
    log "Setting up networking tools..."
    local tools=(socat wireshark netcat-openbsd ncat tshark tcpdump)

    select_tool "networking" "${tools[@]}" || return 1
    install_apt "${SELECTED_TOOLS[@]}"
}