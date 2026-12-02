load test_helper

setup() {
    setup_test_env
    # shellcheck source=/dev/null
    source "$PROJECT_ROOT/config/helpers.sh"
}

@test "dir_exists: возвращает 0 для существующего каталога" {
    run dir_exists "$TEST_HOME"
    [ "$status" -eq 0 ]
}

@test "dir_exists: возвращает 1 для несуществующего каталога" {
    run dir_exists "$TEST_HOME/no-such-dir"
    [ "$status" -eq 1 ]
}

@test "cd_safe: переходит в существующий каталог" {
    run bash -c 'source "$1/config/helpers.sh" && cd_safe "$2" && pwd' _ "$PROJECT_ROOT" "$TEST_HOME"
    [ "$status" -eq 0 ]
    [ "$output" = "$TEST_HOME" ]
}

@test "cd_safe: возвращает ошибку для несуществующего каталога" {
    run bash -c 'source "$1/config/helpers.sh" && cd_safe "$2"' _ "$PROJECT_ROOT" "$TEST_HOME/nope"
    [ "$status" -eq 1 ]
}
