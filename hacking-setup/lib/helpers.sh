#!/usr/bin/env bash
 
log()  { echo -e "\e[1;32m[+]\e[0m $*"; }
info() { echo -e "\e[1;34m[i]\e[0m $*"; } 
warn() { echo -e "\e[1;33m[!]\e[0m $*"; }
err()  { echo -e "\e[1;31m[-]\e[0m $*" >&2; }


# Prompts for tool choices, sets SELECTED_TOOLS 
select_tool() {
    local category="$1"
    shift
    local -a tools=("$@")
    local -a choices=() selected_tools=()
    local choice tool selected_choice existing index=1 all_choice none_choice duplicate valid matched

    if (( ${#tools[@]} == 0 )); then
        err "No tools configured for $category"
        return 1
    fi

    # Menu
    printf 'Which %s tool(s) do you need?\n' "$category"
    for tool in "${tools[@]}"; do
        printf '%d. %s\n' "$index" "$tool"
        index=$((index + 1))
    done
    all_choice="$index"
    printf '%d. all\n' "$all_choice"
    none_choice=$((index + 1))
    printf '%d. none\n' "$none_choice"

    while true; do
        printf '%sSelect numbers (e.g. 1 3 or 1,3), or type all/none: %s' "$COLOR_BOLD" "$COLOR_RESET"
        if ! IFS= read -r choice; then
            err "No selection received for $category tools"
            return 1
        fi

        # Accept both space and comma-separated selections
        choice="${choice//,/ }"
        read -r -a choices <<< "$choice"

        # Handle all or none
        if (( ${#choices[@]} == 1 )); then
            if [[ "${choices[0]}" == "all" || "${choices[0]}" == "$all_choice" ]]; then
                SELECTED_TOOLS=("${tools[@]}")
                return 0
            fi
            if [[ "${choices[0]}" == "none" || "${choices[0]}" == "$none_choice" ]]; then
                SELECTED_TOOLS=()
                return 0
            fi
        fi

        # Resolve valid indices, discard duplicates, and return selected names
        valid=true
        selected_tools=()
        for selected_choice in "${choices[@]}"; do
            index=1
            matched=false
            for tool in "${tools[@]}"; do
                if [[ "$selected_choice" == "$index" ]]; then
                    matched=true
                    duplicate=false
                    for existing in "${selected_tools[@]}"; do
                        if [[ "$existing" == "$tool" ]]; then
                            duplicate=true
                            break
                        fi
                    done
                    if [[ "$duplicate" == false ]]; then
                        selected_tools+=("$tool")
                    fi
                    break
                fi
                index=$((index + 1))
            done

            if [[ "$matched" == false ]]; then
                valid=false
                break
            fi
        done

        if [[ "$valid" == true && ${#selected_tools[@]} -gt 0 ]]; then
            SELECTED_TOOLS=("${selected_tools[@]}")
            return 0
        fi

        warn "Invalid selection. Use menu numbers separated by spaces or commas, or choose all or none."
    done
}


install_apt() {
    local pkg
    local to_install=()

    for pkg in "$@"; do
        if dpkg-query -s "$pkg" &>/dev/null; then
            info "$pkg already installed, skipping"
        else
            to_install+=("$pkg")
        fi
    done

    if (( ${#to_install[@]} == 0 )); then
        return 0
    fi

    log "Installing ${to_install[*]}..."
    if ! sudo apt-get install -qy "${to_install[@]}" 2>/dev/null; then
        err "Failed to install ${to_install[*]}"
        return 1
    fi
}

install_git() {
    local repo_url="$1"
    local dest="$2"

    if [[ -d "$dest" ]]; then
        info "$(basename "$dest") already cloned at $dest, skipping"
        return
    fi

    log "Cloning $(basename "$dest")..."
    if ! sudo git clone "$repo_url" "$dest"; then
        err "Failed to clone $repo_url"
        return 1
    fi
}

print_banner() {
    echo -e "\033[1;32m"
    cat << "EOF"
                                  ,----,                                   
                                ,/   .`|                     ,-.----.      
  .--.--.          ,---,.     ,`   .'  :                     \    /  \     
 /  /    '.      ,'  .' |   ;    ;     /           ,--,      |   :    \    
|  :  /`. /    ,---.'   | .'___,/    ,'          ,'_ /|      |   |  .\ :   
;  |  |--`     |   |   .' |    :     |      .--. |  | :      .   :  |: |   
|  :  ;_       :   :  |-, ;    |.';  ;    ,'_ /| :  . |      |   |   \ :   
 \  \    `.    :   |  ;/| `----'  |  |    |  ' | |  . .      |   : .   /   
  `----.   \   |   :   .'     '   :  ;    |  | ' |  | |      ;   | |`-'    
  __ \  \  |   |   |  |-,     |   |  '    :  | | :  ' ;      |   | ;       
 /  /`--'  /   '   :  ;/|     '   :  |    |  ; ' |  | '      :   ' |       
'--'.     /___ |   |    \ ___ ;   |.'___  :  | : ;  ; | ___  :   : : ___   
  `--'---'/  .\|   :   .'/  .\'---' /  .\ '  :  `--'   Y  .\ |   | :/  .\  
          \  ; |   | ,'  \  ; |     \  ; |:  ,      .-.|  ; |`---'.|\  ; | 
           `--"`----'     `--"       `--"  `--`----'    `--"   `---` `--" 
                                                                                                                                                                                                                                                                                                                               
EOF
    echo -e "\033[0m"
}
