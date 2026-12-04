load test_helper

setup() {
    setup_test_env
}

# Алиасы раскрываются на этапе разбора команды, поэтому тело теста bats
# их не видит — прогоняем сценарий в отдельном bash, как в helpers.bats

@test "aliases: work-алиасы не определены в ядре" {
    run bash -c 'source "$1/config/aliases.sh"; alias stroybase >/dev/null 2>&1 || echo absent' _ "$PROJECT_ROOT"
    [ "$status" -eq 0 ]
    [ "$output" = "absent" ]
}

@test "aliases: gupd обновляет через fetch и pull" {
    run bash -c 'source "$1/config/aliases.sh" && alias gupd' _ "$PROJECT_ROOT"
    [ "$status" -eq 0 ]
    [ "$output" = "alias gupd='git fetch && git pull'" ]
}

@test "aliases: edit-config вызывает edit_config" {
    run bash -c 'source "$1/config/aliases.sh" && alias edit-config' _ "$PROJECT_ROOT"
    [ "$status" -eq 0 ]
    [ "$output" = "alias edit-config='edit_config'" ]
}

@test "aliases: на macOS используется BSD-вариант ls" {
    run bash -c 'BASH_CONFIG_OS=macos; source "$1/config/aliases.sh"; alias ls' _ "$PROJECT_ROOT"
    [ "$status" -eq 0 ]
    [[ "$output" == *"ls -G"* ]]
}

@test "linux: apt-алиасы не создаются без apt" {
    run bash -c 'PATH=/nonexistent; source "$1/config/os/linux.sh"; alias update' _ "$PROJECT_ROOT"
    [ "$status" -ne 0 ]
}
