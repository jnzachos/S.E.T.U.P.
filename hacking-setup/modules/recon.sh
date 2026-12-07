#! /usr/bin/env bash

run_recon() {
    log "Setting up reconnaissance tools..."
    local tools=(nmap whatweb gobuster ffuf SecLists)
    local apt_tools=()
    local tool
    local install_seclists=false

    select_tool "reconnaissance" "${tools[@]}" || return 1

    for tool in "${SELECTED_TOOLS[@]}"; do
        if [[ "$tool" == "SecLists" ]]; then
            install_seclists=true
        else
            apt_tools+=("$tool")
        fi
    done

    install_apt "${apt_tools[@]}"
    if [[ "$install_seclists" == true ]]; then
        install_git https://github.com/danielmiessler/SecLists.git /usr/share/seclists
    fi
}
