#!/usr/bin/env bash

set -Eeuo pipefail

readonly state_dir="${XDG_STATE_HOME:-${HOME}/.local/state}/polybar"
readonly log_file="${state_dir}/polybar.log"

mkdir -p "${state_dir}"

# Terminate already running bar instances
if command -v pkill >/dev/null 2>&1; then
  pkill -x polybar || true
fi
# If all your bars have ipc enabled, you can also use
# polybar-msg cmd quit

# Launch Polybar, using the repository configuration.
polybar mybar >>"${log_file}" 2>&1 &
disown

printf 'Polybar launched; logs: %s\n' "${log_file}"

