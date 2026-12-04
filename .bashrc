# ~/.bashrc: executed by bash(1) for non-login shells.
# ============================================================================
# SECTION 1: BASIC SHELL SETTINGS
# ============================================================================

# If not running interactively, don't do anything
case $- in
*i*) ;;
*) return ;;
esac

# History configuration
HISTCONTROL=ignoreboth # Don't save duplicate lines or lines starting with space
shopt -s histappend    # Append to history file instead of overwriting
HISTSIZE=1000          # Number of commands in memory
HISTFILESIZE=2000      # Number of commands in history file

# Shell behavior
shopt -s checkwinsize # Update LINES/COLUMNS after each command
# shopt -s globstar              # Enable ** pattern matching (uncomment if needed)

# Lesspipe for non-text files
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# ============================================================================
# SECTION 2: TERMINAL AND PROMPT SETTINGS
# ============================================================================

# Debian chroot indicator
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# Color prompt detection
color_prompt=
case "$TERM" in
xterm-color | *-256color) color_prompt=yes ;;
esac

# Force color prompt if requested
if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
        color_prompt=yes
    else
        color_prompt=
    fi
fi

# Default prompt (fallback if modular config fails)
if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# Terminal window title
case "$TERM" in
xterm* | rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# ============================================================================
# SECTION 3: SYSTEM TOOLS AND EXTERNAL DEPENDENCIES
# ============================================================================

# nvm (Node Version Manager) - must load before any Node.js commands
export NVM_DIR="$HOME/.nvm"
# shellcheck source=/dev/null
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" # Load nvm
# shellcheck source=/dev/null
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # Load nvm completions

# JetBrains IDE VM options
___MY_VMOPTIONS_SHELL_FILE="${HOME}/.jetbrains.vmoptions.sh"
if [ -f "${___MY_VMOPTIONS_SHELL_FILE}" ]; then
    # shellcheck source=/dev/null
    . "${___MY_VMOPTIONS_SHELL_FILE}"
fi

# Bash completion
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        # shellcheck source=/dev/null
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        # shellcheck source=/dev/null
        . /etc/bash_completion
    fi
fi

# ============================================================================
# SECTION 4: PATH CONFIGURATION
# ============================================================================

# Global npm packages
export PATH="${PATH}:${HOME}/.npm-packages"

# Android Studio SDK
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$PATH:$ANDROID_HOME/emulator"
export PATH="$PATH:$ANDROID_HOME/platform-tools"

# ============================================================================
# SECTION 5: MODULAR CONFIGURATION LOADER
# ============================================================================

# Разрешает symlink на каталог конфигурации переносимо:
# BSD/macOS readlink не поддерживает -f, поэтому используем cd + pwd -P.
_resolve_config_dir() {
    local dir="$1"
    if [ -L "$dir" ]; then
        (cd "$dir" 2>/dev/null && pwd -P) || printf '%s\n' "$dir"
    else
        printf '%s\n' "$dir"
    fi
}

# Check if we're in development mode (config in project folder)
# BASH_SYNC_DEV_DIR может указывать как на корень репозитория, так и на config/.
# Без переменной ищем репозиторий в типовых расположениях. Dev-режим включается,
# только когда shell стартует внутри директории репозитория (в т.ч. из подкаталогов).
DEV_CONFIG_DIR=""
DEV_REPO_DIR=""
if [ -n "${BASH_SYNC_DEV_DIR:-}" ]; then
    if [ -f "$BASH_SYNC_DEV_DIR/config/main.sh" ]; then
        DEV_REPO_DIR="$BASH_SYNC_DEV_DIR"
        DEV_CONFIG_DIR="$DEV_REPO_DIR/config"
    elif [ -f "$BASH_SYNC_DEV_DIR/main.sh" ]; then
        DEV_CONFIG_DIR="$BASH_SYNC_DEV_DIR"
        DEV_REPO_DIR="$(dirname "$DEV_CONFIG_DIR")"
    fi
else
    for candidate in "$HOME/bash-sync" "$HOME/Projects/bash-sync"; do
        if [ -f "$candidate/config/main.sh" ]; then
            DEV_REPO_DIR="$candidate"
            DEV_CONFIG_DIR="$candidate/config"
            break
        fi
    done
fi

# Приводим пути к физическим: shell мог стартовать через symlink-путь.
if [ -n "$DEV_REPO_DIR" ]; then
    DEV_REPO_DIR="$(cd "$DEV_REPO_DIR" 2>/dev/null && pwd -P)" || DEV_REPO_DIR=""
fi
if [ -n "$DEV_CONFIG_DIR" ]; then
    DEV_CONFIG_DIR="$(cd "$DEV_CONFIG_DIR" 2>/dev/null && pwd -P)" || DEV_CONFIG_DIR=""
fi

