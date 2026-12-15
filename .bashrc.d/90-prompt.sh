if [[ -r "$HOME/.fzf.bash" ]]; then
    source "$HOME/.fzf.bash"
fi

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

# Register directory tracking after Starship installs its prompt.
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi
