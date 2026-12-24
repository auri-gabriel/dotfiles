#!/usr/bin/env bash

set -Eeuo pipefail

if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  source /etc/os-release
fi

script_name="$(basename "$0")"
readonly script_name
readonly local_bin="${HOME}/.local/bin"
readonly jdtls_root="${XDG_DATA_HOME:-${HOME}/.local/share}/jdtls"
readonly java_format_root="${XDG_DATA_HOME:-${HOME}/.local/share}/google-java-format"
readonly ltex_root="${XDG_DATA_HOME:-${HOME}/.local/share}/ltex-ls-plus"
readonly codelldb_root="${XDG_DATA_HOME:-${HOME}/.local/share}/codelldb"

log() {
  printf '[%s] %s\n' "$script_name" "$*"
}

warn() {
  printf '[%s] WARNING: %s\n' "$script_name" "$*" >&2
}

die() {
  printf '[%s] ERROR: %s\n' "$script_name" "$*" >&2
  exit 1
}

run_root() {
  if [[ "${EUID}" -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    die "This step requires root privileges, but sudo is not available: $*"
  fi
}

install_system_packages() {
  local packages=()

  if [[ "${SKIP_SYSTEM_PACKAGES:-0}" == "1" ]]; then
    warn "Skipping system packages because SKIP_SYSTEM_PACKAGES=1."
    return
  fi

  case "${ID:-}" in
    fedora)
      packages=(java-25-openjdk-devel python3 python3-pip ShellCheck clang-tools-extra golang git make gawk curl tar gzip unzip)
      run_root dnf install -y "${packages[@]}"
      ;;
    debian|ubuntu)
      packages=(openjdk-25-jdk python3 python3-pip shellcheck shfmt clangd golang git make gawk curl tar gzip unzip)
      run_root apt-get update
      run_root apt-get install -y "${packages[@]}"
      ;;
    arch)
      packages=(jdk-openjdk python python-pip shellcheck shfmt clang go git make gawk curl tar gzip unzip)
      run_root pacman -Sy --needed --noconfirm "${packages[@]}"
      ;;
    *)
      die "Unsupported distribution '${ID:-unknown}'. Install Java 25+, curl, tar, gzip, and unzip manually."
      ;;
  esac
}

install_shell_tools() {
  if [[ "${SKIP_SYSTEM_PACKAGES:-0}" == "1" ]]; then
    warn "Skipping optional shell tools because SKIP_SYSTEM_PACKAGES=1."
    return
  fi

  case "${ID:-}" in
    fedora)
      run_root dnf install -y zoxide direnv fzf ripgrep fd-find bat || warn "Some optional shell tools could not be installed."
      ;;
    debian|ubuntu)
      run_root apt-get install -y direnv fzf ripgrep fd-find bat || warn "Some optional shell tools could not be installed."
      ;;
    arch)
      run_root pacman -Sy --needed --noconfirm zoxide direnv fzf ripgrep fd bat || warn "Some optional shell tools could not be installed."
      ;;
  esac
}

install_node_tools() {
  command -v npm >/dev/null 2>&1 || die "npm is required to install JavaScript and TypeScript tools."

  log "Installing TypeScript native LSP and Node-based language tools with npm."
  npm install --global \
    typescript \
    pyright \
    perlnavigator-server \
    bash-language-server \
    yaml-language-server \
    @t1ckbase/vscode-langservers-extracted \
    intelephense \
    prettier \
    eslint_d
}

install_shfmt() {
  if command -v shfmt >/dev/null 2>&1; then
    log "shfmt is already installed: $(command -v shfmt)"
    return
  fi

  if command -v go >/dev/null 2>&1; then
    log "Installing shfmt with Go."
    mkdir -p "$local_bin"
    GOBIN="$local_bin" go install mvdan.cc/sh/v3/cmd/shfmt@latest
  else
    warn "Go is not installed. Install Go, then rerun this script for shfmt."
  fi
}

install_rust_tools() {
  if command -v rustup >/dev/null 2>&1; then
    log "Installing Rust Analyzer and rustfmt with rustup."
    rustup component add rust-analyzer rustfmt
  elif [[ "${ID:-}" == "fedora" ]] && run_root dnf install -y rust-analyzer rustfmt; then
    :
  elif [[ "${ID:-}" == "arch" ]]; then
    run_root pacman -Sy --needed --noconfirm rust-analyzer rust
  elif [[ "${ID:-}" == "debian" || "${ID:-}" == "ubuntu" ]]; then
    warn "rustup is not installed. Install rustup from https://rustup.rs, then rerun this script."
  else
    warn "rustup is not installed. Install Rust and rust-analyzer manually."
  fi

  if command -v cargo >/dev/null 2>&1 && ! command -v stylua >/dev/null 2>&1; then
    log "Installing StyLua with Cargo."
    cargo install stylua --locked
  fi
}

