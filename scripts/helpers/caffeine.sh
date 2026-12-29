#!/usr/bin/env bash
# Vitrum — Keep-Awake / Caffeine Mode (Pauses hypridle cleanly; 0% idle CPU)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

set_caffeine() {
    local target="$1"
    local quiet="${2:-}"
    ensure_vitrum_dirs

    if [[ "$target" == "on" ]]; then
        if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
            pkill -x hypridle >/dev/null 2>&1 || true
        fi
        set_state "caffeine" "on"
        [[ "$quiet" == "--quiet" ]] || notify_user "Caffeine Enabled" "Auto-lock & screen sleep paused"
    else
        if [[ -n "${WAYLAND_DISPLAY:-}" ]] && command -v hypridle >/dev/null 2>&1; then
            if ! pgrep -x hypridle >/dev/null 2>&1; then
                hypridle >/dev/null 2>&1 &
            fi
        fi
        set_state "caffeine" "off"
        [[ "$quiet" == "--quiet" ]] || notify_user "Caffeine Disabled" "Normal idle power saving resumed"
    fi

    # Refresh Waybar custom/caffeine indicator (zero polling!)
    pkill -RTMIN+9 waybar >/dev/null 2>&1 || true
}

status_json() {
    if [[ "$(get_state "caffeine" "off")" == "on" ]]; then
        printf '{"text":"󰅶","tooltip":"Caffeine Active (Screen stays awake · Click or Super+Alt+C)","class":"active"}\n'
    else
        # Empty text automatically hides the pill in Waybar when off!
        printf '{"text":"","tooltip":"Caffeine Off","class":"inactive"}\n'
    fi
}

case "${1:-toggle}" in
    on)          set_caffeine "on" ;;
    off)         set_caffeine "off" ;;
    toggle)
        if [[ "$(get_state "caffeine" "off")" == "on" ]]; then
            set_caffeine "off"
        else
            set_caffeine "on"
        fi
        ;;
    status)      get_state "caffeine" "off"; echo "" ;;
    status-json) status_json ;;
    *)           die "Usage: caffeine.sh [on|off|toggle|status|status-json]" ;;
esac
