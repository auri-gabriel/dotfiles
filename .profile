if [[ -r "$HOME/.bash_profile" ]]; then
    source "$HOME/.bash_profile"
elif [[ -r "$HOME/.bashrc" ]]; then
    source "$HOME/.bashrc"
fi
