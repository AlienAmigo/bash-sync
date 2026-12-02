load test_helper

setup() {
    setup_test_env
    # .bashrc исполняется только в интерактивной сессии, поэтому
    # запускаем `bash -i` с подменённым HOME — он сам прочитает ~/.bashrc
    cp "$PROJECT_ROOT/.bashrc" "$TEST_HOME/.bashrc"
}

# Заглушка вместо реального main.sh: реальный загрузчик создаёт каталоги
# и тянет зависимости, для теста ветвления загрузчика это лишнее
make_stub_main() {
    mkdir -p "$1"
    printf 'export BASH_CONFIG_LOADED=true\necho "%s"\n' "$2" >"$1/main.sh"
}

@test "bashrc: конфиг грузится из ~/.bash-sync" {
    make_stub_main "$TEST_HOME/.bash-sync" "STUB-MAIN-LOADED"
    run env HOME="$TEST_HOME" bash -i -c 'true'
    [[ "$output" == *"STUB-MAIN-LOADED"* ]]
    [[ "$output" != *"устаревший путь"* ]]
}

@test "bashrc: fallback на ~/config работает и выдаёт предупреждение" {
    make_stub_main "$TEST_HOME/config" "STUB-MAIN-LOADED"
    run env HOME="$TEST_HOME" bash -i -c 'true'
    [[ "$output" == *"STUB-MAIN-LOADED"* ]]
    [[ "$output" == *"устаревший путь"* ]]
}

@test "bashrc: ~/.bash-sync приоритетнее ~/config" {
    make_stub_main "$TEST_HOME/.bash-sync" "STUB-MAIN-LOADED"
    make_stub_main "$TEST_HOME/config" "OLD-MAIN-LOADED"
    run env HOME="$TEST_HOME" bash -i -c 'true'
    [[ "$output" == *"STUB-MAIN-LOADED"* ]]
    [[ "$output" != *"OLD-MAIN-LOADED"* ]]
    [[ "$output" != *"устаревший путь"* ]]
}

@test "bashrc: BASH_SYNC_DIR переопределяет каталог конфигурации" {
    make_stub_main "$TEST_HOME/custom-dir" "STUB-MAIN-LOADED"
    run env HOME="$TEST_HOME" BASH_SYNC_DIR="$TEST_HOME/custom-dir" bash -i -c 'true'
    [[ "$output" == *"STUB-MAIN-LOADED"* ]]
}
