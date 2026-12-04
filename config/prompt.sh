#!/bin/bash
# Prompt configuration and builder.
# Загружается после git.sh (нужен __git_ps1) и до aliases.sh.
# .bashrc вызывает prompt_build() после .bashrc_local, поэтому функцию можно
# полностью переопределить в локальных настройках или личном оверлее.

# Значения по умолчанию. Для строк используем `-` (без двоеточия), чтобы
# можно было осознанно задать пустое значение, например CFG_PROMPT_SECOND_PREFIX=''.
CFG_PROMPT_ENABLED="${CFG_PROMPT_ENABLED:-true}"
CFG_PROMPT_MULTILINE="${CFG_PROMPT_MULTILINE:-true}"
CFG_PROMPT_SHOW_USER="${CFG_PROMPT_SHOW_USER:-true}"
CFG_PROMPT_SHOW_HOST="${CFG_PROMPT_SHOW_HOST:-true}"
CFG_PROMPT_SHOW_PATH="${CFG_PROMPT_SHOW_PATH:-true}"
CFG_PROMPT_PATH_STYLE="${CFG_PROMPT_PATH_STYLE:-short}"
CFG_PROMPT_SHOW_GIT="${CFG_PROMPT_SHOW_GIT:-true}"
CFG_PROMPT_SYMBOL="${CFG_PROMPT_SYMBOL-▶}"
CFG_PROMPT_SECOND_PREFIX="${CFG_PROMPT_SECOND_PREFIX-└─ \$ }"

# Собирает PS1 из CFG_PROMPT_* и цветов CL_*.
# Вызывается из .bashrc после загрузки конфига и .bashrc_local.
prompt_build() {
    [ "${CFG_PROMPT_ENABLED:-true}" = "true" ] || return 0
    # Без цветов собирать нечего: остаётся fallback PS1 из .bashrc.
    [ -n "${CL_RESET:-}" ] || return 0

    local ps1="" identity="" path_part="" git_part=""

    if [ "${CFG_PROMPT_SHOW_USER:-true}" = "true" ]; then
        identity="\[$CL_GREEN_BOLD_BRIGHT\]"'\u'
    fi
    if [ "${CFG_PROMPT_SHOW_HOST:-true}" = "true" ]; then
        if [ -n "$identity" ]; then
            identity+="\[$CL_GREEN_BRIGHT\]"'@\h'
        else
            identity="\[$CL_GREEN_BRIGHT\]"'\h'
        fi
    fi

    if [ "${CFG_PROMPT_SHOW_PATH:-true}" = "true" ]; then
        if [ "${CFG_PROMPT_PATH_STYLE:-short}" = "basename" ]; then
            path_part="\[$CL_WHITE\]"'\W'
        else
            path_part="\[$CL_WHITE\]"'\w'
        fi
    fi

    ps1="$identity"
    if [ -n "$path_part" ]; then
        [ -n "$ps1" ] && ps1+=" "
        ps1+="$path_part"
    fi

    # NO_GIT_PROMPT=1 остаётся совместимым и имеет приоритет над CFG_PROMPT_SHOW_GIT.
    if [ "${CFG_PROMPT_SHOW_GIT:-true}" = "true" ] && [ -z "${NO_GIT_PROMPT:-}" ]; then
        # Single quotes are intentional: __git_ps1 must run at prompt render time.
        # shellcheck disable=SC2016
        git_part="\[$CL_CYAN_BOLD_BRIGHT\]"'$(__git_ps1)'
        ps1+="$git_part"
    fi

    if [ "${CFG_PROMPT_MULTILINE:-true}" = "true" ]; then
        ps1+=$'\n'
        ps1+="\[$CL_GREEN\]${CFG_PROMPT_SECOND_PREFIX}${CFG_PROMPT_SYMBOL}\[$CL_WHITE_BRIGHT\] "
    else
        ps1+=" ${CFG_PROMPT_SYMBOL}\[$CL_WHITE_BRIGHT\] "
    fi

    PS1="$ps1"
}
