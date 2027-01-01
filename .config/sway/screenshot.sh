#!/usr/bin/env bash

set -euo pipefail

readonly screenshot_dir="$HOME/Pictures/Screenshots"
mkdir -p "$screenshot_dir"

grim_args=()
if [[ "${1:-}" == "region" ]]; then
    grim_args=(-g "$(slurp)")
fi

if ! command -v satty >/dev/null 2>&1; then
	grim -t png "${grim_args[@]}" - | wl-copy --type image/png
	exit
fi

grim -t ppm "${grim_args[@]}" - | satty \
	--filename - \
	--app-id com.gabm.satty \
	--copy-command wl-copy \
	--actions-on-enter="save-to-file,save-to-clipboard,exit" \
	--actions-on-escape="save-to-file,save-to-clipboard,exit" \
	--output-filename "$screenshot_dir/%Y-%m-%d_%H-%M-%S.png" \
	--disable-notifications
