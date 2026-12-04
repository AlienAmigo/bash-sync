load test_helper

setup() {
    setup_test_env
}

# Алиасы раскрываются на этапе разбора команды, поэтому тело теста bats
# их не видит — прогоняем сценарий в отдельном bash, как в helpers.bats

@test "aliases: stroybase ведёт в PROJECTS_ROOT, заданный после загрузки модулей" {
    # Воспроизводит порядок main.sh: модули загружены, PROJECTS_ROOT
    # переопределён позже в .bashrc_local — алиас должен видеть новое значение
    mkdir -p "$TEST_HOME/projects/stroybase"
    run bash -c 'shopt -s expand_aliases
        cd_safe() { cd "$1" || return 1; }
        source "$1/config/paths.sh"
        source "$1/config/aliases.sh"
        PROJECTS_ROOT="$2/projects"
        stroybase && pwd' _ "$PROJECT_ROOT" "$TEST_HOME"
    [ "$status" -eq 0 ]
    [ "$output" = "$TEST_HOME/projects/stroybase" ]
}

@test "aliases: mob ведёт в PROJECTS_ROOT, заданный после загрузки модулей" {
    mkdir -p "$TEST_HOME/projects/mptsus"
    run bash -c 'shopt -s expand_aliases
        cd_safe() { cd "$1" || return 1; }
        source "$1/config/paths.sh"
        source "$1/config/aliases.sh"
        PROJECTS_ROOT="$2/projects"
        mob && pwd' _ "$PROJECT_ROOT" "$TEST_HOME"
    [ "$status" -eq 0 ]
    [ "$output" = "$TEST_HOME/projects/mptsus" ]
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
