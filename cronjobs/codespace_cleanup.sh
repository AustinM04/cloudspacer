#!/bin/bash

# this script will look through all nginx log files. 
# containers that are WARN days old will be warned about impending deletion
# containeres taht are DELETE days old will be stopped and deleted
# when a container is deleted, its nginx file, nginx log file, and associated project files should be deleted

# the same name is used for everything, so the name of the .log file should be the name of the container, as well as its project files


readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"
readonly LOG_DIR="${SCRIPT_DIR}/../logs"
readonly LOG_FILE="${LOG_DIR}/${SCRIPT_NAME%.sh}.log"
readonly NGINX_DIR="${SCRIPT_DIR}/../nginx/conf/codespaces"
readonly PROJECTS_DIR="${SCRIPT_DIR}/../projects"
readonly ACCESS_LOGS="${SCRIPT_DIR}/../access_logs"

RELOAD_NGINX=0

# time (in days)
readonly CONTAINER_WARN=3
readonly CONTAINER_DELETE=14

# logging library
source "${SCRIPT_DIR}/../libs/logging.sh"

# webhooks library
source "${SCRIPT_DIR}/../libs/discord-webhooks.sh"


loop_logs() {
    # loop through log files and perform actions for each file
    shopt -s nullglob
    log_info "Beginning codespace cleanup..."
    for file in "${ACCESS_LOGS}"/*.log; do
        process_log "$file"
    done
    log_info "Codespace cleanup complete!"
}

process_log() {
    local logfile="$1"

    local name
    name="$(basename "$logfile" .log)"

    # get the timestamp from the last line (most recent access)
    local last_line
    last_line=$(tail -n 1 "${logfile}")

    [[ -z "$last_line" ]] && return 0
    local timestamp
    timestamp=$(echo "$last_line" | grep -o '\[[^]]*\]' | tr -d '[]')

    # compare the timestamp harvested to current time (time since access)
    local parsed_timestamp
    parsed_timestamp=$(echo "$timestamp" | sed 's|/| |g; s|:| |1')
    local access_unix
    access_unix=$(date -d "$parsed_timestamp" +%s 2>/dev/null)
    if [[ -z "$access_unix" ]]; then
        log_error "Failed to parse timestamp '$timestamp' from $logfile — skipping"
        return 0
    fi
    local now_unix=$(date +%s)
    local age=$(( (now_unix - access_unix) / 86400))

    # skip non-codespace containers (only process theia-ide containers)
    local container_image
    container_image=$(docker inspect --format='{{.Config.Image}}' "$name" 2>/dev/null || true)
    if [[ "$container_image" != *"theia"* ]]; then
        log_info "Skipping $name (not a codespace container)"
        return 0
    fi

    # based on the time since access, perform different actions
    if (( age >= CONTAINER_DELETE ));  then
        log_info "Deleting container $name"

        # handle container removal
        if docker stop "$name" 2>/dev/null; then
            log_info "Container $name stopped"
            disc_msg_success "Container stopped" "removal" "$name"
        else 
            log_error "Could not stop container $name! Could already be stopped"
            disc_msg_failure "Stop failed or already stopped" "removal" "$name"
        fi

        if docker rm "$name" 2>/dev/null; then
            log_info "Container $name removed"
            disc_msg_success "Container deleted" "removal" "$name"
        else 
            log_error "Could not remove container $name!"
            disc_msg_failure "Container deletion failed" "removal" "$name"
        fi

        # handle dependency removal
        # remove logfile
        if rm -f "${logfile}"; then
            log_info "$logfile removed"
        else
            log_error "Error removing $logfile"
        fi

        # remove .conf file
        if rm -f "${NGINX_DIR}/${name}.conf"; then
            log_info "${name}.conf removed"
        else
            log_error "Error removing ${name}.conf"
        fi

        # remove project data
        if rm -rf "${PROJECTS_DIR}/${name}/"; then
            log_info "Project data removed (${PROJECTS_DIR}/${name}/)"
        else
            log_error "Error removing project data (${PROJECTS_DIR}/${name}/)"
        fi

        # flag to reload nginx
        RELOAD_NGINX=1

    elif (( age >= CONTAINER_WARN )); then
        # warn about impending deletion
        disc_msg_warn "Inactive for 3+ days" "removal pending" "$name"
        log_info "Warning sent about container $name"
    else 
        :
    fi
}

main() {
    loop_logs
    [[ "$RELOAD_NGINX" -eq 1 ]] && docker exec webserver nginx -s reload
}

main "$@"