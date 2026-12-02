#!/bin/bash
# lib-config-dir.sh - общая логика расположения рантайм-конфигурации
# и миграции ~/config -> ~/.bash-sync.
# Подключается из install.sh, update.sh и uninstall.sh.
# Ожидает, что вызывающий скрипт уже определил цветовые переменные (GREEN и т.д.)

# Каталоги: новый путь переопределяется через BASH_SYNC_DIR (как в .bashrc —
# для тестов и нестандартных установок)
CONFIG_DIR="${BASH_SYNC_DIR:-$HOME/.bash-sync}"
LEGACY_CONFIG_DIR="$HOME/config"

# Проверка «это наш конфиг»: характерные файлы модулей bash-sync.
# Защищает от переноса/удаления чужих данных из generic-каталога ~/config
is_bash_sync_config() {
    local dir="$1"
    [ -f "$dir/main.sh" ] &&
        [ -f "$dir/colors.sh" ] &&
        [ -f "$dir/aliases.sh" ] &&
        [ -f "$dir/helpers.sh" ]
}

# Миграция устаревшего ~/config в ~/.bash-sync.
# Код возврата: 0 — миграция выполнена или не требуется;
#               1 — каталог не похож на наш конфиг (чужие данные не тронуты)
migrate_legacy_config() {
    # Нет старого пути — миграция не нужна
    if [ ! -e "$LEGACY_CONFIG_DIR" ] && [ ! -L "$LEGACY_CONFIG_DIR" ]; then
        return 0
    fi

    echo -e "${YELLOW}Обнаружено устаревшее расположение конфигурации: $LEGACY_CONFIG_DIR${NC}"

    # Симлинк: удаляем только сам симлинк (rm без -r), содержимое цели не трогаем
    if [ -L "$LEGACY_CONFIG_DIR" ]; then
        rm "$LEGACY_CONFIG_DIR"
        echo -e "${GREEN}✓ Устаревший симлинк удалён: $LEGACY_CONFIG_DIR (содержимое цели не затронуто)${NC}"
        return 0
    fi

    # Чужой каталог не трогаем
    if ! is_bash_sync_config "$LEGACY_CONFIG_DIR"; then
        echo -e "${RED}$LEGACY_CONFIG_DIR не похож на конфигурацию bash-sync.${NC}"
        echo -e "${RED}Миграция прервана, данные не тронуты — разберитесь с каталогом вручную.${NC}"
        return 1
    fi

    # Существуют обе папки: старую бэкапим и удаляем
    if [ -d "$CONFIG_DIR" ]; then
        local migration_backup
        migration_backup="$HOME/.bash_backup/migration_$(date +%Y%m%d_%H%M%S)"
        mkdir -p "$migration_backup"
        cp -r "$LEGACY_CONFIG_DIR" "$migration_backup/config" 2>/dev/null || true
        rm -rf "$LEGACY_CONFIG_DIR"
        echo -e "${GREEN}✓ Устаревший каталог забэкаплен в $migration_backup и удалён${NC}"
        return 0
    fi

    # Обычный случай: просто переносим
    mv "$LEGACY_CONFIG_DIR" "$CONFIG_DIR"
    echo -e "${GREEN}✓ Конфигурация перенесена: $LEGACY_CONFIG_DIR -> $CONFIG_DIR${NC}"
}
