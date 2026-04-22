#!/bin/bash
#
# Library Name: Discord Webhook Library
# Description: Library providing discord webhook functions for scripts
# Author: Austin Moore
# Date: 2026-04-20
# Version: 0.1.0
#
# Usage: Source this file in your scripts with:
#        source /path/to/discord-webhooks.sh
#        OR
#        . /path/to/discord-webhooks.sh
#
# Configuration (set before sourcing):
#   WEBHOOK_URL     - URL of your discord webhook 
#   AVATAR_URL      - URL of profile picture for the bot (default: none)
#   AVATAR_NAME     - Name of bot that will show up as sender (default: Cloudspacer)
#         
#
# Example:
#   # Console only (default)
#   source /path/to/discord-webhooks.sh
#
#   # Enable file discord-webhooks
#   export WEBHOOK_URL="https://discord.com/api/webhooks/your/url"
#   export AVATAR_URL="https://www.shutterstock.com/image-vector/ide-icon-element-design-600w-2614818623.jpg"
#   export AVATAR_NAME="Codespace Kyle"
#   source /path/to/discord-webhooks.sh
#

# Guard against direct execution
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "Error: This is a library file and should not be executed directly."
    echo "Usage: source ${BASH_SOURCE[0]}"
    return 1
fi

# Guard against multiple sourcing
# Change LOGGING_LOADED to match your library name (e.g., STRING_UTILS_LOADED)
if [[ -n "${DISCORD_WEBHOOKS_LOADED:-}" ]]; then
    return 0
fi
readonly DISCORD_WEBHOOKS_LOADED=1

# Library metadata (optional but recommended)
readonly DISCORD_LIB_NAME=$(basename "${BASH_SOURCE[0]}")
readonly DISCORD_LIB_VERSION="0.1.0"

# Library constants
# Define any constants needed by your library functions

# Color variables
readonly COLOR_SUCCESS="2021216"   # Green
readonly COLOR_FAILURE="16711680"    # Red
readonly COLOR_WARN="16766720"      # Yellow

# Emojis for each log level
readonly EMOJI_TECHNOLOGIST="🧑‍💻 "
readonly EMOJI_SUCCESS="✅ "
readonly EMOJI_FAILURE="❌ "
readonly EMOJI_WARN="⚠️ "

# Library variables
# Define any variables needed by your library functions

# -------------------- REQUIRED --------------------
# WEBHOOK_URL is the url that messages are sent to
# Valid value: Any discord webhook url
# Example: export WEBHOOK_URL="https://discord.com/api/webhooks/your/url" before sourcing
: "${WEBHOOK_URL:? "ERROR: WEBHOOK_URL is required before operating"}"

# -------------------- Optional --------------------
# AVATAR_URL url of discord avatar to be used as the bot photo
# Example: export AVATAR_URL="https://www.shutterstock.com/image-vector/ide-icon-element-design-600w-2614818623.jpg" before sourcing
: "${AVATAR_URL:=https://www.shutterstock.com/image-vector/ide-icon-element-design-600w-2614818623.jpg}"

# AVATAR_NAME name of the bot that is sending the messages
# Example: export AVATAR_NAME="Codespace Kyle" before sourcing
: "${AVATAR_NAME:=Cloudspacer}"

# ==============================================================================
# PUBLIC FUNCTIONS
# ==============================================================================
# These functions are meant to be called by scripts that source this library

