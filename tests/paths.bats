load test_helper

setup() {
    setup_test_env
    # shellcheck source=/dev/null
    source "$PROJECT_ROOT/config/paths.sh"
}

@test "paths: функции строят пути от PROJECTS_ROOT" {
    PROJECTS_ROOT="/tmp/test_projects"
    [ "$(work_root)" = "/tmp/test_projects" ]
    [ "$(exercises_root)" = "/tmp/test_projects/_EX" ]
    [ "$(marketplace_path)" = "/tmp/test_projects/stroybase" ]
    [ "$(osmohub_path)" = "/tmp/test_projects/stroybase/apps/osmohub" ]
}

@test "paths: без PROJECTS_ROOT используется \$HOME/Projects" {
    PROJECTS_ROOT=""
    HOME="$TEST_HOME"
    [ "$(work_root)" = "$TEST_HOME/Projects" ]
    [ "$(exercises_root)" = "$TEST_HOME/Projects/_EX" ]
}

@test "paths: переменные-экспорты не создаются (только функции)" {
    # Экспорты вычислялись бы до загрузки .bashrc_local и ломали переопределение
    # PROJECTS_ROOT — поэтому paths.sh предоставляет только функции
    [ -z "${WORK_ROOT:-}" ]
    [ -z "${EXERCISES_ROOT:-}" ]
    [ -z "${MARKETPLACE_PATH:-}" ]
    [ -z "${OSMOHUB_PATH:-}" ]
    [ -z "${TSUS_MOBILE_PATH:-}" ]
}
