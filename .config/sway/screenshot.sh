#!/usr/bin/env bash

set -euo pipefail

readonly screenshot_dir="$HOME/Pictures/Screenshots"
mkdir -p "$screenshot_dir"

grim_args=()
if [[ "${1:-}" == "region" ]]; then
    grim_args=(-g "$(slurp)")
fi

grim -t png "${grim_args[@]}" - \
    | tee >(wl-copy --type image/png) \
    | satty \
	--filename - \
	--copy-command wl-copy \
	--actions-on-enter="save-to-file,save-to-clipboard,exit" \
	--actions-on-escape="save-to-file,save-to-clipboard,exit" \
	--output-filename "$screenshot_dir/%Y-%m-%d_%H-%M-%S.png" \
	--disable-notifications
