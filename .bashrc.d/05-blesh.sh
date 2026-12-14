# Fish-like command-line editing for Bash.
# ble.sh must be attached after the other interactive configuration is loaded.
blesh_path="${XDG_DATA_HOME:-$HOME/.local/share}/blesh/ble.sh"
if [[ -r "$blesh_path" ]]; then
    source -- "$blesh_path" --attach=none

fi
unset blesh_path
