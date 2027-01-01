# Environment shared by interactive Bash sessions.

export SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-$XDG_RUNTIME_DIR/ssh-agent.socket}"

if [[ -r "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi

export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
    source "$NVM_DIR/nvm.sh"
fi
if [[ -s "$NVM_DIR/bash_completion" ]]; then
    source "$NVM_DIR/bash_completion"
fi

export GOPATH="${GOPATH:-$HOME/go}"
export PATH="$PATH:$HOME/.pub-cache/bin"

if command -v direnv >/dev/null 2>&1; then
    eval "$(direnv hook bash)"
fi
