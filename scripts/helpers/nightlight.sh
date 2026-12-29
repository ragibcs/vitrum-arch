#!/usr/bin/env bash
# Vitrum — Ultra-Light Eye-Care Night Light Toggle (hyprsunset, 0 MB when off!)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

TEMP_WARM="${VITRUM_NIGHTLIGHT_TEMP:-4200}"

enable_nl() {
    local quiet="${1:-}"
    if ! command -v hyprsunset >/dev/null 2>&1; then
        [[ "$quiet" == "--quiet" ]] || notify_user "Night Light" "Install hyprsunset: sudo pacman -S hyprsunset" "low"
        return 0
    fi
    if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
        pkill -x hyprsunset >/dev/null 2>&1 || true
        spawn_detached hyprsunset -t "$TEMP_WARM"
    fi
    set_state "nightlight" "on"
    [[ "$quiet" == "--quiet" ]] || notify_user "Night Light Enabled" "Warm eye-care filter (${TEMP_WARM}K)"
}

disable_nl() {
    local quiet="${1:-}"
    pkill -x hyprsunset >/dev/null 2>&1 || true
    set_state "nightlight" "off"
    [[ "$quiet" == "--quiet" ]] || notify_user "Night Light Disabled" "Daylight color temperature restored"
}

case "${1:-toggle}" in
    on)      enable_nl ;;
    off)     disable_nl ;;
    toggle)
        if [[ "$(get_state "nightlight" "off")" == "on" ]]; then
            disable_nl
        else
            enable_nl
        fi
        ;;
    restore)
        if [[ "$(get_state nightlight off)" == on ]]; then enable_nl --quiet; fi
        ;;
    status)
        get_state "nightlight" "off"; echo ""
        ;;
    *)
        die "Usage: nightlight.sh [on|off|toggle|restore|status]"
        ;;
esac
