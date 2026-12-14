#!/usr/bin/env bash

set -Eeuo pipefail

readonly state_dir="${XDG_STATE_HOME:-${HOME}/.local/state}/polybar"
readonly log_file="${state_dir}/polybar.log"
readonly config_file="${HOME}/.config/polybar/config.ini"

find_device_name() {
  local directory=$1
  local pattern=$2
  local device

  for device in "${directory}"/${pattern}; do
    if [[ -e "${device}" ]]; then
      basename "${device}"
      return 0
    fi
  done
}

prepare_config() {
  local output=$1
  local backlight battery adapter modules_right

  backlight=$(find_device_name /sys/class/backlight '*') || true
  battery=$(find_device_name /sys/class/power_supply 'BAT*') || true
  adapter=$(find_device_name /sys/class/power_supply 'AC*') || true
  [[ -n "${adapter}" ]] || adapter=$(find_device_name /sys/class/power_supply 'ADP*') || true

  modules_right="filesystem pulseaudio"
  if [[ -n "${backlight}" ]]; then
    modules_right+=" backlight"
  fi
  modules_right+=" xkeyboard memory cpu wlan eth"
  if [[ -n "${battery}" ]]; then
    modules_right+=" battery"
  fi
  modules_right+=" date"

  sed \
    -e "s/^modules-right = .*/modules-right = ${modules_right}/" \
    -e "s/^card = .*/card = ${backlight}/" \
    -e "s/^battery = .*/battery = ${battery}/" \
    -e "s/^adapter = .*/adapter = ${adapter}/" \
    "${config_file}" >"${output}"
}

mkdir -p "${state_dir}"

runtime_config=$(mktemp)
trap 'rm -f -- "${runtime_config}"' EXIT
prepare_config "${runtime_config}"

# Terminate already running bar instances
if command -v pkill >/dev/null 2>&1; then
  pkill -x polybar || true
fi
# If all your bars have ipc enabled, you can also use
# polybar-msg cmd quit

# Launch Polybar, using the repository configuration.
polybar -c "${runtime_config}" mybar >>"${log_file}" 2>&1 &
disown

printf 'Polybar launched; logs: %s\n' "${log_file}"

