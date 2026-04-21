#!/bin/bash
################################################################################
# orchestrator.sh - Main Bash orchestration script
# CS 3030 - Project 7: Final Capstone
#
# This orchestrator will run as a sidecar orchestrator job and will run in a
# polling loop to check for new jobs (uploaded zip files). When a zip file is 
# found, the setup-theia-container.py script will be ran and create a new docker
# container. Once the docker container is created, the nginx_orchestrator.py 
# is called to edit the nginx config to include the new containers.
#
# Usage:
#   SCRIPT IS MEANT TO BE RAN AS A SIDECART IN THE DOCKER COMPOSE TO POLL
#   ./orchestrator.sh [--config <file>] [--dry-run] [--verbose]
#
# Exit Codes:
#   0 - Success
#   1 - General error
#   2 - Configuration error
#   3 - Dependency error
################################################################################

# Disable pipefail to let polling loop continue through failures
#set -euo pipefail

# ------------------------------------------------------------------------------
# Global constants — update paths to match your project layout
# ------------------------------------------------------------------------------
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"
readonly LOG_DIR="${SCRIPT_DIR}/../logs"
readonly LOG_FILE="${LOG_DIR}/${SCRIPT_NAME%.sh}.log"
readonly DEFAULT_CONFIG="${SCRIPT_DIR}/../config.yaml"
readonly JOBS_DIR="./uploads"
readonly PROJECTS_DIR="./projects"
readonly SCRIPTS_DIR="./scripts"
readonly WEBSITE_BASE="https://cloudspacer.com"

# Color codes
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

# Runtime flags (set by parse_args)
CONFIG_FILE="$DEFAULT_CONFIG"
DRY_RUN=false
VERBOSE=false

# ------------------------------------------------------------------------------
# Discord webhooks
# ------------------------------------------------------------------------------
source "${SCRIPT_DIR}/../libs/discord-webhooks.sh"

# ------------------------------------------------------------------------------
# Logging
# ------------------------------------------------------------------------------
source "${SCRIPT_DIR}/../libs/logging.sh"

# ------------------------------------------------------------------------------
# Dependency and environment checks
# ------------------------------------------------------------------------------

# check_dependencies — verify required external commands are available
# Args: space-separated list of command names
# Returns: 0 if all present, exits with code 3 if any are missing
check_dependencies() {
    local deps=("$@")
    local missing=()

    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &>/dev/null; then
            missing+=("$dep")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        log_error "Missing required dependencies: ${missing[*]}"
        log_error "Install them and try again."
        exit 3
    fi

    log_info "All dependencies present: ${deps[*]}"
}

# ------------------------------------------------------------------------------
# Configuration
# ------------------------------------------------------------------------------

# load_config — validate that the config file exists and is readable
# TODO: Expand this function to actually parse your config (YAML, JSON, or env vars)
load_config() {
    local config_file="$1"

    if [[ ! -f "$config_file" ]]; then
        log_error "Config file not found: $config_file"
        exit 2
    fi

    if [[ ! -r "$config_file" ]]; then
        log_error "Config file is not readable: $config_file"
        exit 2
    fi

    log_info "Loaded configuration from: $config_file"

    # TODO: Parse config values into variables. Example for a YAML key:
    #   MY_SETTING=$(grep '^my_setting:' "$config_file" | awk '{print $2}')
}

# ------------------------------------------------------------------------------
# Core logic
# ------------------------------------------------------------------------------

# poll_for_jobs — Polling loop to find pending jobs (uploaded zips)
# Args: none
# Returns: 0 on success, 1 on failure
poll_for_jobs() {
    log_info "Starting to poll for jobs..."

    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would execute step one — skipping."
        return 0
    fi

    if [[ ! -d "$JOBS_DIR" ]]; then
        log_error "Jobs directory does not exist: $JOBS_DIR"
        return 1
    fi

    # Polling loop to check if an nginx config needs to be changed
    while :;
    do
        # Check for pending jobs
        local pending_jobs
        pending_jobs=$(find "$JOBS_DIR" -maxdepth 1 -type f -name "*.zip" | wc -l)
        if [[ "$pending_jobs" -gt 0 ]]; then
            # If pending jobs are found, setup workspaces
            log_info "${pending_jobs} pending job(s) found..."
            if ! setup_codespaces; then
                log_error "setup_codespaces encountered failures — see above for details."
            fi
        fi
        sleep 2

    done
    log_warn "Polling exited..."
}

