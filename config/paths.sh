#!/bin/bash
# ===========================================================================
# PATHS AND DIRECTORIES
# ============================================================================

# Base directories
# Windows путь к рабочей папке, переопределить в .bashrc_local если нужно

# These are functions, not variables, to always get current PROJECTS_ROOT
work_root() { echo "${PROJECTS_ROOT:-$HOME/Projects}"; }
personal_root() { echo "${PROJECTS_ROOT:-$HOME/Projects}"; }
exercises_root() { echo "${PROJECTS_ROOT:-$HOME/Projects}/_EX"; }
learning_root() { exercises_root; }

# Functions for specific paths
marketplace_path() { echo "$(work_root)/stroybase"; }
osmohub_path() { echo "$(marketplace_path)/apps/osmohub"; }
tsus_mobile_path() { echo "$(work_root)/mptsus"; }

# Backward compatibility (export as variables)
WORK_ROOT="$(work_root)"
PERSONAL_ROOT="$(personal_root)"
EXERCISES_ROOT="$(exercises_root)"
LEARNING_ROOT="$(learning_root)"
export WORK_ROOT PERSONAL_ROOT EXERCISES_ROOT LEARNING_ROOT

# Specific project paths (adjust per machine in .bashrc_local)
MARKETPLACE_PATH="$(marketplace_path)"
OSMOHUB_PATH="$(osmohub_path)"
TSUS_MOBILE_PATH="$(tsus_mobile_path)"
export MARKETPLACE_PATH OSMOHUB_PATH TSUS_MOBILE_PATH
