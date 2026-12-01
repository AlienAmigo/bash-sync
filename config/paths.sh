#!/bin/bash
# ===========================================================================
# PATHS AND DIRECTORIES
# ============================================================================

# Base directories
# Windows путь к рабочей папке, переопределить PROJECTS_ROOT в .bashrc_local если нужно

# These are functions, not variables, to always get current PROJECTS_ROOT.
# Переменные-экспорты (WORK_ROOT и т.п.) намеренно не создаются: они вычислялись
# бы до загрузки .bashrc_local и не видели бы переопределённый PROJECTS_ROOT.
# Алиасы и helpers обращаются к функциям напрямую (позднее связывание).
work_root() { echo "${PROJECTS_ROOT:-$HOME/Projects}"; }
personal_root() { echo "${PROJECTS_ROOT:-$HOME/Projects}"; }
exercises_root() { echo "${PROJECTS_ROOT:-$HOME/Projects}/_EX"; }
learning_root() { exercises_root; }

# Functions for specific paths
marketplace_path() { echo "$(work_root)/stroybase"; }
osmohub_path() { echo "$(marketplace_path)/apps/osmohub"; }
tsus_mobile_path() { echo "$(work_root)/mptsus"; }
