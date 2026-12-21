#!/usr/bin/env bash

set -Eeuo pipefail

readonly STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/waybar-clock-iso"
readonly WAYBAR_SIGNAL=8

current_format() {
    if [[ -e "$STATE_FILE" ]]; then
        date '+%Y-%m-%d  %H:%M:%S%:z'
    else
        date '+%a %d %b   %H:%M'
    fi
}

toggle_format() {
    if [[ -e "$STATE_FILE" ]]; then
        rm -- "$STATE_FILE"
    else
        : >"$STATE_FILE"
    fi

    pkill --signal "RTMIN+${WAYBAR_SIGNAL}" --exact waybar || true
}

case "${1:-print}" in
    --toggle)
        toggle_format
        ;;
    print)
        current_format
        ;;
    *)
        printf 'Usage: %s [--toggle]\n' "$0" >&2
        exit 2
        ;;
esac