# setup_codespaces
# Args: none
# Returns: 0 on success, 1 on failure
setup_codespaces() {
    log_info "Starting codespace setup..."
    local codespaces_script="${SCRIPTS_DIR}/setup-theia-container.py"
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would execute step two — skipping."
        return 0
    fi

    if [[ ! -f "$codespaces_script" ]]; then
        log_error "Setup theia container script does not exist"
        return 1
    fi

    local pending_jobs=()
    readarray -d '' -t pending_jobs < <(find "$JOBS_DIR" -type f -name "*.zip" -print0)
    local failed=0
    for job in "${pending_jobs[@]}"; do
        log_info "Setting up codespace for ${job}..."

        local proj_path
        proj_path=$(unzip_project "$job") || { log_error "Failed to unzip ${job} — skipping."; (( failed++ )); continue; }
        local proj_name
        proj_name=$(basename "$proj_path")

        local container_name
        container_name=$(python3 "$codespaces_script" "$proj_path" "$proj_name") || { log_error "Container setup failed for ${proj_name} — skipping."; (( failed++ )); continue; }

        if configure_nginx "$container_name"; then
            disc_msg_success "Codespace is ready" "creation" "$proj_name" "${WEBSITE_BASE}/dev/${proj_name}/"
        else
            log_error "nginx configuration failed for ${proj_name}."
            disc_msg_failure "Codespace setup failed during nginx configuration" "creation" "$proj_name"
            (( failed++ ))
        fi
    done

    [[ "$failed" -gt 0 ]] && log_warn "${failed} job(s) failed during codespace setup." && return 1
    log_success "Codespace setup complete."
}

# unzip_project
# Args: project path 
# Returns: 0 on success, 1 on failure
unzip_project() {
    # Output capture also captures logging
    # log_info "Starting project unzip..."
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would execute step two — skipping."
        return 0
    fi

    local zipped_project="$1"
    local stripped_zip="${zipped_project##*/}"
    local stripped_proj_name="${stripped_zip%.*}"
    local proj_dir="${PROJECTS_DIR}/${stripped_proj_name}"
    if [[ ! -f "$zipped_project" ]]; then
        log_error "\"${zipped_project}\" could not be found! "
        return 1
    fi

    if ! unzip -o -qq -d "$proj_dir" "$zipped_project"; then
        # Output capture also captures logging
        disc_msg_failure "Failed to unzip project archive" "creation" "$stripped_proj_name"
        return 1
    else
        # Output capture also captures logging
        # log_success "Project \"${stripped_proj_name}\" was successfully unzipped. Deleting ${zipped_project}..."
        chmod -R 777 "$proj_dir"
        if ! rm -rf "$zipped_project"; then
            log_error "Failed to remove ${zipped_project} — job may be processed again."
        fi
        echo "$proj_dir"
    fi
    # Output capture also captures logging
    # log_success "Project unzip complete!"
}

# configure_nginx — invoke the Python processor component
#                   and call nginx_orchestrator script.
# Args:
#   $1 = urlname
#   $2 = container
#   $3 = port
# Returns: Python script's exit code
configure_nginx() {
    local python_script="${SCRIPTS_DIR}/nginx_orchestrator.py"
    local python_args=("$@")

    if [[ ! -f "$python_script" ]]; then
        log_error "Python script not found: $python_script"
        return 1
    fi

    log_info "Calling nginx orchestrator: $python_script ${python_args[*]:-}"

    # Expects these arguments
    #   urlname = sys.argv[1]
    #   container = sys.argv[2]
    #   port = int(sys.argv[3])
     
    # For now, only sending in container name
    if ! python3 "$python_script" "${python_args[@]}"; then
        log_error "nginx orchestrator failed for args: ${python_args[*]:-}"
        return 1
    fi
}

# ------------------------------------------------------------------------------
# Argument parsing
# ------------------------------------------------------------------------------

usage() {
    cat <<EOF
Usage: $SCRIPT_NAME [OPTIONS]

Sidecar orchestration script that polls for uploaded zip files, provisions
Theia IDE containers, and updates the nginx config to route traffic to them.

Options:
  -c, --config <file>   Path to config file (default: $DEFAULT_CONFIG)
  -n, --dry-run         Show what would be done without making changes
  -v, --verbose         Enable verbose output
  -h, --help            Show this help message

Examples:
  $SCRIPT_NAME
  $SCRIPT_NAME --config custom.yaml --dry-run
  $SCRIPT_NAME --verbose
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -c|--config)
                CONFIG_FILE="$2"
                shift 2
                ;;
            -n|--dry-run)
                DRY_RUN=true
                shift
                ;;
            -v|--verbose)
                VERBOSE=true
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                usage
                exit 1
                ;;
        esac
    done
}

# ------------------------------------------------------------------------------
# Main entry point
# ------------------------------------------------------------------------------

main() {
    parse_args "$@"
    init_logging

    log_info "=== ${SCRIPT_NAME} starting ==="
    [[ "$DRY_RUN" == true ]] && log_warn "Dry-run mode enabled — no changes will be made."

    # TODO: Decide if we need the check deps and load config
    # check_dependencies python3

    # load_config "$CONFIG_FILE"

    poll_for_jobs

    log_success "=== ${SCRIPT_NAME} finished successfully ==="
}

main "$@"
