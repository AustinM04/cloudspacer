#!/bin/bash
#
# Library Name: Logging Library
# Description: Library providing logging functions for scripts
# Author: Hugo Valle
# Date: 2026-01-25
# Version: 0.2.0
#
# Usage: Source this file in your scripts with:
#        source /path/to/logging.sh
#        OR
#        . /path/to/logging.sh
#
# Configuration (set before sourcing):
#   LOG_TO_FILE - Enable logging to file (default: false)
#                 Values: true, false
#   LOG_DIR     - Directory for log files (default: /tmp/log)
#   LOG_NAME    - Base name for log file (default: myapp)
#   LOG_LEVEL   - Minimum log level to output (default: INFO)
#                 Levels: DEBUG < INFO < WARNING < ERROR
#   LOG_COLOR   - Enable colored output to console (default: auto)
#                 Values: auto, always, never
#
# Example:
#   # Console only (default)
#   source /path/to/logging.sh
#
#   # Enable file logging
#   export LOG_TO_FILE="true"
#   export LOG_DIR="/var/log/myproject"
#   export LOG_NAME="backup_script"
#   export LOG_LEVEL="WARNING"
#   export LOG_COLOR="always"
#   source /path/to/logging.sh
#

# Guard against direct execution
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "Error: This is a library file and should not be executed directly."
    echo "Usage: source ${BASH_SOURCE[0]}"
    exit 1
fi

# Guard against multiple sourcing
# Change LOGGING_LOADED to match your library name (e.g., STRING_UTILS_LOADED)
if [[ -n "${LOGGING_LOADED:-}" ]]; then
    return 0
fi
readonly LOGGING_LOADED=1

# Library metadata (optional but recommended)
readonly LIB_NAME=$(basename "${BASH_SOURCE[0]}")
readonly LIB_VERSION="0.2.0"

# Library constants
# Define any constants needed by your library functions

# ANSI color codes
readonly COLOR_RESET="\033[0m"
readonly COLOR_DEBUG="\033[0;36m"    # Cyan
readonly COLOR_INFO="\033[0;32m"     # Green
readonly COLOR_WARNING="\033[0;33m"  # Yellow
readonly COLOR_ERROR="\033[0;31m"    # Red
readonly COLOR_BOLD="\033[1m"

# Emojis for each log level
readonly EMOJI_DEBUG="🔍"
readonly EMOJI_INFO="ℹ️ "
readonly EMOJI_WARNING="⚠️ "
readonly EMOJI_ERROR="❌"

# Log level priorities (higher number = more severe)
declare -A LOG_LEVELS=([DEBUG]=0 [INFO]=1 [WARNING]=2 [ERROR]=3)

# Library variables
# Define any variables needed by your library functions

# LOG_TO_FILE controls whether logs are written to a file
# Valid values: true, false
# Example: export LOG_TO_FILE="true" before sourcing
: "${LOG_TO_FILE:=false}"

# LOG_DIR can be set before sourcing this library to customize log location
# Example: export LOG_DIR="/var/log/myapp" before sourcing
: "${LOG_DIR:=/tmp/log}"

# LOG_NAME can be set before sourcing to customize the log file base name
# Example: export LOG_NAME="custom_app" before sourcing
: "${LOG_NAME:=myapp}"

# LOG_LEVEL can be set before sourcing to filter log messages
# Valid values: DEBUG, INFO, WARNING, ERROR
# Example: export LOG_LEVEL="WARNING" before sourcing
: "${LOG_LEVEL:=INFO}"

# LOG_COLOR controls colored console output
# Valid values: auto, always, never
# auto: enables color if stdout is a terminal
: "${LOG_COLOR:=auto}"

# Determine if colors should be used
USE_COLOR=false
if [[ "$LOG_COLOR" == "always" ]]; then
    USE_COLOR=true
elif [[ "$LOG_COLOR" == "auto" ]] && [[ -t 1 ]]; then
    USE_COLOR=true
fi

# Create timestamped log file name
LOG_TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
LOG_FILE="${LOG_DIR}/${LOG_NAME}_${LOG_TIMESTAMP}.log"


# ==============================================================================
# PUBLIC FUNCTIONS
# ==============================================================================
# These functions are meant to be called by scripts that source this library

