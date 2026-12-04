#!/bin/bash
# uninstall.sh - удаление конфигурации

set -e

# Colors
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${RED}=== Uninstalling Bash Configuration ===${NC}"
echo -e "${YELLOW}This will remove config files but keep backups${NC}"

read -p "Are you sure? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 1
fi

# Общая логика путей и проверки «наш конфиг»
# shellcheck source=scripts/lib-config-dir.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib-config-dir.sh"

BACKUP_DIR="$HOME/.bash_backup"

# Find the oldest backup containing .bashrc.backup — that's the
# pre-install state (later backups come from update.sh runs).
# Backup dirs are timestamped (YYYYMMDD_HHMMSS), so glob order
# is chronological; the first match is the oldest.
ORIGINAL_BACKUP=""
for dir in "$BACKUP_DIR"/*/; do
    if [ -f "$dir/.bashrc.backup" ]; then
        ORIGINAL_BACKUP="$dir"
        break
    fi
done

# Restore .bashrc from the original backup if available
if [ -n "$ORIGINAL_BACKUP" ]; then
    cp "$ORIGINAL_BACKUP/.bashrc.backup" ~/.bashrc
    echo -e "${GREEN}✓ Restored .bashrc from backup: $ORIGINAL_BACKUP/.bashrc.backup${NC}"
else
    # Remove config loader from .bashrc (portable sed: macOS vs GNU)
    # Матчим оба расположения: новое ~/.bash-sync и устаревшее ~/config
    if [ -f ~/.bashrc ]; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' '/config\/main.sh/d' ~/.bashrc
            sed -i '' '/\.bash-sync\/main.sh/d' ~/.bashrc
            sed -i '' '/MODULAR CONFIGURATION LOADER/d' ~/.bashrc
        else
            sed -i '/config\/main.sh/d' ~/.bashrc
            sed -i '/\.bash-sync\/main.sh/d' ~/.bashrc
            sed -i '/MODULAR CONFIGURATION LOADER/d' ~/.bashrc
        fi
        echo -e "${YELLOW}✓ Removed config loader from .bashrc${NC}"
    fi
fi

# Create final backup before removal
FINAL_BACKUP="$BACKUP_DIR/uninstall_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$FINAL_BACKUP"
config_backed_up=false
if [ -d "$CONFIG_DIR" ]; then
    if cp -r "$CONFIG_DIR" "$FINAL_BACKUP/" 2>/dev/null; then
        config_backed_up=true
    else
        echo -e "${RED}Не удалось создать бэкап $CONFIG_DIR — каталог оставлен на месте${NC}"
    fi
fi
if [ -f ~/.bashrc_local ]; then
    cp ~/.bashrc_local "$FINAL_BACKUP/" 2>/dev/null || true
fi

# Remove config directory only after a successful backup
if [ "$config_backed_up" = true ]; then
    rm -rf "$CONFIG_DIR"
    echo -e "✓ Removed $CONFIG_DIR"
fi

# Устаревшее расположение ~/config: удаляем только если это наш конфиг
if [ -L "$LEGACY_CONFIG_DIR" ]; then
    legacy_target="$(resolve_symlink_dir "$LEGACY_CONFIG_DIR")" || legacy_target=""
    if [ -n "$legacy_target" ] && is_bash_sync_config "$legacy_target"; then
        # Симлинк удаляем без -r, содержимое цели не трогаем
        rm "$LEGACY_CONFIG_DIR"
        echo -e "✓ Removed legacy symlink $LEGACY_CONFIG_DIR"
    else
        echo -e "${YELLOW}$LEGACY_CONFIG_DIR — симлинк не на конфигурацию bash-sync, оставлен без изменений${NC}"
    fi
elif [ -d "$LEGACY_CONFIG_DIR" ]; then
    if is_bash_sync_config "$LEGACY_CONFIG_DIR"; then
        if cp -r "$LEGACY_CONFIG_DIR" "$FINAL_BACKUP/legacy-config" 2>/dev/null; then
            rm -rf "$LEGACY_CONFIG_DIR"
            echo -e "✓ Removed legacy $LEGACY_CONFIG_DIR (backup: $FINAL_BACKUP/legacy-config)"
        else
            echo -e "${RED}Не удалось создать бэкап $LEGACY_CONFIG_DIR — каталог оставлен на месте${NC}"
        fi
    else
        echo -e "${YELLOW}$LEGACY_CONFIG_DIR не похож на конфигурацию bash-sync — оставлен без изменений${NC}"
    fi
fi

echo -e "\n${RED}✓ Uninstallation complete!${NC}"
echo -e "${BLUE}Final backup saved to: $FINAL_BACKUP${NC}"
if [ -d "$BACKUP_DIR" ]; then
    echo -e "${BLUE}Previous backups available in: $BACKUP_DIR${NC}"
fi
echo -e "${YELLOW}Local files (~/.bashrc_local) preserved${NC}"
