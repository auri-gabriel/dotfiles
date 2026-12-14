# Small helpers for daily development work.
mkcd() {
    mkdir -p -- "$1" && cd -- "$1"
}

path() {
    tr ':' '\n' <<< "$PATH"
}

croot() {
    local root
    root="$(git rev-parse --show-toplevel 2>/dev/null)" || return
    cd -- "$root"
}

serve() {
    local port="${1:-8000}"
    python3 -m http.server "$port"
}

extract() {
    [[ -f "$1" ]] || { echo "File not found: $1" >&2; return 1; }
    case "$1" in
        *.tar.gz|*.tgz) tar -xzf "$1" ;;
        *.tar.bz2|*.tbz2) tar -xjf "$1" ;;
        *.tar.xz|*.txz) tar -xJf "$1" ;;
        *.tar) tar -xf "$1" ;;
        *.zip) unzip "$1" ;;
        *.gz) gunzip "$1" ;;
        *) echo "Unsupported archive: $1" >&2; return 1 ;;
    esac
}
