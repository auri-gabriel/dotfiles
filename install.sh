#!/usr/bin/env bash

set -Eeuo pipefail

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly NVM_VERSION="v0.40.4"

log() {
    printf '[install] %s\n' "$*"
}

die() {
    printf '[install] error: %s\n' "$*" >&2
    exit 1
}

require_command() {
    command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

run_as_root() {
    if [[ ${EUID} -eq 0 ]]; then
        "$@"
    else
        require_command sudo
        sudo "$@"
    fi
}

install_system_packages() {
    local package_manager
    local -a packages

    mapfile -t packages < <(awk '/^[[:space:]]*[^#[:space:]]/ { print $1 }' "${SCRIPT_DIR}/packages.txt")
    ((${#packages[@]} > 0)) || die "No packages found in packages.txt"

    if command -v dnf >/dev/null 2>&1; then
        package_manager=dnf
    elif command -v apt-get >/dev/null 2>&1; then
        die "packages.txt uses Fedora package names; add an apt package manifest before using this installer on Debian-based systems"
    elif command -v pacman >/dev/null 2>&1; then
        die "packages.txt uses Fedora package names; add an Arch package manifest before using this installer on Arch-based systems"
    else
        die "No supported package manager found (expected dnf, apt-get, or pacman)"
    fi

    log "Installing system packages with ${package_manager}."
    run_as_root "${package_manager}" install -y "${packages[@]}"
}

install_keyd() {
    local config="${SCRIPT_DIR}/.config/keyd/default.conf"
    local unit=/etc/systemd/system/keyd.service
    local binary=/usr/local/bin/keyd available

    if ! rpm -q --quiet keyd; then
        available=$(dnf repoquery --available --queryformat "%{name}" keyd)
        if [[ -z "$available" ]]; then
            log "Enabling the third-party alternateved/keyd COPR for keyd."
            run_as_root dnf copr enable -y alternateved/keyd
        fi
        run_as_root dnf install -y keyd
    fi

    /usr/bin/keyd check "$config"
    # Retire only the stock /usr/local service from the previous source install.
    if [[ -f "$unit" ]] && cmp -s "$unit" - <<'UNIT'
[Unit]
Description=key remapping daemon

[Service]
Type=simple
ExecStart=/usr/local/bin/keyd

[Install]
WantedBy=multi-user.target
UNIT
    then
        [[ -f /usr/lib/systemd/system/keyd.service ]] || die "Missing packaged keyd service"
        run_as_root mv --backup=numbered "$unit" "$unit.pre-rpm"
        if [[ -f "$binary" ]]; then
            run_as_root mv --backup=numbered "$binary" "$binary.pre-rpm"
        fi
    fi

    if ! run_as_root cmp -s "$config" /etc/keyd/default.conf; then
        run_as_root install -D --backup=numbered -m 0644 "$config" /etc/keyd/default.conf
    fi
    run_as_root systemctl daemon-reload
    run_as_root systemctl reenable keyd.service
    run_as_root systemctl restart keyd.service
}

download_script() {
    local url=$1
    local destination=$2
    curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 "$url" -o "$destination"
}

install_nvm() {
    export NVM_DIR="${NVM_DIR:-${HOME}/.nvm}"
    if [[ ! -s "${NVM_DIR}/nvm.sh" ]]; then
        local installer
        installer=$(mktemp)
        log "Installing nvm ${NVM_VERSION}."
        download_script "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" "${installer}"
        bash "${installer}"
        rm -f -- "${installer}"
    fi

    # shellcheck disable=SC1090
    source "${NVM_DIR}/nvm.sh"
    nvm install --lts
    nvm alias default 'lts/*'
}

install_starship() {
    command -v starship >/dev/null 2>&1 && return

    local installer
    installer=$(mktemp)
    log "Installing Starship."
    download_script "https://starship.rs/install.sh" "${installer}"
    run_as_root sh "${installer}" -y
    rm -f -- "${installer}"
}

install_rust() {
    if command -v rustup >/dev/null 2>&1; then
        return
    fi

    local installer
    installer=$(mktemp)
    log "Installing Rust with rustup."
    download_script "https://sh.rustup.rs" "${installer}"
    sh "${installer}" -y
    rm -f -- "${installer}"
}

install_tpm() {
    local tpm_dir="${TMUX_PLUGIN_MANAGER_PATH:-${HOME}/.tmux/plugins/tpm}"
    if [[ -x "${tpm_dir}/bin/install_plugins" ]]; then
        return
    fi

    require_command git
    mkdir -p "$(dirname -- "${tpm_dir}")"
    log "Installing tmux plugin manager."
    git clone --depth=1 https://github.com/tmux-plugins/tpm "${tpm_dir}"
}

install_language_tools() {
    local installer="${SCRIPT_DIR}/.config/nvim/scripts/install-language-tools.sh"
    [[ -x "${installer}" ]] || die "Language-tool installer is missing or not executable: ${installer}"
    log "Installing editor language tools."
    "${installer}"
}

main() {
    require_command awk
    require_command curl
    install_system_packages
    install_keyd
    install_nvm
    install_starship
    install_rust
    install_tpm
    install_language_tools
    log "Installation complete. Start a new Bash session to load the environment."
}

main "$@"