# Logs a message with timestamp to a log file or standard output.
#
# This function creates a formatted log entry with the current date and time,
# followed by the provided message. It's useful for tracking script execution
# and debugging purposes.
#
# Usage:
#   log_message "Your message here"
#
# Arguments:
#   $1 - The message string to be logged
#
# Returns:
#   None
#
# Example:
#   log_message "Script started successfully"
#   # Output: [2024-01-15 10:30:45] Script started successfully
log_message() {
    local level="$1"
    local message="$2"
    
    # Check if the message level meets the minimum LOG_LEVEL threshold
    if ! _should_log "$level"; then
        return 0
    fi
    
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    # Write plain text to log file (only if file logging is enabled)
    if [[ "$LOG_TO_FILE" == "true" ]]; then
        echo "[$timestamp] [$level] $message" >> "$LOG_FILE"
    fi
    
    # Get color and emoji for this level
    local color emoji output_stream
    case "$level" in
        DEBUG)
            color="$COLOR_DEBUG"
            emoji="$EMOJI_DEBUG"
            output_stream="stdout"
            ;;
        INFO)
            color="$COLOR_INFO"
            emoji="$EMOJI_INFO"
            output_stream="stdout"
            ;;
        WARNING)
            color="$COLOR_WARNING"
            emoji="$EMOJI_WARNING"
            output_stream="stderr"
            ;;
        ERROR)
            color="$COLOR_ERROR"
            emoji="$EMOJI_ERROR"
            output_stream="stderr"
            ;;
        *)
            color="$COLOR_RESET"
            emoji=""
            output_stream="stdout"
            ;;
    esac
    
    # Build console output with or without colors
    local console_msg
    if [[ "$USE_COLOR" == "true" ]]; then
        console_msg="${color}${emoji} [${level}]${COLOR_RESET} $message"
    else
        console_msg="${emoji} [${level}] $message"
    fi
    
    # Output to console (stdout for DEBUG/INFO, stderr for WARNING/ERROR)
    if [[ "$output_stream" == "stderr" ]]; then
        echo -e "$console_msg" >&2
    else
        echo -e "$console_msg"
    fi
}

# Logs a debug message for detailed troubleshooting
# Usage: log_debug "message"
# Arguments:
#   $1 - The message to log
# Returns:
#   None
log_debug() {
    log_message "DEBUG" "$1"
}

# Logs an informational message to standard output
# Usage: log_info "message"
# Arguments:
#   $1 - The message to log
# Returns:
#   None
log_info() {
    log_message "INFO" "$1"
}

# Logs an error message to stderr with timestamp and ERROR prefix
# Usage: log_error "error message"
# Arguments:
#   $1 - The error message to log
# Output:
#   Writes formatted error message to stderr
log_error() {
    log_message "ERROR" "$1"
}

# Logs a warning message to the console or log file
# Usage: log_warning "message"
# Arguments:
#   $1 - The warning message to be logged
# Returns:
#   None
# Example:
#   log_warning "Disk space running low"
log_warning() {
    log_message "WARNING" "$1"
}

# ==============================================================================
# PRIVATE/HELPER FUNCTIONS
# ==============================================================================
# These functions are internal to the library (prefix with _ by convention)

# Checks if a message with the given level should be logged
# based on the configured LOG_LEVEL threshold
# Usage: _should_log "LEVEL"
# Arguments:
#   $1 - The log level to check (DEBUG, INFO, WARNING, ERROR)
# Returns:
#   0 (success) if message should be logged, 1 (failure) otherwise
_should_log() {
    local msg_level="$1"
    local msg_priority="${LOG_LEVELS[$msg_level]:-0}"
    local min_priority="${LOG_LEVELS[$LOG_LEVEL]:-1}"
    
    [[ $msg_priority -ge $min_priority ]]
}


# ==============================================================================
# INITIALIZATION
# ==============================================================================
# Any initialization code that should run when the library is sourced
# (Keep this minimal)

# Create log directory if file logging is enabled and directory doesn't exist
if [[ "$LOG_TO_FILE" == "true" ]]; then
    LOG_DIR=$(dirname "$LOG_FILE")
    if [[ ! -d "$LOG_DIR" ]]; then
        mkdir -p "$LOG_DIR" 2>/dev/null || true
    fi
fi

# Optional: Announce library is loaded (useful for debugging)
# echo "[INFO] $LIB_NAME v$LIB_VERSION loaded" >&2


# ==============================================================================
# TESTING YOUR LIBRARY
# ==============================================================================
# 1. Create a test script that sources this library:
#    #!/bin/bash
#    source ./logging.sh
#    log_info "This is an info message"
#
# 2. Validate with: shellcheck logging.sh
#
# 3. To test the direct execution guard:
#    chmod +x logging.sh
#    ./logging.sh  # Should show error message
# ==============================================================================