install_codelldb() {
  if command -v codelldb >/dev/null 2>&1; then
    log "CodeLLDB is already installed: $(command -v codelldb)"
    return
  fi

  command -v curl >/dev/null 2>&1 || {
    warn "curl is required to download CodeLLDB."
    return
  }
  command -v unzip >/dev/null 2>&1 || {
    warn "unzip is required to install CodeLLDB."
    return
  }

  local architecture api_url release release_tag asset_url asset_name
  local version temp_dir install_dir adapter_bin
  case "$(uname -m)" in
    x86_64) architecture="x64" ;;
    aarch64|arm64) architecture="arm64" ;;
    *)
      warn "Unsupported architecture for CodeLLDB: $(uname -m)"
      return
      ;;
  esac

  api_url="https://api.github.com/repos/vadimcn/codelldb/releases/latest"
  release="$(curl --fail --silent --show-error --location "$api_url")" || {
    warn "Could not read CodeLLDB releases."
    return
  }
  asset_url="$(printf '%s\n' "$release" \
    | grep -oE '"browser_download_url": "[^"]*codelldb-linux-'"${architecture}"'[^" ]*\.vsix"' \
    | sed -E 's/^"browser_download_url": "//; s/"$//' \
    | head -n 1 || true)"
  [[ -n "$asset_url" ]] || {
    warn "Could not find a Linux ${architecture} CodeLLDB release."
    return
  }

  release_tag="$(printf '%s\n' "$release" \
    | sed -nE 's/.*"tag_name": "([^"]+)".*/\1/p' \
    | head -n 1)"
  [[ -n "$release_tag" ]] || {
    warn "Could not determine the CodeLLDB release version."
    return
  }

  asset_name="$(basename "$asset_url")"
  version="$release_tag"
  install_dir="${codelldb_root}/${version}"
  adapter_bin="${install_dir}/extension/adapter/codelldb"

  if [[ -x "$adapter_bin" ]]; then
    log "CodeLLDB ${version} is already installed."
    mkdir -p "$local_bin"
    ln -sfn "$adapter_bin" "${local_bin}/codelldb"
    return
  fi

  temp_dir="$(mktemp -d)"
  trap 'rm -rf "$temp_dir"' RETURN
  log "Installing CodeLLDB ${version} under ${install_dir}."
  mkdir -p "$install_dir" "$local_bin"
  curl --fail --silent --show-error --location "$asset_url" \
    -o "${temp_dir}/${asset_name}"
  unzip -q "${temp_dir}/${asset_name}" -d "$install_dir"

  if [[ -x "$adapter_bin" ]]; then
    ln -sfn "$adapter_bin" "${local_bin}/codelldb"
  else
    warn "CodeLLDB was extracted, but its adapter was not found at ${adapter_bin}."
  fi
}

install_python_tools() {
  if command -v ruff >/dev/null 2>&1; then
    log "Ruff is already installed: $(command -v ruff)"
  elif [[ "${SKIP_SYSTEM_PACKAGES:-0}" != "1" && "${ID:-}" == "fedora" ]] \
    && run_root dnf install -y ruff; then
    :
  elif command -v uv >/dev/null 2>&1; then
    log "Installing Ruff with uv."
    uv tool install ruff
  elif command -v pipx >/dev/null 2>&1; then
    log "Installing Ruff with pipx."
    pipx install ruff
  elif command -v python3 >/dev/null 2>&1; then
    log "Installing Ruff with pip."
    if [[ "${ID:-}" == "fedora" ]]; then
      python3 -m pip install --user --break-system-packages ruff
    else
      python3 -m pip install --user ruff
    fi
  else
    warn "Could not find uv, pipx, or python3. Install Ruff manually."
  fi
}

install_pug_tools() {
  if command -v pug-lsp >/dev/null 2>&1; then
    return
  fi

  if command -v go >/dev/null 2>&1; then
    log "Installing the Pug language server with Go."
    mkdir -p "$local_bin"
    GOBIN="$local_bin" go install github.com/opa-oz/pug-lsp@latest
  else
    warn "Go is not installed. Install Go, then rerun this script for Pug support."
  fi
}

install_ltex_language_server() {
  command -v curl >/dev/null 2>&1 || {
    warn "curl is required to download LTeX LS Plus."
    return
  }

  local api_url="https://api.github.com/repos/ltex-plus/ltex-ls-plus/releases/latest"
  local release asset_url asset_name version temp_dir install_dir server_bin
  release="$(curl --fail --silent --show-error --location "$api_url")" || {
    warn "Could not read LTeX LS Plus releases."
    return
  }
  asset_url="$(printf '%s\n' "$release" \
    | grep -oE '"browser_download_url": "[^"]+linux-x64[^" ]*\.tar\.gz"' \
    | sed -E 's/^"browser_download_url": "//; s/"$//' \
    | head -n 1 || true)"
  [[ -n "$asset_url" ]] || {
    warn "Could not find a Linux x64 LTeX LS Plus release."
    return
  }

  asset_name="$(basename "$asset_url")"
  version="${asset_name#ltex-ls-plus-}"
  version="${version%-linux-x64.tar.gz}"
  temp_dir="$(mktemp -d)"
  install_dir="${ltex_root}/${version}"

  if [[ -x "${install_dir}/bin/ltex-ls-plus" ]]; then
    log "LTeX LS Plus ${version} is already installed."
    ln -sfn "${install_dir}/bin/ltex-ls-plus" "${local_bin}/ltex-ls-plus"
    rm -rf "$temp_dir"
    return
  fi

  log "Installing LTeX LS Plus ${version}."
  mkdir -p "$install_dir" "$local_bin"
  curl --fail --silent --show-error --location "$asset_url" -o "${temp_dir}/${asset_name}"
  tar -xzf "${temp_dir}/${asset_name}" -C "$install_dir" --strip-components=1
  server_bin="$(find "$install_dir" -type f -name ltex-ls-plus | head -n 1 || true)"
  if [[ -n "$server_bin" ]]; then
    chmod +x "$server_bin"
    ln -sfn "$server_bin" "${local_bin}/ltex-ls-plus"
  else
    warn "LTeX LS Plus was extracted, but its executable was not found at ${server_bin}."
  fi
  rm -rf "$temp_dir"
}

