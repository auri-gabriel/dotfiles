# Add a directory to PATH only when it is not already present.
path_prepend() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) PATH="$1${PATH:+:$PATH}" ;;
    esac
}

path_prepend "$HOME/.local/bin"
path_prepend "$HOME/bin"
path_prepend "$HOME/go/bin"
path_prepend "$HOME/flutter/bin"
export PATH
unset -f path_prepend
