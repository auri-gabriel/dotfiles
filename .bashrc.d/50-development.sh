# Small helpers for daily development work.
mkcd() {
    mkdir -p -- "$1" && cd -- "$1"
}

path() {
    tr ':' '\n' <<< "$PATH"
}

help() {
    if (( $# > 0 )); then
        builtin help "$@"
        return
    fi

    cat <<'EOF'
Custom aliases:
  v              Open Neovim
  gst            Show Git status
  lg             Show the Git graph
  zola           Run Zola through Flatpak
  sail           Run Laravel Sail

Custom helpers:
  mkcd DIR       Create DIR and enter it
  croot          Change to the Git repository root
  serve [PORT]   Start a Python HTTP server (default: 8000)
  extract FILE   Extract a common archive format
  path           Print PATH entries one per line
  devcheck       Check development tools and language servers

Use 'alias' or 'declare -f NAME' for more detail.
EOF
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

devcheck() {
    local tool
    local tools=(
        nvim node npm cargo rust-analyzer rustfmt
        typescript-language-server pyright-langserver lua-language-server
        bash-language-server yaml-language-server clangd solargraph pug-lsp
        prettier eslint_d ruff stylua shellcheck shfmt jdtls
    )

    printf '%-32s %s\n' "Tool" "Status"
    printf '%-32s %s\n' "----" "------"
    for tool in "${tools[@]}"; do
        if command -v "$tool" >/dev/null 2>&1; then
            printf '%-32s %s (%s)\n' "$tool" "installed" "$(command -v "$tool")"
        else
            printf '%-32s %s\n' "$tool" "missing"
        fi
    done
}
