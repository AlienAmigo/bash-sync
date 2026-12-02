# Общие функции для тестов bash-sync
# Подключается в тестах через: load test_helper

PROJECT_ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"

# Создаёт изолированное окружение: фейковый HOME и копию репозитория без .git
# (без .git update.sh пропускает git pull, а скрипты не трогают настоящий HOME)
setup_test_env() {
    TEST_HOME="$BATS_TEST_TMPDIR/home"
    TEST_REPO="$BATS_TEST_TMPDIR/repo"
    mkdir -p "$TEST_HOME" "$TEST_REPO"
    (cd "$PROJECT_ROOT" && tar --exclude=.git --exclude=tests -cf - .) | (cd "$TEST_REPO" && tar -xf -)
    export TEST_HOME TEST_REPO
}

# Запускает скрипт из копии репозитория с фейковым HOME
run_script() {
    run env HOME="$TEST_HOME" bash "$TEST_REPO/scripts/$1"
}

# Создаёт «установку старого формата»: ~/config с характерными файлами bash-sync
# (main.sh + colors.sh + aliases.sh + helpers.sh — маркеры проверки «наш конфиг»)
make_legacy_config() {
    mkdir -p "$TEST_HOME/config"
    touch "$TEST_HOME/config/main.sh" "$TEST_HOME/config/colors.sh" \
        "$TEST_HOME/config/aliases.sh" "$TEST_HOME/config/helpers.sh"
}
