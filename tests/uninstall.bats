load test_helper

setup() {
    setup_test_env
    # предустановленная конфигурация
    env HOME="$TEST_HOME" bash "$TEST_REPO/scripts/install.sh" >/dev/null
}

@test "uninstall: при ответе n ничего не удаляет" {
    run env HOME="$TEST_HOME" bash "$TEST_REPO/scripts/uninstall.sh" <<<"n"
    [ "$status" -eq 1 ]
    [ -d "$TEST_HOME/.bash-sync" ]
}

@test "uninstall: удаляет каталог .bash-sync и сохраняет финальный бэкап" {
    run env HOME="$TEST_HOME" bash "$TEST_REPO/scripts/uninstall.sh" <<<"y"
    [ "$status" -eq 0 ]
    [ ! -d "$TEST_HOME/.bash-sync" ]
    final_backup=$(find "$TEST_HOME/.bash_backup" -mindepth 1 -maxdepth 1 -type d -name 'uninstall_*' | head -1)
    [ -n "$final_backup" ]
}

@test "uninstall: финальный бэкап содержит .bashrc_local" {
    echo "# LOCAL SENTINEL" >"$TEST_HOME/.bashrc_local"
    run env HOME="$TEST_HOME" bash "$TEST_REPO/scripts/uninstall.sh" <<<"y"
    [ "$status" -eq 0 ]
    final_backup=$(find "$TEST_HOME/.bash_backup" -mindepth 1 -maxdepth 1 -type d -name 'uninstall_*' | head -1)
    grep -q "LOCAL SENTINEL" "$final_backup/.bashrc_local"
}

@test "uninstall: восстанавливает .bashrc из последнего бэкапа" {
    mkdir -p "$TEST_HOME/.bash_backup/20991231_235959"
    echo "# RESTORED SENTINEL" >"$TEST_HOME/.bash_backup/20991231_235959/.bashrc.backup"
    echo "# CURRENT" >"$TEST_HOME/.bashrc"
    run env HOME="$TEST_HOME" bash "$TEST_REPO/scripts/uninstall.sh" <<<"y"
    [ "$status" -eq 0 ]
    grep -q "RESTORED SENTINEL" "$TEST_HOME/.bashrc"
}

@test "uninstall: не удаляет чужой симлинк ~/config" {
    mkdir -p "$TEST_HOME/foreign-target"
    echo "foreign data" >"$TEST_HOME/foreign-target/data.txt"
    ln -s "$TEST_HOME/foreign-target" "$TEST_HOME/config"
    run env HOME="$TEST_HOME" bash "$TEST_REPO/scripts/uninstall.sh" <<<"y"
    [ "$status" -eq 0 ]
    [ -L "$TEST_HOME/config" ]
    [ -f "$TEST_HOME/foreign-target/data.txt" ]
}

@test "uninstall: удаляет и ~/.bash-sync, и legacy ~/config" {
    make_legacy_config
    run env HOME="$TEST_HOME" bash "$TEST_REPO/scripts/uninstall.sh" <<<"y"
    [ "$status" -eq 0 ]
    [ ! -e "$TEST_HOME/.bash-sync" ]
    [ ! -e "$TEST_HOME/config" ]
    final_backup=$(find "$TEST_HOME/.bash_backup" -mindepth 1 -maxdepth 1 -type d -name 'uninstall_*' | head -1)
    [ -n "$final_backup" ]
    [ -d "$final_backup/legacy-config" ]
}