install_lua_language_server() {
  if command -v lua-language-server >/dev/null 2>&1; then
    log "Lua language server is already installed: $(command -v lua-language-server)"
    return
  fi

  if [[ "${SKIP_SYSTEM_PACKAGES:-0}" != "1" && "${ID:-}" == "fedora" ]] \
    && run_root dnf install -y lua-language-server; then
    return
  fi

  command -v curl >/dev/null 2>&1 || {
    warn "curl is required to download the Lua language server."
    return
  }

  local api_url="https://api.github.com/repos/LuaLS/lua-language-server/releases/latest"
  local release asset_url asset_name temp_dir install_dir server_bin
  release="$(curl --fail --silent --show-error --location "$api_url")" || {
    warn "Could not read Lua language server releases."
    return
  }
  asset_url="$(printf '%s\n' "$release" \
    | grep -oE '"browser_download_url": "[^"]+linux-x64[^" ]*\.tar\.gz"' \
    | sed -E 's/^"browser_download_url": "//; s/"$//' \
    | head -n 1 || true)"
  [[ -n "$asset_url" ]] || {
    warn "Could not find a Linux x64 Lua language server release."
    return
  }

  asset_name="$(basename "$asset_url")"
  temp_dir="$(mktemp -d)"
  install_dir="${XDG_DATA_HOME:-${HOME}/.local/share}/lua-language-server"
  log "Installing the Lua language server under ${install_dir}."
  mkdir -p "$install_dir" "$local_bin"
  curl --fail --silent --show-error --location "$asset_url" -o "${temp_dir}/${asset_name}"
  tar -xzf "${temp_dir}/${asset_name}" -C "$install_dir"
  server_bin="$(find "$install_dir" -type f -name lua-language-server | head -n 1 || true)"
  if [[ -n "$server_bin" ]]; then
    chmod +x "$server_bin"
    ln -sfn "$server_bin" "${local_bin}/lua-language-server"
  else
    warn "Lua language server was extracted, but its executable was not found."
  fi
  rm -rf "$temp_dir"
}

