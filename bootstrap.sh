#!/usr/bin/env bash
set -euo pipefail

fail() {
    printf 'bootstrap: %s\n' "$*" >&2
    exit 1
}

as_root() {
    if (( EUID == 0 )); then
        "$@"
    else
        sudo "$@"
    fi
}

ubuntu_has_universe() {
    apt-get indextargets --format "\$(ORIGIN) \$(COMPONENT)" 'Created-By: Packages' |
        grep -Fx 'Ubuntu universe' >/dev/null
}

bootstrap_linux() {
    [[ -r /etc/os-release ]] || fail 'Cannot identify this Linux distribution.'
    # shellcheck source=/dev/null
    source /etc/os-release

    case "${ID:-}" in
        ubuntu)
            as_root apt-get update
            if ! ubuntu_has_universe; then
                if [[ -f /etc/apt/sources.list.d/ubuntu.sources ]]; then
                    # Ubuntu 24.04 uses deb822 sources.
                    as_root sed -i -E \
                        '/^Components:.*[[:space:]]main([[:space:]]|$)/ {
                            /[[:space:]]universe([[:space:]]|$)/! s/[[:space:]]*$/ universe/
                        }' /etc/apt/sources.list.d/ubuntu.sources
                else
                    as_root apt-get install -y software-properties-common
                    as_root add-apt-repository --yes --no-update --component universe
                fi
                as_root apt-get update
                ubuntu_has_universe || fail 'APT still cannot see Ubuntu universe after the update.'
            fi
            as_root apt-get install -y ansible ca-certificates git
            ;;
        debian)
            as_root apt-get update
            as_root apt-get install -y ansible ca-certificates git
            ;;
        fedora)
            as_root dnf install -y ansible ca-certificates git
            ;;
        arch)
            as_root pacman -S --needed --noconfirm ansible ca-certificates git
            ;;
        *)
            fail "Unsupported Linux distribution: ${ID:-unknown}."
            ;;
    esac
}

bootstrap_macos() {
    (( EUID != 0 )) || fail 'Run this script as your regular macOS user.'

    if ! /usr/bin/xcode-select -p >/dev/null 2>&1; then
        /usr/bin/xcode-select --install ||
            fail 'Open the Command Line Tools installer with xcode-select --install.'
        fail 'Finish installing the Command Line Tools in the macOS dialog, then rerun bootstrap.sh.'
    fi

    local architecture brew_path installer brew_environment
    architecture=$(/usr/bin/uname -m)
    case "$architecture" in
        arm64) brew_path=/opt/homebrew/bin/brew ;;
        x86_64) brew_path=/usr/local/bin/brew ;;
        *) fail "Unsupported macOS architecture: $architecture." ;;
    esac

    if [[ ! -x "$brew_path" ]]; then
        [[ "$architecture" == arm64 ]] ||
            fail 'The Homebrew shell installer requires Apple Silicon for a fresh installation.'
        installer=$(/usr/bin/curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
        /bin/bash -c "$installer"
    fi

    brew_environment=$("$brew_path" shellenv bash)
    eval "$brew_environment"

    if ! "$brew_path" list --formula ansible >/dev/null 2>&1; then
        "$brew_path" install ansible
    fi

    printf 'To load Homebrew in this terminal, run:\n  eval "%s"\n' "\$($brew_path shellenv)"
}

has_required_collection_modules() {
    ansible-doc --type module --list_files community.general |
        awk '
            $1 == "community.general.homebrew" { homebrew = 1 }
            $1 == "community.general.homebrew_cask" { cask = 1 }
            $1 == "community.general.pacman" { pacman = 1 }
            END { exit !(homebrew && cask && pacman) }
        '
}

enter_checkout() {
    local checkout_dir="$1"
    local repo_url=https://github.com/etherwrangler/device-setup.git
    local origin

    if [[ -e "$checkout_dir/.git" ]]; then
        origin=$(git -C "$checkout_dir" config --local --get remote.origin.url) ||
            fail "Cannot verify the repository at $checkout_dir."
        case "$origin" in
            https://github.com/etherwrangler/device-setup|https://github.com/etherwrangler/device-setup.git|\
            git@github.com:etherwrangler/device-setup|git@github.com:etherwrangler/device-setup.git|\
            ssh://git@github.com/etherwrangler/device-setup|ssh://git@github.com/etherwrangler/device-setup.git)
                ;;
            *)
                fail "$checkout_dir already contains a different repository."
                ;;
        esac
    else
        mkdir -p -- "$(dirname -- "$checkout_dir")"
        git clone "$repo_url" "$checkout_dir"
    fi

    cd -- "$checkout_dir"
}

bootstrap_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
bootstrap_name=$(basename -- "${BASH_SOURCE[0]}")
bootstrap_path="$bootstrap_dir/$bootstrap_name"

case "$(uname -s)" in
    Linux) bootstrap_linux ;;
    Darwin) bootstrap_macos ;;
    *) fail 'This script supports Linux and macOS.' ;;
esac

git --version
ansible-playbook --version
if ! has_required_collection_modules; then
    ansible-galaxy collection install community.general
    has_required_collection_modules || fail 'Ansible could not find the required community.general modules.'
fi

enter_checkout "$HOME/code/device-setup"

if [[ -f "$bootstrap_path" && ! "$bootstrap_path" -ef "$PWD/bootstrap.sh" ]] &&
    ! git -C "$bootstrap_dir" ls-files --error-unmatch -- "$bootstrap_name" >/dev/null 2>&1; then
    rm -f -- "$bootstrap_path"
fi

printf '\nBootstrap complete. Continue in your terminal:\n  cd %q\n  ansible-playbook site.yml -K\n' "$PWD"
