# Return when Bash is not interactive. This file is also sourced by some tools.
[[ $- == *i* ]] || return

if [[ -r /etc/bashrc ]]; then
    source /etc/bashrc
fi

for rc in "$HOME"/.bashrc.d/*.sh; do
    [[ -r "$rc" ]] && source "$rc"
done
unset rc
