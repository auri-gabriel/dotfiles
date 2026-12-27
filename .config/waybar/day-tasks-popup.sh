#!/usr/bin/env bash

set -euo pipefail

tasks="$(task rc.verbose=0 rc.color=off status:pending due:today export 2>/dev/null || printf '[]')"

task_list="$(jq -r '
    sort_by(.due // "9999-12-31T23:59:59", -(.urgency // 0), (.id // 0))
    | .[]
    | "[\(.id)] \(.description)"
' <<<"$tasks")"

if [[ -z "$task_list" ]]; then
    task_list="No pending tasks due today"
fi

rofi \
    -dmenu \
    -i \
    -no-custom \
    -p "Today" \
    -wayland-layer overlay \
    <<<"$task_list" >/dev/null
