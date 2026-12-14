if [[ -r "$HOME/.fzf.bash" ]]; then
    source "$HOME/.fzf.bash"
fi

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

if [[ ${BLE_VERSION-} ]]; then
    function dotfiles_bash_prompt_vi_mode() {
        local mode='\q{dotfiles/vi-mode}'

        [[ $PS1 == *$'\n'* ]] || return 0
        PS1=${PS1/$'\n'/$'\n'"$mode"}
    }

    function ble/prompt/backslash:dotfiles/vi-mode() {
        local mode
        ble/keymap:vi/script/get-mode

        case $mode in
        ([iR]*) ble/prompt/print $'\e[48;5;4m\e[1;38;5;0m I \e[0m' ;;
        (*) ble/prompt/print $'\e[48;5;2m\e[1;38;5;0m N \e[0m' ;;
        esac
    }

    blehook PRECMD!='dotfiles_bash_prompt_vi_mode'
    ble-attach

    # Disable ble.sh's separate mode line. The marker is part of PS1 instead.
    bleopt keymap_vi_mode_show= 2>/dev/null || :
fi
