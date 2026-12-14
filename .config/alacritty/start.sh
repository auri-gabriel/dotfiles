#!/usr/bin/env bash

set -Eeuo pipefail

if [[ -n "${TMUX-}" ]]; then
    exec bash -l
fi

if command -v tmux >/dev/null 2>&1; then
    exec tmux new-session -A -s main
fi

exec bash -l
