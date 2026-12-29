#!/usr/bin/env bash
# Vitrum — Live Waybar Layout Switcher (Floating Pills / Slim Ribbon / Bottom Dock)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

apply_bar_style() {
    local style="$1"
    local quiet="${2:-}"
    local cfg="$XDG_CONFIG_HOME/waybar/config.jsonc"
    [[ -f "$cfg" ]] || die "Waybar config not found: $cfg"

    command -v jq >/dev/null 2>&1 || die "jq is required for live bar switching."

    case "$style" in
        floating)
            jq '.position = "top" | .height = 38 | ."margin-top" = 8 | ."margin-bottom" = 0 | ."margin-left" = 12 | ."margin-right" = 12' "$cfg" > "${cfg}.tmp"
            mv -f "${cfg}.tmp" "$cfg"
            ;;
        slim)
            jq '.position = "top" | .height = 30 | ."margin-top" = 2 | ."margin-bottom" = 0 | ."margin-left" = 4 | ."margin-right" = 4' "$cfg" > "${cfg}.tmp"
            mv -f "${cfg}.tmp" "$cfg"
            ;;
        bottom)
            jq '.position = "bottom" | .height = 38 | ."margin-top" = 0 | ."margin-bottom" = 8 | ."margin-left" = 14 | ."margin-right" = 14' "$cfg" > "${cfg}.tmp"
            mv -f "${cfg}.tmp" "$cfg"
            ;;
        *)
            die "Unknown bar style: $style (use: floating | slim | bottom)"
            ;;
    esac

    set_state "bar_style" "$style"

    if [[ -n "${WAYLAND_DISPLAY:-}" ]] && pgrep -x waybar >/dev/null 2>&1; then
        pkill -x waybar >/dev/null 2>&1 || true
        sleep 0.15
        waybar >/dev/null 2>&1 &
    fi

    [[ "$quiet" == "--quiet" ]] || notify_user "Status Bar Layout" "Switched to: ${style}"
}

toggle_bar_style() {
    local cur
    cur="$(get_state "bar_style" "floating")"
    case "$cur" in
        floating) apply_bar_style "slim" ;;
        slim)     apply_bar_style "bottom" ;;
        *)        apply_bar_style "floating" ;;
    esac
}

case "${1:-toggle}" in
    set)    shift; apply_bar_style "$@" ;;
    toggle) toggle_bar_style ;;
    status) get_state "bar_style" "floating"; echo "" ;;
    *)      apply_bar_style "$1" ;;
esac
