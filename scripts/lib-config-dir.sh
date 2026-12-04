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

# Разрешает symlink на каталог переносимо (macOS readlink не умеет -f).
# Печатает физический путь цели или возвращает 1, если цель недоступна.
resolve_symlink_dir() {
    local link="$1" target
    target="$(readlink "$link" 2>/dev/null)" || return 1
    case "$target" in
    /*) ;;
    *) target="$(dirname "$link")/$target" ;;
    esac
    (cd "$target" 2>/dev/null && pwd -P)
}

# Миграция устаревшего ~/config в ~/.bash-sync.
# Функция никогда не блокирует установку/обновление: чужие данные не трогаются,
# а скрипт продолжает работу с новым каталогом.
migrate_legacy_config() {
    # Нет старого пути — миграция не нужна
    if [ ! -e "$LEGACY_CONFIG_DIR" ] && [ ! -L "$LEGACY_CONFIG_DIR" ]; then
        return 0
    fi

    echo -e "${YELLOW}Обнаружено устаревшее расположение конфигурации: $LEGACY_CONFIG_DIR${NC}"

    # Симлинк: удаляем только если он ведёт на наш конфиг.
    # Иначе это могут быть чужие dotfiles — оставляем без изменений.
    if [ -L "$LEGACY_CONFIG_DIR" ]; then
        local target
        target="$(resolve_symlink_dir "$LEGACY_CONFIG_DIR")" || target=""
        if [ -n "$target" ] && is_bash_sync_config "$target"; then
            rm "$LEGACY_CONFIG_DIR"
            echo -e "${GREEN}✓ Устаревший симлинк удалён: $LEGACY_CONFIG_DIR (содержимое цели не затронуто)${NC}"
        else
            echo -e "${YELLOW}$LEGACY_CONFIG_DIR — симлинк не на конфигурацию bash-sync, оставлен без изменений${NC}"
        fi
        return 0
    fi

    # Чужой каталог не трогаем, но и установку не прерываем:
    # новый конфиг будет установлен в ~/.bash-sync.
    if ! is_bash_sync_config "$LEGACY_CONFIG_DIR"; then
        echo -e "${YELLOW}$LEGACY_CONFIG_DIR не похож на конфигурацию bash-sync — оставлен без изменений${NC}"
        echo -e "${YELLOW}Установка продолжится в $CONFIG_DIR${NC}"
        return 0
    fi

    # Существуют обе папки: старую бэкапим и удаляем.
    # Если бэкап не удался, каталог остаётся на месте.
    if [ -d "$CONFIG_DIR" ]; then
        local migration_backup
        migration_backup="$HOME/.bash_backup/migration_$(date +%Y%m%d_%H%M%S)"
        if ! mkdir -p "$migration_backup"; then
            echo -e "${RED}Не удалось создать каталог бэкапа $migration_backup${NC}"
            echo -e "${YELLOW}Каталог оставлен без изменений, миграция пропущена${NC}"
            return 0
        fi
        if ! cp -r "$LEGACY_CONFIG_DIR" "$migration_backup/config" 2>/dev/null; then
            echo -e "${RED}Не удалось создать бэкап $LEGACY_CONFIG_DIR в $migration_backup${NC}"
            echo -e "${YELLOW}Каталог оставлен без изменений, миграция пропущена${NC}"
            return 0
        fi
        rm -rf "$LEGACY_CONFIG_DIR"
        echo -e "${GREEN}✓ Устаревший каталог забэкаплен в $migration_backup и удалён${NC}"
        return 0
    fi

    # Обычный случай: просто переносим
    if mv "$LEGACY_CONFIG_DIR" "$CONFIG_DIR" 2>/dev/null; then
        echo -e "${GREEN}✓ Конфигурация перенесена: $LEGACY_CONFIG_DIR -> $CONFIG_DIR${NC}"
    else
        echo -e "${RED}Не удалось перенести $LEGACY_CONFIG_DIR в $CONFIG_DIR${NC}"
        echo -e "${YELLOW}Каталог оставлен без изменений${NC}"
    fi
    return 0
}
