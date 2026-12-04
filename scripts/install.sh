#!/bin/bash
# install.sh - установка конфигурации bash

set -e

# REPO_ROOT (parent of scripts/)
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Bash Configuration Installer ===${NC}"
echo "Setting up modular bash configuration..."

# Общая логика путей и миграции ~/config -> ~/.bash-sync
# shellcheck source=scripts/lib-config-dir.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib-config-dir.sh"

BACKUP_DIR=""

# Backup existing .bashrc
if [ -f ~/.bashrc ]; then
    BACKUP_DIR="$HOME/.bash_backup/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    cp ~/.bashrc "$BACKUP_DIR/.bashrc.backup"
    echo -e "${BLUE}Backup created: $BACKUP_DIR/.bashrc.backup${NC}"
fi

# Миграция с устаревшего ~/config (до создания нового каталога).
# Чужой ~/config не блокирует установку: функция только предупреждает.
migrate_legacy_config

# Create config directory
mkdir -p "$CONFIG_DIR"
mkdir -p "$CONFIG_DIR/os"

echo -e "\n${BLUE}Copying configuration files...${NC}"

# Copy all config files
cp -r "$REPO_DIR/config/." "$CONFIG_DIR/" 2>/dev/null || {
    echo -e "${RED}Error: Cannot copy config files${NC}"
    exit 1
}

# Copy .bashrc from repo (replace existing)
if [ -f "$REPO_DIR/.bashrc" ]; then
    cp "$REPO_DIR/.bashrc" ~/.bashrc
    echo -e "${GREEN}✓ .bashrc replaced with repo version${NC}"
else
    echo -e "${YELLOW}⚠ .bashrc not found in repo, keeping existing${NC}"
fi

echo -e "${GREEN}✓ Configuration files copied to $CONFIG_DIR${NC}"

# Create .bashrc_local template if doesn't exist
if [ ! -f ~/.bashrc_local ]; then
    cat >~/.bashrc_local <<'EOF'
# ~/.bashrc_local
# Machine-specific configuration (NOT synced via git)

# Uncomment and adjust for this machine:
# export PROJECTS_ROOT="$HOME/Projects"  # Linux/Mac
# export PROJECTS_ROOT="/c/Users/$USERNAME/Projects"  # Windows Git Bash
# export PROJECTS_ROOT="/d/Project"  # Windows with D: drive

# Git configuration
# export GIT_USER_NAME="Your Name"
# export GIT_USER_EMAIL="your.email@example.com"

# Prompt (см. config/prompt.sh и раздел «Настройка prompt» в readme)
# export CFG_PROMPT_MULTILINE=false
# export CFG_PROMPT_SYMBOL='❯'
# export CFG_PROMPT_SHOW_USER=false
# export CFG_PROMPT_SHOW_HOST=false
# export CFG_PROMPT_SECOND_PREFIX=''
# export CFG_PROMPT_PATH_STYLE=basename
# export NO_GIT_PROMPT=1
# Полное переопределение:
# prompt_build() { PS1='\u@\h:\w\$ '; }

# Local aliases
# alias mymachine='echo "This is my personal machine"'

echo -e "${YELLOW}Local configuration loaded${NC}"
EOF
    echo -e "${GREEN}✓ Created ~/.bashrc_local template${NC}"
fi

# Make scripts executable
chmod +x "$CONFIG_DIR/main.sh" 2>/dev/null || true
chmod +x "$REPO_DIR/scripts/"*.sh 2>/dev/null || true

echo -e "\n${GREEN}=== Installation Complete! ===${NC}"
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Edit ~/.bashrc_local to set your machine-specific paths"
echo "2. Reload configuration: source ~/.bashrc"
echo "3. Test with: paths"
echo -e "\n${BLUE}Config directory: $CONFIG_DIR${NC}"
if [ -n "$BACKUP_DIR" ]; then
    echo -e "${BLUE}Bashrc backup: $BACKUP_DIR${NC}"
fi
