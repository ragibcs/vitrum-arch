#!/usr/bin/env bash
# Vitrum — Shared Library (XDG Paths, UI Output, Safe Helpers, Hardware Detection)
set -euo pipefail

# ---------------------------------------------------------------------------
# XDG & Vitrum Directory Layout
# ---------------------------------------------------------------------------
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

export VITRUM_DATA_DIR="${VITRUM_DATA_DIR:-$XDG_DATA_HOME/vitrum}"
export VITRUM_REPO_DIR="${VITRUM_REPO_DIR:-$VITRUM_DATA_DIR/repo}"
export VITRUM_CONFIG_DIR="${VITRUM_CONFIG_DIR:-$XDG_CONFIG_HOME/vitrum}"
export VITRUM_USER_DIR="${VITRUM_USER_DIR:-$VITRUM_CONFIG_DIR/user}"
export VITRUM_STATE_DIR="${VITRUM_STATE_DIR:-$XDG_STATE_HOME/vitrum}"
export VITRUM_CACHE_DIR="${VITRUM_CACHE_DIR:-$XDG_CACHE_HOME/vitrum}"
export VITRUM_WALLPAPER_DIR="${VITRUM_WALLPAPER_DIR:-$VITRUM_DATA_DIR/wallpapers}"
export VITRUM_USER_WALLPAPER_DIR="${VITRUM_USER_WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
export VITRUM_BACKUP_DIR="${VITRUM_BACKUP_DIR:-$VITRUM_STATE_DIR/backups}"
export VITRUM_BIN_DIR="${VITRUM_BIN_DIR:-$HOME/.local/bin}"

export VITRUM_VERSION="2.3.0"

# ---------------------------------------------------------------------------
# Terminal Styling (gracefully degrades if non-TTY)
# ---------------------------------------------------------------------------
if [[ -t 1 ]]; then
    C_RESET=$'\033[0m'
    C_BOLD=$'\033[1m'
    C_DIM=$'\033[2m'
    C_CYAN=$'\033[38;5;81m'
    C_BLUE=$'\033[38;5;111m'
    C_GREEN=$'\033[38;5;114m'
    C_YELLOW=$'\033[38;5;221m'
    C_RED=$'\033[38;5;203m'
    C_MAGENTA=$'\033[38;5;183m'
else
    C_RESET="" C_BOLD="" C_DIM="" C_CYAN="" C_BLUE="" C_GREEN="" C_YELLOW="" C_RED="" C_MAGENTA=""
fi

log_info()    { printf "%s[vitrum]%s %s\n" "${C_CYAN}${C_BOLD}" "${C_RESET}" "$*"; }
log_ok()      { printf "%s[  ok  ]%s %s\n" "${C_GREEN}${C_BOLD}" "${C_RESET}" "$*"; }
log_warn()    { printf "%s[ warn ]%s %s\n" "${C_YELLOW}${C_BOLD}" "${C_RESET}" "$*" >&2; }
log_err()     { printf "%s[ err  ]%s %s\n" "${C_RED}${C_BOLD}" "${C_RESET}" "$*" >&2; }
log_step()    { printf "\n%s==> %s%s\n" "${C_MAGENTA}${C_BOLD}" "$*" "${C_RESET}"; }

die() {
    log_err "$*"
    exit 1
}

