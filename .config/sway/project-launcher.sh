#!/usr/bin/env bash

set -euo pipefail

projects_root="${FOCUS_PROJECTS_ROOT:-$HOME/Projects}"

if [[ ! -d "$projects_root" ]]; then
    notify-send "Project launcher" "Project directory not found: $projects_root" 2>/dev/null || true
    exit 1
fi

mapfile -d '' project_paths < <(find "$projects_root" -mindepth 1 -maxdepth 1 -type d -print0 | sort -z)

if ((${#project_paths[@]} == 0)); then
    notify-send "Project launcher" "No projects found in $projects_root" 2>/dev/null || true
    exit 1
fi

project_entries=()
for project_path in "${project_paths[@]}"; do
    project_name="${project_path##*/}"
    project_entries+=("$project_name	$project_path")
done

selection="$(printf '%s\n' "${project_entries[@]}" | rofi -dmenu -i -p 'Project' -format s || true)"
[[ -n "$selection" ]] || exit 0

project_path="${selection#*$'\t'}"
project_name="${project_path##*/}"
session_name="focus-${project_name,,}"
session_name="${session_name//[^a-z0-9_-]/-}"

exec alacritty --working-directory "$project_path" -e tmux new-session -A -s "$session_name" -c "$project_path"
