#!/usr/bin/env bash
# Vitrum — 1-Key Zen Focus Mode (Super+Z)
# Hides status bar, removes gaps, enables Do Not Disturb; toggles cleanly back!
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

toggle_zen() {
    local cur
    cur="$(get_state "zen_mode" "off")"
    ensure_vitrum_dirs

    if [[ "$cur" == "off" ]]; then
        set_state "zen_mode" "on"
        if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
            hyprctl --batch "\
                keyword general:gaps_in 0;\
                keyword general:gaps_out 0;\
                keyword decoration:rounding 0" >/dev/null 2>&1 || true
        fi
        pkill -SIGUSR1 waybar >/dev/null 2>&1 || true
        if command -v makoctl >/dev/null 2>&1; then
            notify_user "Zen Focus Mode" "Distractions hidden · Press Super+Z to restore"
            sleep 0.35
            makoctl mode -a dnd >/dev/null 2>&1 || true
        fi
    else
        set_state "zen_mode" "off"
        if command -v makoctl >/dev/null 2>&1; then
            makoctl mode -r dnd >/dev/null 2>&1 || true
        fi
        if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
            hyprctl reload >/dev/null 2>&1 || true
            "$SCRIPT_DIR/perf-mode.sh" restore >/dev/null 2>&1 || true
        fi
        pkill -SIGUSR1 waybar >/dev/null 2>&1 || true
        notify_user "Zen Mode Off" "Liquid Glass workspace restored"
    fi
}

case "${1:-toggle}" in
    toggle) toggle_zen ;;
    status) get_state "zen_mode" "off"; echo "" ;;
    *)      die "Usage: zen-mode.sh [toggle|status]" ;;
esac
