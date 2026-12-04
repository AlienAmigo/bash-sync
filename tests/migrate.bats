load test_helper

setup() {
    setup_test_env
}

@test "migrate: update переносит старый ~/config в ~/.bash-sync" {
    make_legacy_config
    echo "# USER CUSTOM MARKER" >"$TEST_HOME/config/custom_marker"
    run_script update.sh
    [ "$status" -eq 0 ]
    [ ! -e "$TEST_HOME/config" ]
    # перенесённые пользовательские файлы на месте
    [ -f "$TEST_HOME/.bash-sync/custom_marker" ]
    # поверх — свежие файлы из репозитория
    grep -q "BASH ALIASES" "$TEST_HOME/.bash-sync/aliases.sh"
}

@test "migrate: install переносит старый ~/config в ~/.bash-sync" {
    make_legacy_config
    run_script install.sh
    [ "$status" -eq 0 ]
    [ ! -e "$TEST_HOME/config" ]
    [ -f "$TEST_HOME/.bash-sync/main.sh" ]
}

@test "migrate: ~/config-симлинк удаляется, цель не трогается" {
    make_legacy_config
    mv "$TEST_HOME/config" "$TEST_HOME/config-target"
    ln -s "$TEST_HOME/config-target" "$TEST_HOME/config"
    run_script update.sh
    [ "$status" -eq 0 ]
    [ ! -L "$TEST_HOME/config" ]
    [ -f "$TEST_HOME/config-target/main.sh" ]
    [ -f "$TEST_HOME/.bash-sync/main.sh" ]
}

@test "migrate: чужой ~/config не трогается, обновление продолжается" {
    mkdir -p "$TEST_HOME/config"
    echo "foreign data" >"$TEST_HOME/config/random.txt"
    run_script update.sh
    [ "$status" -eq 0 ]
    [ -f "$TEST_HOME/config/random.txt" ]
    [ -f "$TEST_HOME/.bash-sync/main.sh" ]
}

@test "migrate: симлинк ~/config на чужой каталог не трогается" {
    mkdir -p "$TEST_HOME/foreign-target"
    echo "foreign data" >"$TEST_HOME/foreign-target/data.txt"
    ln -s "$TEST_HOME/foreign-target" "$TEST_HOME/config"
    run_script update.sh
    [ "$status" -eq 0 ]
    [ -L "$TEST_HOME/config" ]
    [ -f "$TEST_HOME/foreign-target/data.txt" ]
    [ -f "$TEST_HOME/.bash-sync/main.sh" ]
}

@test "migrate: при наличии обеих папок старая бэкапится и удаляется" {
    make_legacy_config
    mkdir -p "$TEST_HOME/.bash-sync"
    touch "$TEST_HOME/.bash-sync/main.sh"
    run_script update.sh
    [ "$status" -eq 0 ]
    [ ! -e "$TEST_HOME/config" ]
    migration_backup=$(find "$TEST_HOME/.bash_backup" -mindepth 1 -maxdepth 1 -type d -name 'migration_*' | head -1)
    [ -n "$migration_backup" ]
    [ -f "$migration_backup/config/main.sh" ]
}

@test "migrate: после update со старой версии конфиг грузится без предупреждений" {
    make_legacy_config
    cp "$PROJECT_ROOT/.bashrc" "$TEST_HOME/.bashrc"
    run_script update.sh
    [ "$status" -eq 0 ]
    run env HOME="$TEST_HOME" bash -i -c 'true'
    [[ "$output" == *"Bash config loaded from"* ]]
    [[ "$output" != *"устаревший путь"* ]]
}
