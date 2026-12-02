#!/bin/bash
# dev-setup.sh - установка инструментов разработки для bash-sync:
# линтер ShellCheck, форматтер shfmt, тесты bats, хуки pre-commit
#
# Linux (x86_64): бинарники скачиваются в ~/.local/bin, sudo не нужен
# macOS: установка через Homebrew

set -e

SHELLCHECK_VERSION="0.11.0"
SHFMT_VERSION="3.14.1"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCAL_BIN="$HOME/.local/bin"

echo -e "${BLUE}=== bash-sync dev setup ===${NC}"

# --- macOS: всё через Homebrew ---
if [[ "$OSTYPE" == "darwin"* ]]; then
    if ! command -v brew &>/dev/null; then
        echo -e "${RED}Homebrew не найден. Установите: https://brew.sh${NC}"
        exit 1
    fi
    brew install shellcheck shfmt bats-core pre-commit
# --- Linux ---
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    if [[ "$(uname -m)" != "x86_64" ]]; then
        echo -e "${RED}Автоустановка поддерживает только x86_64. Установите shellcheck/shfmt/bats из пакетов вашего дистрибутива.${NC}"
        exit 1
    fi
    mkdir -p "$LOCAL_BIN"
    TMP_DIR="$(mktemp -d)"
    # shellcheck disable=SC2064
    trap "rm -rf '$TMP_DIR'" EXIT

    if ! command -v shellcheck &>/dev/null; then
        echo -e "${BLUE}Установка shellcheck $SHELLCHECK_VERSION...${NC}"
        curl -sL -o "$TMP_DIR/shellcheck.tar.xz" \
            "https://github.com/koalaman/shellcheck/releases/download/v${SHELLCHECK_VERSION}/shellcheck-v${SHELLCHECK_VERSION}.linux.x86_64.tar.xz"
        tar -xJf "$TMP_DIR/shellcheck.tar.xz" -C "$TMP_DIR" \
            --strip-components=1 "shellcheck-v${SHELLCHECK_VERSION}/shellcheck"
        mv "$TMP_DIR/shellcheck" "$LOCAL_BIN/"
    fi

    if ! command -v shfmt &>/dev/null; then
        echo -e "${BLUE}Установка shfmt $SHFMT_VERSION...${NC}"
        curl -sL -o "$LOCAL_BIN/shfmt" \
            "https://github.com/mvdan/sh/releases/download/v${SHFMT_VERSION}/shfmt_v${SHFMT_VERSION}_linux_amd64"
        chmod +x "$LOCAL_BIN/shfmt"
    fi

    if ! command -v bats &>/dev/null; then
        echo -e "${BLUE}Установка bats...${NC}"
        git clone -q --depth 1 https://github.com/bats-core/bats-core.git "$TMP_DIR/bats-core"
        "$TMP_DIR/bats-core/install.sh" "$HOME/.local" >/dev/null
    fi

    # pre-commit требует Python; предпочитаем uv/pipx, чтобы не трогать системный python
    if ! command -v pre-commit &>/dev/null; then
        echo -e "${BLUE}Установка pre-commit...${NC}"
        if command -v uv &>/dev/null; then
            uv tool install pre-commit
        elif command -v pipx &>/dev/null; then
            pipx install pre-commit
        elif command -v pip3 &>/dev/null; then
            pip3 install --user pre-commit
        else
            echo -e "${YELLOW}pre-commit не установлен: не найден ни uv, ни pipx, ни pip3.${NC}"
            echo -e "${YELLOW}Установите uv (https://docs.astral.sh/uv/) и повторите: uv tool install pre-commit${NC}"
        fi
    fi
else
    echo -e "${RED}Неподдерживаемая ОС: $OSTYPE. Установите shellcheck, shfmt, bats, pre-commit вручную.${NC}"
    exit 1
fi

# ~/.local/bin должен быть в PATH
if [[ ":$PATH:" != *":$LOCAL_BIN:"* ]]; then
    echo -e "${YELLOW}Добавьте ~/.local/bin в PATH (например, в ~/.bashrc_local):${NC}"
    # SC2016: строка выводится как есть, для копирования пользователем
    # shellcheck disable=SC2016
    echo '  export PATH="$HOME/.local/bin:$PATH"'
fi

# Установка git-хуков
if command -v pre-commit &>/dev/null; then
    echo -e "${BLUE}Установка pre-commit хуков...${NC}"
    (cd "$REPO_DIR" && pre-commit install --install-hooks)
fi

echo -e "\n${GREEN}=== Готово! ===${NC}"
echo "Проверка: shellcheck --version && shfmt --version && bats --version && pre-commit --version"
