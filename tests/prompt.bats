load test_helper

setup() {
    setup_test_env
}

# Запускает изолированный bash: source main.sh, собирает prompt и печатает PS1.
# env -i нужен, чтобы CFG_PROMPT_* и NO_GIT_PROMPT из текущей сессии не протекали.
run_prompt() {
    run env -i HOME="$TEST_HOME" PATH="$PATH" TERM=dumb "$@" \
        bash -c 'source "$1/config/main.sh"; prompt_build; printf "%s" "$PS1"' _ "$PROJECT_ROOT"
}

@test "prompt: по умолчанию user, host, path, git и две строки" {
    run_prompt
    [ "$status" -eq 0 ]
    [[ "$output" == *'\u'* ]]
    [[ "$output" == *'@\h'* ]]
    [[ "$output" == *'\w'* ]]
    [[ "$output" == *'__git_ps1'* ]]
    [[ "$output" == *'└─ $ ▶'* ]]
    [[ "$output" == *$'\n'* ]]
}

@test "prompt: CFG_PROMPT_MULTILINE=false убирает вторую строку" {
    run_prompt CFG_PROMPT_MULTILINE=false
    [ "$status" -eq 0 ]
    [[ "$output" != *$'\n'* ]]
    [[ "$output" == *'▶'* ]]
}

@test "prompt: CFG_PROMPT_SHOW_USER=false убирает \\u" {
    run_prompt CFG_PROMPT_SHOW_USER=false
    [ "$status" -eq 0 ]
    [[ "$output" != *'\u'* ]]
    [[ "$output" == *'\h'* ]]
}

@test "prompt: CFG_PROMPT_SHOW_HOST=false убирает \\h" {
    run_prompt CFG_PROMPT_SHOW_HOST=false
    [ "$status" -eq 0 ]
    [[ "$output" != *'\h'* ]]
    [[ "$output" == *'\u'* ]]
}

@test "prompt: CFG_PROMPT_SHOW_PATH=false убирает путь" {
    run_prompt CFG_PROMPT_SHOW_PATH=false
    [ "$status" -eq 0 ]
    [[ "$output" != *'\w'* ]]
    [[ "$output" != *'\W'* ]]
}

@test "prompt: CFG_PROMPT_PATH_STYLE=basename использует \\W" {
    run_prompt CFG_PROMPT_PATH_STYLE=basename
    [ "$status" -eq 0 ]
    [[ "$output" == *'\W'* ]]
    [[ "$output" != *'\w'* ]]
}

@test "prompt: NO_GIT_PROMPT=1 убирает git-часть" {
    run_prompt NO_GIT_PROMPT=1
    [ "$status" -eq 0 ]
    [[ "$output" != *'__git_ps1'* ]]
}

@test "prompt: CFG_PROMPT_SYMBOL попадает в PS1" {
    run_prompt CFG_PROMPT_SYMBOL='❯'
    [ "$status" -eq 0 ]
    [[ "$output" == *'❯'* ]]
}

@test "prompt: пустой CFG_PROMPT_SECOND_PREFIX допустим" {
    run_prompt CFG_PROMPT_SECOND_PREFIX=''
    [ "$status" -eq 0 ]
    [[ "$output" != *'└─ $ '* ]]
    [[ "$output" == *'▶'* ]]
}

@test "prompt: prompt_build можно переопределить в .bashrc_local" {
    cat >"$TEST_HOME/.bashrc_local" <<'EOF'
prompt_build() { PS1='CUSTOM-PROMPT'; }
EOF
    run_prompt
    [ "$status" -eq 0 ]
    [ "$output" = "CUSTOM-PROMPT" ]
}

@test "prompt: CFG_PROMPT_ENABLED=false оставляет fallback PS1 из .bashrc" {
    cp "$PROJECT_ROOT/.bashrc" "$TEST_HOME/.bashrc"
    run env -i HOME="$TEST_HOME" PATH="$PATH" TERM=dumb \
        BASH_SYNC_DIR="$PROJECT_ROOT/config" CFG_PROMPT_ENABLED=false \
        SSH_AUTH_SOCK=/dev/null \
        bash -i -c 'printf "%s" "$PS1"'
    [[ "$output" == *'\u@\h'* ]]
    [[ "$output" != *'└─'* ]]
}