# Sends a discord message as a bot using a provided discord webhook
#
# This function takes in a message and a link. The message and link are
# formatted together into a discord message and posted to the provided webhook
# link. The avatar name is set to the one passed or a default, same goes for
# the avatar photo. The message is timestamped as well.
#
# Usage:
#   disc_message "SUCCESS" "deletion" "project" "Your message here" "https://link.to/codespace"
#
# Arguments:
#   $1 - The outcome of creating a codespace
#   $2 - The message string to be sent to discord server
#   $3 - The operation being preformed 
#   $4 - The name of the project
#   $5 - The link to the generated codespace
#
# Returns:
#   None
#
# Example:
#   disc_message "Script started successfully" "https://link.to/codespace"
#   
disc_msg() {
    local outcome="$1"
    local message="$2"
    local operation="$3"
    local project="$4"
    local link=${5:-"No link provided"}
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    # Get color and emoji for this outcome
    local color emoji title_info
    if [[ "$outcome" == "SUCCESS" ]]; then
        color="$COLOR_SUCCESS"
        emoji="$EMOJI_SUCCESS"
        title_info="was successful!"
    elif [[ "$outcome" == "FAILURE" ]]; then
        color="$COLOR_FAILURE"
        emoji="$EMOJI_FAILURE"
        title_info="failed! "
    else
        color="$COLOR_WARN"
        emoji="$EMOJI_WARN"
        title_info="Visit soon to reset time!"
    fi

    
    # Build discord message title
    local title
    title="${emoji}${EMOJI_TECHNOLOGIST} [${outcome}] Codespace for ${project} ${operation} ${title_info}"

    local payload
    payload=$(jq -n \
        --arg avatar_url    "$AVATAR_URL" \
        --arg username      "$AVATAR_NAME" \
        --arg title         "$title" \
        --argjson color     "$color" \
        --arg project       "$project" \
        --arg operation     "$operation" \
        --arg outcome       "$outcome" \
        --arg message       "$message" \
        --arg link          "$link" \
        --arg footer        "${AVATAR_NAME} • ${timestamp}" \
        --arg icon          "$AVATAR_URL" \
        '{  avatar_url: $avatar_url,
            username: $username,
            embeds: [{
                title: $title,
                color: $color,
                fields: [
                    {name: "Project",   value: $project,   inline: true},
                    {name: "Operation", value: $operation, inline: true},
                    {name: "Outcome",   value: $outcome,   inline: true},
                    {name: "Message",   value: $message,   inline: true},
                    {name: "Link",      value: $link,      inline: true}
            ],
            footer: {text: $footer, icon_url: $icon}
        }]}')
    
    
    status_code=$(curl -H "Content-Type: application/json" \
         -X POST -d "$payload" \
         -s -o /dev/null -w "%{http_code}" "$WEBHOOK_URL")
    if [[ "$status_code" == "204" ]]; then
        echo "SUCCESS: Discord message sent successfully. Status code: ${status_code}"
    else
        echo "ERROR: Could not send discord message. Status code: ${status_code}"
    fi
}

# Sends a failure message to the discord channel
# Usage: disc_msg_failure "message" "operation" "project"
# Arguments:
#   $1 - The message to be sent
#   $2 - The operation being preformed 
#        Valid inputs: creation, removal
#   $3 - The name of the project
# Returns:
#   None
disc_msg_failure() {
    disc_msg "FAILURE" "$1" "$2" "$3"
}

# Sends a success message to the discord channel
# Usage: disc_msg_success "message" "operation" "project" "https://link.to/codespace" 
# Arguments:
#   $1 - The message to log
#   $2 - The operation being preformed 
#        Valid inputs: creation, removal
#   $3 - The name of the project
#   $4 - The optional link of the codespace
#        Valid inputs: "https://link.to/codespace", "NA"
# Returns:
#   None
disc_msg_success() {
    disc_msg "SUCCESS" "$1" "$2" "$3" "$4"
}

# Sends a warning message to the discord channel
# Usage: disc_msg_warn "message" "operation" "project"
# Arguments:
#   $1 - The message to be sent
#        "Pending removal"
#   $2 - The operation being preformed 
#        Valid inputs: "will be removed"
#   $3 - The name of the project
# Returns:
#   None
disc_msg_warn() {
    disc_msg "WARNING" "$1" "$2" "$3"
}

# ==============================================================================
# INITIALIZATION
# ==============================================================================
# Any initialization code that should run when the library is sourced
# (Keep this minimal)

if ! command -v curl &> /dev/null; then
    echo "Curl is not installed, this is a main dependancy. Please install curl and try again."
    return 1
fi

if ! command -v jq &> /dev/null; then
    echo "jq is not installed, this is a main dependancy. Please install jq and try again."
    return 1
fi

#
# Optional: Announce library is loaded (useful for debugging)
# echo "[INFO] $LIB_NAME v$LIB_VERSION loaded" >&2


# ==============================================================================
# TESTING YOUR LIBRARY
# ==============================================================================
# 1. Create a test script that sources this library:
#    #!/bin/bash
#    export WEBHOOK_URL="https://discord.com/api/webhooks/your/url"
#    source ./discord-webhooks.sh
#    disc_msg_success "Codespace created" "creation" "my-project" "https://link.to/codespace"
#    disc_msg_failure "Codespace creation failed" "creation" "my-project"
#
# 2. Validate with: shellcheck discord-webhooks.sh
#
# 3. To test the direct execution guard:
#    chmod +x discord-webhooks.sh
#    ./discord-webhooks.sh  # Should show error message
# ==============================================================================
