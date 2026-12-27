#!/usr/bin/env bash

set -euo pipefail

tasks="$(task rc.verbose=0 rc.color=off status:pending export 2>/dev/null || printf '[]')"

current_task="$(jq -r '
    [ .[] | select((.tags // []) | index("now")) ]
    | sort_by(-(.urgency // 0), (.id // 0))
    | .[0].description // empty
' <<<"$tasks")"

if [[ -z "$current_task" ]]; then
    current_task="$(jq -r '
    [ .[] | select((.tags // []) | index("next")) ]
    | sort_by(-(.urgency // 0), (.id // 0))
    | .[0].description // empty
    ' <<<"$tasks")"
fi

if [[ -z "$current_task" ]]; then
    jq -cn '{text: "Next: none", tooltip: "No pending task tagged +now or +next", class: "empty"}'
else
    jq -cn --arg task "$current_task" '{text: ("Next: " + $task), tooltip: $task, class: "active"}'
fi