dev_mode=false
if [ -n "$DEV_CONFIG_DIR" ] && [ -n "$DEV_REPO_DIR" ]; then
    case "$(pwd -P)/" in
    "$DEV_REPO_DIR"/*) dev_mode=true ;;
    esac
fi

# Каталог рантайм-конфигурации; переопределяется через env
# (для тестов и нестандартных установок)
BASH_SYNC_DIR="${BASH_SYNC_DIR:-$HOME/.bash-sync}"
if [ "$dev_mode" = true ]; then
    # Development mode: load from project directory
    export BASH_CONFIG_DEBUG=true
    export CONFIG_DIR="$DEV_CONFIG_DIR"
    # shellcheck source=/dev/null
    source "$CONFIG_DIR/main.sh"
    echo -e "${CL_YELLOW}[DEV] Loaded config from: $DEV_CONFIG_DIR${CL_RESET}"

elif [ -f "$BASH_SYNC_DIR/main.sh" ]; then
    # Production mode: load from ~/.bash-sync
    CONFIG_DIR="$BASH_SYNC_DIR"
    CONFIG_DIR="$(_resolve_config_dir "$CONFIG_DIR")"
    # shellcheck source=/dev/null
    source "$CONFIG_DIR/main.sh"

elif [ -f ~/config/main.sh ]; then
    # Fallback: устаревшее расположение конфигурации (до переезда на ~/.bash-sync).
    # Грузим как раньше, чтобы старая установка не сломалась после git pull,
    # но предупреждаем о необходимости миграции
    CONFIG_DIR="$HOME/config"
    CONFIG_DIR="$(_resolve_config_dir "$CONFIG_DIR")"
    # shellcheck source=/dev/null
    source "$CONFIG_DIR/main.sh"
    echo -e "\033[1;33m[WARN] Обнаружен устаревший путь ~/config. Запустите scripts/update.sh из репозитория bash-sync для миграции на ~/.bash-sync\033[0m"

elif [ -f ~/.bash_config ]; then
    # Legacy configuration (backward compatibility)
    # shellcheck source=/dev/null
    source ~/.bash_config
    echo -e "\033[0;33m[LEGACY] Using old .bash_config format\033[0m"
fi

# Служебные переменные и функция нужны только во время выбора конфигурации
unset dev_mode DEV_CONFIG_DIR DEV_REPO_DIR
unset -f _resolve_config_dir

# ============================================================================
# SECTION 6: FINAL PROMPT SETUP (AFTER CONFIG LOAD)
# ============================================================================

# Build PS1 after config is loaded to use color variables
# This ensures $CL_* variables are available if colors.sh was loaded
if [ -n "${BASH_CONFIG_LOADED:-}" ] && [ "$BASH_CONFIG_LOADED" = "true" ]; then
    # Only setup fancy PS1 if config was loaded successfully
    SYMBOL_ARROW='▶'

    # Check if color variables are available
    if [ -n "${CL_RESET:-}" ] && [ -n "${CL_GREEN_BOLD_BRIGHT:-}" ]; then
        # Build PS1 with colors from config
        # Git branch in prompt unless disabled via NO_GIT_PROMPT=1 in .bashrc_local
        # Color codes are wrapped in \[ \] so readline excludes them from the
        # prompt length calculation (otherwise line wrapping breaks)
        GIT_PART=""
        if [ -z "${NO_GIT_PROMPT:-}" ]; then
            # Single quotes are intentional: __git_ps1 must run at prompt render time
            # shellcheck disable=SC2016
            GIT_PART="\[$CL_CYAN_BOLD_BRIGHT\]"'$(__git_ps1)'
        fi

        PS1_2STRINGS="\[$CL_GREEN_BOLD_BRIGHT\]"'\u'"\[$CL_GREEN_BRIGHT\]"'@\h '"\[$CL_WHITE\]"'\w'"$GIT_PART"
        PS1_2STRINGS+=$'\n'
        PS1_2STRINGS+="\[$CL_GREEN\]"'└─ $ '"$SYMBOL_ARROW""\[$CL_WHITE_BRIGHT\]"' '

        PS1=$PS1_2STRINGS
    fi
fi

# ============================================================================
# SECTION 7: FALLBACK SETTINGS (if config fails to load)
# ============================================================================

# If config didn't load, set minimal essential aliases
if [ -z "${BASH_CONFIG_LOADED:-}" ] || [ "$BASH_CONFIG_LOADED" != "true" ]; then
    # Essential aliases only
    alias ls='ls --color=auto'
    alias ll='ls -alF'
    alias la='ls -A'
    alias l='ls -CF'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'

    # Basic path for dircolors
    if [ -x /usr/bin/dircolors ]; then
        # SC2015: классическая конструкция из стандартного .bashrc Debian
        # shellcheck disable=SC2015
        test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    fi
fi

# ============================================================================
# SECTION 8: SSH-AGENT
# ============================================================================
# Reuse an existing agent; start a new one only if none is running
if [ -z "$SSH_AUTH_SOCK" ]; then
    eval "$(ssh-agent -s)" >/dev/null
fi

# Add keys only if the agent has none loaded yet
ssh-add -l &>/dev/null
if [ $? -eq 1 ]; then
    for key in ~/.ssh/*.pub; do
        [ -e "$key" ] || continue
        private_key="${key%.*}"
        if [ -f "$private_key" ]; then
            ssh-add "$private_key" &>/dev/null
        fi
    done
fi

# Show agent pid and loaded keys (no key contents)
if ssh-add -l &>/dev/null; then
    [ -n "$SSH_AGENT_PID" ] && echo "Agent pid $SSH_AGENT_PID"
    for key in ~/.ssh/*.pub; do
        [ -e "$key" ] || continue
        private_key="${key%.*}"
        comment="$(awk '{print $3; exit}' "$key" 2>/dev/null)"
        if [ -n "$comment" ]; then
            echo -e "${CL_WHITE_BOLD}ssh-key added:${CL_RESET} $private_key ($comment)"
        else
            echo "ssh-key added: $private_key"
        fi
    done
fi

# ============================================================================
# END OF .bashrc
# ============================================================================
