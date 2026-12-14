if [[ -r "$HOME/.fzf.bash" ]]; then
    source "$HOME/.fzf.bash"
fi

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

if [[ ${BLE_VERSION-} ]]; then
    ble-attach

    # Keep the compact Readline mode marker and avoid a duplicate ble.sh mode line.
    bleopt keymap_vi_mode_show= 2>/dev/null || :
fi
