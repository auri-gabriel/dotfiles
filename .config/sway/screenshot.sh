#!/usr/bin/env bash

set -euo pipefail

readonly screenshot_dir="$HOME/Pictures/Screenshots"
readonly screenshot_file="$screenshot_dir/$(date '+%Y-%m-%d_%H-%M-%S').png"
mkdir -p "$screenshot_dir"

grim_args=()
if [[ "${1:-}" == "region" ]]; then
    grim_args=(-g "$(slurp)")
fi

grim -t png "${grim_args[@]}" "$screenshot_file"
wl-copy --type image/png < "$screenshot_file"

if ! command -v satty >/dev/null 2>&1; then
	exit 0
fi

satty \
	--filename "$screenshot_file" \
	--app-id satty \
	--copy-command wl-copy \
	--actions-on-enter="save-to-file,save-to-clipboard,exit" \
	--actions-on-escape="save-to-file,save-to-clipboard,exit" \
	--output-filename "$screenshot_file" \
	--disable-notifications
