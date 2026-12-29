#!/usr/bin/env bash
# Vitrum — Live Waybar Layout Switcher (Floating Pills / Slim Ribbon / Bottom Bar)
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

    local geometry
    case "$style" in
        floating) geometry='["top",40,8,0,12]' ;;
        slim)     geometry='["top",30,2,0,4]' ;;
        bottom)   geometry='["bottom",40,0,8,14]' ;;
        *) die "Unknown bar style: $style (use: floating | slim | bottom)" ;;
    esac
    jq --argjson g "$geometry" '
        .position=$g[0] | .height=$g[1] | ."margin-top"=$g[2] |
        ."margin-bottom"=$g[3] | ."margin-left"=$g[4] | ."margin-right"=$g[4]' "$cfg" > "${cfg}.tmp"
    mv -f "${cfg}.tmp" "$cfg"

    set_state "bar_style" "$style"

    if [[ -n "${WAYLAND_DISPLAY:-}" ]] && pgrep -x waybar >/dev/null 2>&1; then
        pkill -USR2 -u "$UID" -x waybar || spawn_detached waybar
        if [[ "$(get_state zen_mode off)" == on ]]; then
            sleep 0.2
            "$SCRIPT_DIR/zen-mode.sh" restore
        fi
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
