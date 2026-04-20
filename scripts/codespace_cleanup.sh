#!/bin/bash

# this script will look through all nginx log files. 
# containers that are WARN days old will be warned about impending deletion
# containeres taht are DELETE days old will be stopped and deleted
# when a container is deleted, its nginx file, nginx log file, and associated project files should be deleted

# the same name is used for everything, so the name of the .log file should be the name of the container, as well as its project files


readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"
readonly ACCESS_LOGS="${SCRIPT_DIR}/../access_logs"

# time (in days)
readonly CONTAINER_WARN_A=3
readonly CONTAINER_ARCHIVE=7
readonly CONTAINER_WARN_B=10
readonly CONTAINER_DELETE=14

loop_logs() {
    # loop through log files and perform actions for each file
    shopt -s nullglob
    for file in "${ACCESS_LOGS}"/*.log; do
        process_log "$file"
    done
}

process_log() {
    local logfile="$1"

    # get the timestamp from the last line (most recent access)
    local last_line
    last_line=$(tail -n 1 "${logfile}")

    [[ -z "$last_line" ]] && return 0
    local timestamp=$(echo "$last_line" | grep -o '\[[^]]*\' | tr -d '[]')

    # compare the timestamp harvested to current time (time since access)
    local access_unix=$(date -d "$timestamp" +%s)
    local now_unix=$(date +%s)
    local age=$(( (now_unix - access_unix) / 86400))

    # based on the time since access, perform different actions
    if (( age >= CONTAINER_DELETE ));  then
        echo ""
    elif (( age >= CONTAINER_WARN_B )); then
        echo ""
    elif (( age >= CONTAINER_ARCHIVE )); then
        echo ""
    elif (( age >= CONTAINER_WARN_A )); then
        echo ""
    else 
        echo ""
    fi
}

main() {
    loop_logs
}

main "$@"