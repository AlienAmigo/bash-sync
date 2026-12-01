#!/bin/bash
# ============================================================================
# MESSAGES AND TEXTS
# ============================================================================

# Error messages
export MSG_NO_SUCH_FOLDER="\033[0;31mError: Directory not found\033[0m"
export MSG_NOT_A_DIR="\033[0;31mError: Not a directory\033[0m"
export MSG_PERMISSION_DENIED="\033[0;31mError: Permission denied\033[0m"
export MSG_GIT_NOT_FOUND="\033[0;31mError: Git not installed or not in PATH\033[0m"

# Success messages
export MSG_SUCCESS="\033[0;32mSuccess!\033[0m"
export MSG_LOADED="\033[0;32mConfiguration loaded\033[0m"
export MSG_SYNC_COMPLETE="\033[0;32mSync completed successfully\033[0m"

# Info messages
export MSG_WELCOME="\033[0;36mWelcome to bash environment\033[0m"
export MSG_OS_DETECTED="Detected OS:"
export MSG_CONFIG_PATH="Config loaded from:"

# Warning messages
export MSG_WARNING="\033[0;33mWarning:\033[0m"
export MSG_OVERWRITE="\033[0;33mFile exists. Overwrite? (y/n):\033[0m"
