#!/usr/bin/env bash

set -Eeuo pipefail

script_name="$(basename "$0")"
readonly script_name

log() {
  printf '[%s] %s\n' "$script_name" "$*"
}

warn() {
  printf '[%s] WARNING: %s\n' "$script_name" "$*" >&2
}

declare -A tools=(
  [tsc]='TypeScript native LSP'
  [pyright-langserver]='Pyright'
  [perlnavigator]='Perl language server'
  [bash-language-server]='Bash language server'
  [vscode-html-language-server]='HTML language server'
  [vscode-css-language-server]='CSS language server'
  [vscode-json-language-server]='JSON language server'
  [vscode-eslint-language-server]='ESLint language server'
  [yaml-language-server]='YAML language server'
  [intelephense]='PHP language server'
  [eslint_d]='ESLint language server dependency'
  [clangd]='C/C++ language server'
  [pug-lsp]='Pug language server'
  [lua-language-server]='Lua language server'
  [ltex-ls-plus]='LTeX language server'
  [rust-analyzer]='Rust language server'
  [codelldb]='Rust debugger'
  [jdtls]='Java language server'
)

missing=0
for tool in "${!tools[@]}"; do
  if command -v "$tool" >/dev/null 2>&1; then
    log "OK: ${tools[$tool]} ($tool -> $(command -v "$tool"))"
  else
    warn "MISSING: ${tools[$tool]} ($tool)"
    missing=$((missing + 1))
  fi
done

if command -v tsc >/dev/null 2>&1; then
  tsc_version="$(tsc --version)"
  log "TypeScript compiler: ${tsc_version}"
fi

if command -v nvim >/dev/null 2>&1; then
  log "Neovim LSP health summary:"
  nvim --headless -u NONE +'checkhealth vim.lsp' +q 2>&1 | sed -n '1,35p'
fi

if (( missing > 0 )); then
  warn "${missing} language tool(s) are missing. Run install-language-tools.sh."
  exit 1
fi

log "All configured language tools are available."
