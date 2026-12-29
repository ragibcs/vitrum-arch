#!/usr/bin/env bash
# ===========================================================================
# Vitrum OS — One-Command Fresh Arch Linux Bootstrapper
# Usage on a brand-new Arch Linux install (as normal user, NOT root):
#   bash <(curl -fsSL https://raw.githubusercontent.com/ragibcs/vitrum-arch/main/bootstrap.sh)
# ===========================================================================
set -euo pipefail

REPO_URL="${VITRUM_REPO_URL:-https://github.com/ragibcs/vitrum-arch.git}"
REPO_BRANCH="${VITRUM_BRANCH:-main}"
TARGET_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/vitrum/repo"

C_RESET=$'\033[0m'
C_BOLD=$'\033[1m'
C_CYAN=$'\033[38;5;81m'
C_GREEN=$'\033[38;5;114m'
C_YELLOW=$'\033[38;5;221m'
C_RED=$'\033[38;5;203m'

info() { printf "%s[vitrum]%s %s\n" "${C_CYAN}${C_BOLD}" "${C_RESET}" "$*"; }
ok()   { printf "%s[  ok  ]%s %s\n" "${C_GREEN}${C_BOLD}" "${C_RESET}" "$*"; }
warn() { printf "%s[ warn ]%s %s\n" "${C_YELLOW}${C_BOLD}" "${C_RESET}" "$*" >&2; }
die()  { printf "%s[ err  ]%s %s\n" "${C_RED}${C_BOLD}" "${C_RESET}" "$*" >&2; exit 1; }

if [[ "$EUID" -eq 0 ]]; then
    die "Do not run as root! Log in as your regular Arch user and run again (sudo will be prompted)."
fi

if [[ ! -f /etc/arch-release ]]; then
    die "Vitrum OS targets Arch Linux (missing /etc/arch-release)."
fi

info "Starting Vitrum OS One-Command Fresh Arch Setup..."
info "Requesting sudo privileges once for system setup..."
sudo -v || die "sudo authentication failed."

# Keep sudo timestamp alive cleanly while installer runs
(
    while true; do
        sleep 50
        sudo -n true 2>/dev/null || exit 0
    done
) &
SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT

# Ensure bootstrap prerequisites exist on minimal Arch installs
if ! command -v git >/dev/null 2>&1 || ! command -v lspci >/dev/null 2>&1; then
    info "Installing bootstrap essentials (git, curl, pciutils)..."
    sudo pacman -Sy --needed --noconfirm git curl pciutils
fi

mkdir -p "$(dirname "$TARGET_DIR")"

if [[ -d "$TARGET_DIR/.git" ]]; then
    info "Existing Vitrum repo found at $TARGET_DIR — pulling latest..."
    git -C "$TARGET_DIR" fetch origin "$REPO_BRANCH" --depth=1
    git -C "$TARGET_DIR" checkout "$REPO_BRANCH" >/dev/null 2>&1 || true
    git -C "$TARGET_DIR" pull --ff-only origin "$REPO_BRANCH" || warn "Pull skipped; continuing with local tree."
else
    rm -rf "$TARGET_DIR"
    info "Cloning $REPO_URL -> $TARGET_DIR..."
    git clone --branch "$REPO_BRANCH" "$REPO_URL" "$TARGET_DIR"
fi

ok "Repository ready at $TARGET_DIR"
chmod +x "$TARGET_DIR/install.sh" "$TARGET_DIR/update.sh" "$TARGET_DIR/bootstrap.sh"

# Launch the full interactive/flag-driven installer directly (re-attach TTY if piped!)
if [[ ! -t 0 && -r /dev/tty ]]; then
    exec "$TARGET_DIR/install.sh" "$@" < /dev/tty
else
    exec "$TARGET_DIR/install.sh" "$@"
fi
