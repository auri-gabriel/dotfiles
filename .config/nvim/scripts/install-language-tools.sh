#!/usr/bin/env bash

set -Eeuo pipefail

if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  source /etc/os-release
fi

readonly script_name="$(basename "$0")"
readonly local_bin="${HOME}/.local/bin"
readonly jdtls_root="${XDG_DATA_HOME:-${HOME}/.local/share}/jdtls"
readonly java_format_root="${XDG_DATA_HOME:-${HOME}/.local/share}/google-java-format"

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

  case "${ID:-}" in
    fedora)
      packages=(java-25-openjdk-devel python3 curl tar gzip unzip)
      run_root dnf install -y "${packages[@]}"
      ;;
    debian|ubuntu)
      packages=(openjdk-25-jdk python3 curl tar gzip unzip)
      run_root apt-get update
      run_root apt-get install -y "${packages[@]}"
      ;;
    arch)
      packages=(jdk-openjdk python curl tar gzip unzip)
      run_root pacman -Sy --needed --noconfirm "${packages[@]}"
      ;;
    *)
      die "Unsupported distribution '${ID:-unknown}'. Install Java 25+, curl, tar, gzip, and unzip manually."
      ;;
  esac
}

install_node_tools() {
  command -v npm >/dev/null 2>&1 || die "npm is required to install JavaScript and TypeScript tools."

  log "Installing TypeScript language server and formatters with npm."
  npm install --global \
    typescript \
    typescript-language-server \
    prettier \
    eslint_d
}

install_rust_tools() {
  if command -v rustup >/dev/null 2>&1; then
    log "Installing Rust Analyzer and rustfmt with rustup."
    rustup component add rust-analyzer rustfmt
    return
  fi

  case "${ID:-}" in
    fedora)
      run_root dnf install -y rust-analyzer rustfmt
      ;;
    debian|ubuntu)
      warn "rustup is not installed. Install rustup from https://rustup.rs, then rerun this script."
      ;;
    arch)
      run_root pacman -Sy --needed --noconfirm rust-analyzer rust
      ;;
    *)
      warn "rustup is not installed. Install Rust and rust-analyzer manually."
      ;;
  esac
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
    | grep -oE 'href="[0-9]+\.[0-9]+\.[0-9]+/"' \
    | sed -E 's/^href="//; s#/$##' \
    | sort -V \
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
    | grep -oE 'href="[^"]+\.tar\.gz"' \
    | sed -E 's/^href="//; s/"$//' \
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
  install_node_tools
  install_rust_tools
  install_jdtls
  install_google_java_format

  log "Installation complete."
  if [[ ":${PATH}:" != *":${local_bin}:"* ]]; then
    warn "Add ${local_bin} to PATH before starting Neovim."
  fi
  log "Run ':checkhealth vim.lsp' in Neovim to verify language servers."
}

main "$@"
