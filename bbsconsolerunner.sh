#!/bin/bash
# bbsconsolerunner.sh — Wrapper for running local console games# 
# Copyright (C) 2025 Jordan McGilvray
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License.
# 
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
# 
# You should have received a copy of the GNU General Public License
# along with this program. If not, see <https://www.gnu.org/licenses/>.
#
# ========= Notes =========
# This script reads the current BBS username from the dropfile
# ($SBBSNODE/XTRN.DAT, line 3) and runs a local console game
# configured in bbsconsolegames.conf. Saves are stored per-user
# in a standardized directory.

# ========== Configuration ==========
set -euo pipefail
export TERM=ansi

BASE_DIR="/opt/sbbs/doors/consolegames"
SAVE_BASE_DIR="$BASE_DIR/saves"
GAME_BASE_DIR="$BASE_DIR/games"
LOG_BASE_DIR="/opt/sbbs/sbbs/logs"
USERNAME_MAP="$BASE_DIR/usernames.map"
LOG_FILE="$LOG_BASE_DIR/bbsconsolerunner.log"
GAME_CONFIG_FILE="$(dirname "$0")/bbsconsolegames.conf"
VERSION="1.1.0"

DEBUG=false

# === Logging helper ===
log_debug() {
    if [[ "$DEBUG" == true ]]; then
        mkdir -p "$(dirname "$LOG_FILE")"
        echo "$(date '+%F %T') DEBUG: $*" >> "$LOG_FILE"
    fi
}

# === Sanitize helper ===
sanitize_string() {
    local raw="$1"
    echo "$raw" | tr -dc '[:alnum:]_-'
}

# === Map username to sanitized version ===
map_username() {
    local raw="$1"
    local map_file="$2"

    # Ensure map file exists
    mkdir -p "$(dirname "$map_file")"
    touch "$map_file"

    # Normalize username: lowercase and trim whitespace
    raw=$(echo "$raw" | tr '[:upper:]' '[:lower:]' | xargs)

    # Check if username already mapped (case-insensitive)
    local existing
    existing=$(awk -F: -v user="$raw" 'BEGIN{IGNORECASE=1} $1==user {print $2; exit}' "$map_file" || true)

    if [[ -n "$existing" ]]; then
        echo "$existing"
        log_debug "Reusing sanitized username: $existing"
    else
        local sanitized
        sanitized=$(sanitize_string "$raw")
        echo "${raw}:${sanitized}" >> "$map_file"
        log_debug "Added new sanitized username: $sanitized"
        echo "$sanitized"
    fi
}

# === Parse options ===
while getopts ":dbhv" opt; do
    case "$opt" in
        d) DEBUG=true ;;
        b) DEBUG=true ;;
        h)
            echo "Usage: $0 [-d] [-b] <game_name>"
            echo "  -d : Enable debug logging"
            echo "  -b : Enable debug logging"
            echo "  -h : Show help"
            echo "  -v : Show version"
            exit 0
            ;;
        v)
            echo "$0 version $VERSION"
            exit 0
            ;;
        \?)
            echo "Unknown option: -$OPTARG" >&2
            exit 1
            ;;
    esac
done
shift $((OPTIND - 1))

# === Determine the username from dropfile ===
DROPFILE="$SBBSNODE/XTRN.DAT"
if [[ ! -f "$DROPFILE" ]]; then
    echo "Error: Dropfile not found: $DROPFILE" >&2
    exit 1
fi
raw_username=$(sed -n '3p' "$DROPFILE" | tr -d '\r\n')
sanitized_username=$(map_username "$raw_username" "$USERNAME_MAP")

# === Check required argument (game name) ===
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 [-d] [-b] <game_name>" >&2
    exit 1
fi
game_name="$1"

# === Validate game exists in config ===
game_config=$(grep "^$game_name|" "$GAME_CONFIG_FILE" || true)
if [[ -z "$game_config" ]]; then
    echo "Unknown game: $game_name" >&2
    exit 1
fi

# === Parse the game configuration ===
IFS='|' read -r _ game_path supports_save default_args <<< "$game_config"

# === Setup save directory per game/user ===
game_save_dir="$SAVE_BASE_DIR/$game_name/$sanitized_username"
mkdir -p "$game_save_dir"
log_debug "Save directory: $game_save_dir"

# === Change to the save directory ===
cd "$game_save_dir" || exit 1
log_debug "Changed directory to: $(pwd)"

# === Run the game ===
log_debug "Running: $game_path $default_args"
exec "$game_path" $default_args
