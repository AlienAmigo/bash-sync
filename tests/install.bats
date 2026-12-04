load test_helper

setup() {
    setup_test_env
}

@test "install: успешно завершается на чистой системе" {
    run_script install.sh
    [ "$status" -eq 0 ]
}

@test "install: создаёт ~/.bash-sync со всеми модулями и не создаёт ~/config" {
    run_script install.sh
    [ -f "$TEST_HOME/.bash-sync/main.sh" ]
    [ -f "$TEST_HOME/.bash-sync/aliases.sh" ]
    [ -f "$TEST_HOME/.bash-sync/os/linux.sh" ]
    [ -f "$TEST_HOME/.bash-sync/os/windows.sh" ]
    [ -f "$TEST_HOME/.bash-sync/os/macos.sh" ]
    [ ! -e "$TEST_HOME/config" ]
}

@test "install: копирует .bashrc из репозитория" {
    run_script install.sh
    cmp -s "$TEST_HOME/.bashrc" "$TEST_REPO/.bashrc"
}

@test "install: создаёт шаблон .bashrc_local" {
    run_script install.sh
    [ -f "$TEST_HOME/.bashrc_local" ]
    grep -q "NOT synced via git" "$TEST_HOME/.bashrc_local"
}

@test "install: бэкапит существующий .bashrc" {
    echo "# OLD BASHRC SENTINEL" >"$TEST_HOME/.bashrc"
    run_script install.sh
    [ "$status" -eq 0 ]
    backup=$(find "$TEST_HOME/.bash_backup" -name .bashrc.backup | head -1)
    [ -n "$backup" ]
    grep -q "OLD BASHRC SENTINEL" "$backup"
}

@test "install: не затирает существующий .bashrc_local" {
    echo "# MY LOCAL SENTINEL" >"$TEST_HOME/.bashrc_local"
    run_script install.sh
    [ "$status" -eq 0 ]
    grep -q "MY LOCAL SENTINEL" "$TEST_HOME/.bashrc_local"
}

@test "install: чужой ~/config не блокирует установку" {
    mkdir -p "$TEST_HOME/config"
    echo "foreign data" >"$TEST_HOME/config/foreign.txt"
    run_script install.sh
    [ "$status" -eq 0 ]
    [ -f "$TEST_HOME/config/foreign.txt" ]
    [ -f "$TEST_HOME/.bash-sync/main.sh" ]
}