notify_user() {
    local title="$1"
    local body="${2:-}"
    local urgency="${3:-normal}"
    if command -v notify-send >/dev/null 2>&1 && [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
        notify-send -a "Vitrum" -u "$urgency" "$title" "$body" >/dev/null 2>&1 || true
    fi
}

# ---------------------------------------------------------------------------
# State Persistence Helpers
# ---------------------------------------------------------------------------
ensure_vitrum_dirs() {
    mkdir -p \
        "$VITRUM_DATA_DIR" \
        "$VITRUM_CONFIG_DIR" \
        "$VITRUM_USER_DIR" \
        "$VITRUM_STATE_DIR" \
        "$VITRUM_CACHE_DIR" \
        "$VITRUM_WALLPAPER_DIR" \
        "$VITRUM_USER_WALLPAPER_DIR" \
        "$VITRUM_BACKUP_DIR" \
        "$VITRUM_BIN_DIR" \
        "$HOME/Pictures/Screenshots"
}

get_state() {
    local key="$1"
    local default="${2:-}"
    local file="$VITRUM_STATE_DIR/$key"
    if [[ -f "$file" ]]; then
        tr -d '\r\n' < "$file"
    else
        printf "%s" "$default"
    fi
}

# Launch a long-lived background daemon completely detached from caller FDs
spawn_detached() {
    if command -v setsid >/dev/null 2>&1; then
        setsid -f "$@" </dev/null >/dev/null 2>&1
    else
        nohup "$@" </dev/null >/dev/null 2>&1 &
        disown || true
    fi
}

set_state() {
    local key="$1"
    local value="$2"
    mkdir -p "$VITRUM_STATE_DIR"
    printf "%s\n" "$value" > "$VITRUM_STATE_DIR/$key"
}

# ---------------------------------------------------------------------------
# Hardware & Environment Detection
# ---------------------------------------------------------------------------
detect_gpu() {
    local lspci_out=""
    if command -v lspci >/dev/null 2>&1; then
        lspci_out="$(lspci -nn 2>/dev/null | grep -iE 'vga|3d|display' || true)"
    fi
    if grep -qiE '\bnvidia\b' <<< "$lspci_out"; then
        echo "nvidia"
    elif grep -qiE '\b(amd|ati|radeon)\b|advanced micro devices' <<< "$lspci_out"; then
        echo "amd"
    elif grep -qiE '\bintel\b' <<< "$lspci_out"; then
        echo "intel"
    elif grep -qiE 'virtio|vmware|qxl|bochs|virtualbox' <<< "$lspci_out"; then
        echo "vm"
    else
        echo "generic"
    fi
}

is_laptop() {
    compgen -G "/sys/class/power_supply/BAT*" >/dev/null 2>&1
}

is_arch_linux() {
    [[ -f /etc/arch-release ]]
}

# Resolve repository root from any script location
resolve_repo_root() {
    if [[ -n "${VITRUM_SOURCE_ROOT:-}" && -d "$VITRUM_SOURCE_ROOT/themes" ]]; then
        printf "%s" "$VITRUM_SOURCE_ROOT"
        return 0
    fi
    if [[ -d "$VITRUM_REPO_DIR/themes" ]]; then
        printf "%s" "$VITRUM_REPO_DIR"
        return 0
    fi
    local script_dir
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
    if [[ -d "$script_dir/themes" ]]; then
        printf "%s" "$script_dir"
        return 0
    fi
    die "Could not locate Vitrum repository root. Run install.sh first."
}

# Backup existing user configs before overwriting managed configs
backup_existing_configs() {
    local stamp
    stamp="$(date +%Y%m%d-%H%M%S)"
    local dest="$VITRUM_BACKUP_DIR/$stamp"
    local targets=(hypr waybar rofi foot mako fastfetch btop)
    local backed_up=0

    for item in "${targets[@]}"; do
        if [[ -e "$XDG_CONFIG_HOME/$item" ]]; then
            mkdir -p "$dest"
            cp -a "$XDG_CONFIG_HOME/$item" "$dest/$item"
            backed_up=1
        fi
    done
    if [[ -f "$XDG_CONFIG_HOME/starship.toml" ]]; then
        mkdir -p "$dest"
        cp -a "$XDG_CONFIG_HOME/starship.toml" "$dest/starship.toml"
        backed_up=1
    fi

    if [[ "$backed_up" -eq 1 ]]; then
        log_ok "Backed up existing configs to $dest"
        set_state "last_backup" "$dest"
        # Rotate backups cleanly — keep only the 5 most recent snapshots
        local old_backups
        mapfile -t old_backups < <(find "$VITRUM_BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d | sort | head -n -5)
        if [[ "${#old_backups[@]}" -gt 0 ]]; then
            rm -rf "${old_backups[@]}"
        fi
    fi
}

# Read package list stripping comments and blank lines
read_pkg_list() {
    local file="$1"
    grep -vE '^\s*(#|$)' "$file" | tr '\n' ' '
}
