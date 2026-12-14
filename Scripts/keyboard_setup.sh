#!/usr/bin/env bash

set -Eeuo pipefail

command -v setxkbmap >/dev/null 2>&1 || exit 0

setxkbmap us
setxkbmap -option caps:escape

