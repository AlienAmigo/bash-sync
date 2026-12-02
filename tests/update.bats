load test_helper

setup() {
    setup_test_env
    # предустановленная конфигурация
    env HOME="$TEST_HOME" bash "$TEST_REPO/scripts/install.sh" >/dev/null
}

@test "update: успешно завершается" {
    run_script update.sh
    [ "$status" -eq 0 ]
}

@test "update: создаёт бэкап .bashrc и каталога .bash-sync" {
    run_script update.sh
    [ "$status" -eq 0 ]
    backup_dir=$(find "$TEST_HOME/.bash_backup" -mindepth 1 -maxdepth 1 -type d | head -1)
    [ -n "$backup_dir" ]
    [ -f "$backup_dir/.bashrc.backup" ]
    [ -d "$backup_dir/.bash-sync" ]
}

@test "update: копирует свежие файлы конфигурации из репозитория" {
    echo "# SENTINEL CHANGE" >>"$TEST_REPO/config/config.sh"
    run_script update.sh
    [ "$status" -eq 0 ]
    grep -q "SENTINEL CHANGE" "$TEST_HOME/.bash-sync/config.sh"
}

@test "update: без .git пропускает git pull" {
    run_script update.sh
    [ "$status" -eq 0 ]
    [[ "$output" != *"Pulling latest"* ]]
}
