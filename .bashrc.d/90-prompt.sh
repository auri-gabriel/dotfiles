if [[ -r "$HOME/.fzf.bash" ]]; then
    source "$HOME/.fzf.bash"
fi

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

if [[ ${BLE_VERSION-} ]]; then
    ble-attach
fi
