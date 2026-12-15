# Use the terminal palette and keep existing user overrides.
export BAT_THEME="${BAT_THEME:-gruvbox-dark}"
export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:---height=80% --layout=reverse --border}"
if command -v fd >/dev/null; then
    export FZF_DEFAULT_COMMAND="${FZF_DEFAULT_COMMAND:-fd --type f}"
    export FZF_CTRL_T_COMMAND="${FZF_CTRL_T_COMMAND:-fd --type f --type d}"
    export FZF_ALT_C_COMMAND="${FZF_ALT_C_COMMAND:-fd --type d}"
fi
alias bcat='bat'
alias rgi='rg --smart-case'
alias jsonpp='jq .'
alias yamlpp='yq .'

vf() {
    local file
    IFS= read -r -d '' file < <(
        fd -0 -t f | fzf --read0 --print0 --preview 'bat --color=always --line-range=:300 -- {}'
    ) || return
    nvim -- "$file"
}

# Use tabs so colons in paths and matches are safe.
vs() {
    local file line rest
    IFS=$'\t' read -r file line rest < <(
        rg --json -S -e "${1:-.}" . |
            jq -r 'select(.type=="match") | .data | select(.path.text != null) |
                .path.text + "\t" + ([.line_number, .lines.text] | @tsv)' |
            fzf --delimiter=$'\t' --preview 'bat --color=always -n -H {2} -- {1}' \
                --preview-window='+{2}-/2'
    ) || return
    nvim "+$line" -- "$file"
}

proj() {
    local dir
    dir=$({ zoxide query -l; fd --no-ignore-parent -t d -d 1 . "$HOME/Projects" "$HOME/Learning"; } |
        awk '{sub(/\/$/,"")} NF && !seen[$0]++' | fzf --no-sort) || return
    cd -- "$dir"
}
