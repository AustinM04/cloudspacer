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

# create log directory and file
init_logging() {
    mkdir -p "$LOG_DIR" || {
        echo "ERROR: Cannot create log directory: $LOG_DIR" >&2
        exit 1
    }
    touch "$LOG_FILE"
}

# temp logging
log_info() {
    local message="$1"
    local timestamp
    timestamp="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "${timestamp} [INFO]  ${SCRIPT_NAME}: ${message}" | tee -a "$LOG_FILE"
}

loop_logs() {
    # loop through log files and perform actions for each file
    shopt -s nullglob
    for file in "${ACCESS_LOGS}"/*.log; do
        process_log "$file"
    done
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
    local access_unix=$(date -d "$timestamp" +%s)
    local now_unix=$(date +%s)
    local age=$(( (now_unix - access_unix) / 86400))

    # based on the time since access, perform different actions
    if (( age >= CONTAINER_DELETE ));  then
        # TODO: replace with webhooks
        log_info "Deleting container $name"

        # handle container removal
        docker stop "$name" 2>/dev/null
        docker rm "$name" 2>/dev/null

        # handle dependency removal
        # remove logfile
        rm -f "${logfile}"

        # remove .conf file
        rm -f "${NGINX_DIR}/${name}.conf"

        # remove project data
        rm -rf "${PROJECTS_DIR}/${name}/"

        # flag to reload nginx
        RELOAD_NGINX=1

    elif (( age >= CONTAINER_WARN )); then
        # TODO: replace with webhooks
        log_info "Container $name appears to be unused. Will be deleted soon"
    else 
        :
    fi
}

main() {
    init_logging
    loop_logs
    [[ "$RELOAD_NGINX" -eq 1 ]] && docker exec webserver nginx -s reload
}

main "$@"