install_jdtls() {
  command -v java >/dev/null 2>&1 || die "Java is required for JDTLS."
  command -v curl >/dev/null 2>&1 || die "curl is required to download JDTLS."

  if command -v jdtls >/dev/null 2>&1; then
    log "JDTLS is already installed: $(command -v jdtls)"
    return
  fi

  local index_url="https://download.eclipse.org/jdtls/milestones/"
  local index version archive archive_url temp_dir install_dir

  log "Finding the latest Eclipse JDTLS milestone."
  index="$(curl --fail --silent --show-error --location "$index_url")" || {
    warn "Could not read the Eclipse JDTLS download index."
    return
  }

  version="$(printf '%s\n' "$index" \
    | grep -oE 'href="[^"]*[0-9]+\.[0-9]+\.[0-9]+/?"' \
    | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' \
    | sort -Vu \
    | tail -n 1 || true)"

  [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
    warn "Could not determine a JDTLS milestone version."
    return
  }

  index="$(curl --fail --silent --show-error --location "${index_url}${version}/")" || {
    warn "Could not read the JDTLS milestone directory for ${version}."
    return
  }

  archive="$(printf '%s\n' "$index" \
    | grep -oE 'href="[^"]*jdt-language-server[^" ]+\.tar\.gz"' \
    | sed -E 's/^href="//; s/"$//; s#.*/##' \
    | grep 'jdt-language-server' \
    | head -n 1 || true)"

  [[ -n "$archive" ]] || {
    warn "Could not find a JDTLS archive for ${version}."
    return
  }

  archive_url="${index_url}${version}/${archive}"
  temp_dir="$(mktemp -d)"
  trap 'rm -rf "$temp_dir"' RETURN
  install_dir="${jdtls_root}/${version}"

  log "Installing JDTLS ${version} under ${install_dir}."
  mkdir -p "$jdtls_root" "$local_bin"
  curl --fail --silent --show-error --location "$archive_url" -o "${temp_dir}/jdtls.tar.gz"
  mkdir -p "$install_dir"
  tar -xzf "${temp_dir}/jdtls.tar.gz" -C "$install_dir"

  if [[ -x "${install_dir}/bin/jdtls" ]]; then
    ln -sfn "${install_dir}/bin/jdtls" "${local_bin}/jdtls"
  else
    warn "JDTLS was extracted, but its wrapper was not found at ${install_dir}/bin/jdtls."
    return
  fi
}

install_google_java_format() {
  command -v java >/dev/null 2>&1 || return
  command -v curl >/dev/null 2>&1 || return

  if command -v google-java-format >/dev/null 2>&1; then
    log "google-java-format is already installed: $(command -v google-java-format)"
    return
  fi

  local metadata version jar_url install_dir
  metadata="$(curl --fail --silent --show-error --location \
    'https://repo1.maven.org/maven2/com/google/googlejavaformat/google-java-format/maven-metadata.xml')" || {
    warn "Could not read google-java-format metadata. Skipping this optional formatter."
    return
  }

  version="$(printf '%s\n' "$metadata" | sed -nE 's#.*<release>([^<]+)</release>.*#\1#p' | head -n 1)"
  [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
    warn "Could not determine a google-java-format version. Skipping this optional formatter."
    return
  }

  install_dir="${java_format_root}/${version}"
  jar_url="https://repo1.maven.org/maven2/com/google/googlejavaformat/google-java-format/${version}/google-java-format-${version}-all-deps.jar"
  mkdir -p "$install_dir" "$local_bin"
  log "Installing google-java-format ${version}."
  curl --fail --silent --show-error --location "$jar_url" -o "${install_dir}/google-java-format.jar"

  cat > "${local_bin}/google-java-format" <<EOF
#!/usr/bin/env bash
exec java -jar "${install_dir}/google-java-format.jar" "\$@"
EOF
  chmod +x "${local_bin}/google-java-format"
}

main() {
  [[ "${EUID}" -ne 0 ]] || warn "Running as root. User-level npm and tool installations may use root-owned paths."

  install_system_packages
  install_shell_tools
  install_shfmt
  install_node_tools
  install_rust_tools
  install_codelldb
  install_python_tools
  install_pug_tools
  install_ltex_language_server
  install_lua_language_server
  install_jdtls
  install_google_java_format

  log "Installation complete."
  if [[ ":${PATH}:" != *":${local_bin}:"* ]]; then
    warn "Add ${local_bin} to PATH before starting Neovim."
  fi
  log "Run ':checkhealth vim.lsp' in Neovim to verify language servers."
}

main "$@"
