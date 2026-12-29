#!/usr/bin/env bash
# Vitrum — Keep-Awake / Caffeine Mode (leave the session lock and sleep handlers running)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

set_caffeine() {
    local target="$1"
    local quiet="${2:-}"
    ensure_vitrum_dirs

    local unit=vitrum-caffeine.service
    if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
        if [[ "$target" == on ]]; then
            if ! systemctl --user is-active --quiet "$unit"; then
                systemd-run --user --quiet --collect --unit="$unit" \
                    --property=PartOf=graphical-session.target \
                    /usr/bin/systemd-inhibit --what=idle --who=Vitrum --why="Keep Awake" \
                    /usr/bin/sleep infinity
                sleep 0.2
                systemctl --user is-active --quiet "$unit" || die "Could not inhibit idle timers"
            fi
        elif systemctl --user is-active --quiet "$unit"; then
            systemctl --user stop "$unit"
        fi
        # Recover sessions where the old toggle terminated the idle daemon.
        if ! pgrep -u "$UID" -x hypridle >/dev/null; then
            systemctl --user start hypridle.service || spawn_detached hypridle
        fi
    fi
    set_state caffeine "$target"
    if [[ "$quiet" != --quiet ]]; then
        if [[ "$target" == on ]]; then
            notify_user "Keep Awake" "Idle timers paused. Sleep locking stays enabled."
        else
            notify_user "Keep Awake" "Idle timers resumed"
        fi
    fi

    # Refresh Waybar custom/caffeine indicator (zero polling!)
    pkill -RTMIN+9 waybar >/dev/null 2>&1 || true
}

current_state() {
    if [[ -z "${WAYLAND_DISPLAY:-}" ]]; then
        get_state caffeine off
    elif systemctl --user is-active --quiet vitrum-caffeine.service; then
        echo on
    else
        echo off
    fi
}

status_json() {
    if [[ "$(current_state)" == "on" ]]; then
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
        if [[ "$(current_state)" == "on" ]]; then
            set_caffeine "off"
        else
            set_caffeine "on"
        fi
        ;;
    status)      printf "%s\n" "$(current_state)" ;;
    status-json) status_json ;;
    *)           die "Usage: caffeine.sh [on|off|toggle|status|status-json]" ;;
esac
