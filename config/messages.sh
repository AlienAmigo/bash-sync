#!/bin/bash
# ============================================================================
# MESSAGES AND TEXTS
# ============================================================================

# Error messages
export MSG_NO_SUCH_FOLDER="${CL_RED}Error: Directory not found${CL_RESET}"
export MSG_NOT_A_DIR="${CL_RED}Error: Not a directory${CL_RESET}"
export MSG_PERMISSION_DENIED="${CL_RED}Error: Permission denied${CL_RESET}"
export MSG_GIT_NOT_FOUND="${CL_RED}Error: Git not installed or not in PATH${CL_RESET}"

# Success messages
export MSG_SUCCESS="${CL_GREEN}Success!${CL_RESET}"
export MSG_LOADED="${CL_GREEN}Configuration loaded${CL_RESET}"
export MSG_SYNC_COMPLETE="${CL_GREEN}Sync completed successfully${CL_RESET}"

# Info messages
export MSG_WELCOME="${CL_CYAN}Welcome to bash environment${CL_RESET}"
export MSG_OS_DETECTED="Detected OS:"
export MSG_CONFIG_PATH="Config loaded from:"

# Warning messages
export MSG_WARNING="${CL_YELLOW}Warning:${CL_RESET}"
export MSG_OVERWRITE="${CL_YELLOW}File exists. Overwrite? (y/n):${CL_RESET}"
