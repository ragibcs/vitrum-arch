#!/usr/bin/env bash
# Vitrum — 1-Key Zen Focus Mode (Super+Z)
# Hides status bar, removes gaps, enables Do Not Disturb; toggles cleanly back!
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

panel_visible() {
    # Waybar leaves its layer mapped when hidden but releases the exclusive zone.
    hyprctl -j monitors | jq -e 'any(.[]; .reserved[1] > 0 or .reserved[3] > 0)' >/dev/null
}

restore_zen() {
    [[ "$(get_state zen_mode off)" == on && -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] || return 0
    hyprctl eval 'hl.config({ general = { gaps_in = 0, gaps_out = 0 }, decoration = { rounding = 0 } })' >/dev/null
    if panel_visible; then
        pkill -USR1 -u "$UID" -x waybar || true
    fi
    makoctl mode -a vitrum-zen >/dev/null 2>&1 || true
}

toggle_zen() {
    ensure_vitrum_dirs
    if [[ "$(get_state zen_mode off)" == off ]]; then
        local visible=off
        if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && panel_visible; then visible=on; fi
        set_state zen_panel_visible "$visible"
        set_state zen_mode on
        restore_zen
    else
        set_state zen_mode off
        if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
            makoctl mode -r vitrum-zen >/dev/null 2>&1 || true
            hyprctl reload >/dev/null
            "$SCRIPT_DIR/perf-mode.sh" restore
            if [[ "$(get_state zen_panel_visible on)" == on ]] && ! panel_visible; then
                pkill -USR1 -u "$UID" -x waybar || true
            fi
        fi
        notify_user "Zen Mode Off" "Workspace restored"
    fi
}

case "${1:-toggle}" in
    toggle) toggle_zen ;;
    restore) restore_zen ;;
    status) get_state zen_mode off; echo ;;
    *) die "Usage: zen-mode.sh [toggle|restore|status]" ;;
esac
