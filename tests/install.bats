load test_helper

setup() {
    setup_test_env
}

@test "install: успешно завершается на чистой системе" {
    run_script install.sh
    [ "$status" -eq 0 ]
}

@test "install: создаёт ~/config со всеми модулями" {
    run_script install.sh
    [ -f "$TEST_HOME/config/main.sh" ]
    [ -f "$TEST_HOME/config/aliases.sh" ]
    [ -f "$TEST_HOME/config/os/linux.sh" ]
    [ -f "$TEST_HOME/config/os/windows.sh" ]
    [ -f "$TEST_HOME/config/os/macos.sh" ]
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
