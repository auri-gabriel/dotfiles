# Fish-like command-line editing for Bash.
# ble.sh must be attached after the other interactive configuration is loaded.
blesh_path="${XDG_DATA_HOME:-$HOME/.local/share}/blesh/ble.sh"
if [[ -r "$blesh_path" ]]; then
    source -- "$blesh_path" --attach=none

    # Keep the compact Readline mode marker and avoid a duplicate ble.sh mode line.
    bleopt keymap_vi_mode_show=
fi
unset blesh_path
