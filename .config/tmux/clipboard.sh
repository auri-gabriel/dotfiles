#!/usr/bin/env bash

set -Eeuo pipefail

if command -v wl-copy >/dev/null 2>&1; then
    exec wl-copy
fi

if command -v xclip >/dev/null 2>&1; then
    exec xclip -selection clipboard
fi

if command -v xsel >/dev/null 2>&1; then
    exec xsel --clipboard --input
fi

if command -v pbcopy >/dev/null 2>&1; then
    exec pbcopy
fi

# Keep copy-mode usable on systems without a clipboard utility.
cat >/dev/null
