#!/usr/bin/env bash
set -Eeuo pipefail

if [[ -n "${SWAYSOCK:-}" ]] && command -v swaymsg >/dev/null 2>&1; then
  # setxkbmap only changes XWayland clients. Configure Sway's native input
  # devices through IPC so the mapping also works in Wayland applications.
  swaymsg input type:keyboard xkb_layout us >/dev/null
  swaymsg input type:keyboard xkb_options caps:escape >/dev/null
  exit 0
fi

command -v setxkbmap >/dev/null 2>&1 || exit 0

# X11 evdev keycode 66 is Caps Lock. Leave both physical Super keys alone.
xcape="$HOME/.local/bin/xcape"
mapping='#66=Escape'
pattern="^$xcape -t 250 -e [ #]66[ =]Escape$"

setxkbmap -layout us -option '' -option caps:super
# Include every Super_L keycode, including the original left Super.
xmodmap -e "add Mod4 = Super_L"
if [[ -x "$xcape" ]]; then
  if ! pgrep -u "$UID" -f "$pattern" >/dev/null; then
    "$xcape" -t 250 -e "$mapping" || true
    sleep 0.2
  fi
  if pgrep -u "$UID" -f "$pattern" >/dev/null; then
    exit 0
  fi
fi

# Retain the original mapping if xcape cannot start.
setxkbmap -layout us -option '' -option caps:escape
