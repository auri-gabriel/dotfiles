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

# Only replace this user's mybar instance. Let it release the tray first.
for pid in $(pgrep -u "$UID" -x polybar || true); do
  [[ $(tr '\0' '\n' <"/proc/$pid/cmdline" | tail -1) == mybar ]] || continue
  kill "$pid" 2>/dev/null || continue
  for i in {1..30}; do
    kill -0 "$pid" 2>/dev/null || break
    sleep 0.05
  done
done

# Keep the generated config until Polybar exits. i3 already runs this script asynchronously.
polybar -c "${runtime_config}" mybar >>"${log_file}" 2>&1
