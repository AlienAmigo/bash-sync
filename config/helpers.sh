#!/bin/bash
# ============================================================================
# HELPERS FUNCTIONS
# ============================================================================

# Function to check if directory exists
dir_exists() {
    if [ -d "$1" ]; then
        return 0
    else
        echo -e "$MSG_NO_SUCH_FOLDER: $1" >&2
        return 1
    fi
}

# Function to validate and cd to directory
cd_safe() {
    if dir_exists "$1"; then
        cd "$1" || return 1
        if [ "${CFG_IS_LOG_ON:-false}" == "true" ]; then
            echo -e "$MSG_SUCCESS: Changed to $(pwd)"
        fi
        return 0
    fi
    return 1
}

# Function to load OS-specific config
load_os_config() {
    local os="$1"
    local config_file="$HOME/.bash_config_$os"

    if [ -f "$config_file" ]; then
        # shellcheck source=/dev/null
        source "$config_file"
        echo -e "$MSG_LOADED: OS-specific config for $os"
    fi
}

# Function to show current paths
# Пути вычисляются функциями из paths.sh в момент вызова,
# чтобы видеть актуальный PROJECTS_ROOT (в т.ч. переопределённый в .bashrc_local)
paths() {
    local work_dir learning_dir exercises_dir
    work_dir="$(work_root)"
    learning_dir="$(learning_root)"
    exercises_dir="$(exercises_root)"

    echo -e "${CL_BLUE}=== Current Paths ===${CL_RESET}"
    echo -e "Projects Root: ${CL_RESET}${PROJECTS_ROOT}${CL_RESET}"
    echo -e "Work:          ${CL_YELLOW}${work_dir}${CL_RESET}"
    echo -e "Learning:      ${CL_CYAN}${learning_dir}${CL_RESET}"
    echo -e "Exercises:     ${CL_PURPLE}${exercises_dir}${CL_RESET}"

    # Existence check
    echo -e "\n${CL_BLUE}=== Existence Check ===${CL_RESET}"
    [ -d "$PROJECTS_ROOT" ] && echo -e "✓ Projects Root" || echo -e "✗ Projects Root"
    [ -d "$work_dir" ] && echo -e "✓ Work" || echo -e "✗ Work"
    [ -d "$learning_dir" ] && echo -e "✓ Learning" || echo -e "✗ Learning"
}

# Function to reload bash config
reload() {
    echo -e "${CL_CYAN}Reloading bash configuration...${CL_RESET}"
    if [ -f ~/.bashrc ]; then
        # shellcheck source=/dev/null
        source ~/.bashrc
        echo -e "${CL_GREEN}Configuration reloaded${CL_RESET}"
    else
        echo -e "${CL_RED}Error: ~/.bashrc not found${CL_RESET}"
        return 1
    fi
}

# Function to edit configuration
# Путь к main.sh берём из CONFIG_DIR (выставляет main.sh при загрузке) —
# работает и для ~/.bash-sync, и для устаревшего ~/config в переходный период
edit_config() {
    local editor="${EDITOR:-nano}"
    local main_sh="${CONFIG_DIR:-$HOME/.bash-sync}/main.sh"
    if [ -f ~/.bashrc_local ]; then
        $editor ~/.bashrc_local
    elif [ -f "$main_sh" ]; then
        $editor "$main_sh"
    else
        $editor ~/.bashrc
    fi
}

# Test bash settings
bash_test() {
    echo "BASH_CONFIG_LOADED: $BASH_CONFIG_LOADED"
    echo "PROJECTS_ROOT: $PROJECTS_ROOT"
    type pro
    type gs
    paths
}
