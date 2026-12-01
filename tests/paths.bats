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
