#!/usr/bin/env bash
# Vitrum — Zero-Idle-RAM Wayland Screen Recorder (wf-recorder)
# Press Super+Alt+R to start recording (Region or Full), press again to stop!
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

REC_DIR="$HOME/Videos/Recordings"
PID_FILE="$VITRUM_CACHE_DIR/recorder.pid"
OUT_FILE_STATE="$VITRUM_CACHE_DIR/recorder.last"

refresh_waybar() {
    pkill -RTMIN+10 waybar >/dev/null 2>&1 || true
}

is_recording() {
    [[ -f "$PID_FILE" ]] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null
}

stop_recording() {
    if is_recording; then
        kill -INT "$(cat "$PID_FILE")" 2>/dev/null || true
        sleep 0.3
    fi
    rm -f "$PID_FILE"
    refresh_waybar
    local last=""
    [[ -f "$OUT_FILE_STATE" ]] && last="$(cat "$OUT_FILE_STATE")"
    if [[ -n "$last" && -f "$last" ]]; then
        printf "%s" "$last" | wl-copy 2>/dev/null || true
        notify_user "Recording Saved" "$(basename "$last") (path copied)"
    else
        notify_user "Recording Stopped" "Screen recording finished"
    fi
}

start_recording() {
    command -v wf-recorder >/dev/null 2>&1 || {
        notify_user "Screen Recorder" "Install wf-recorder: sudo pacman -S wf-recorder" "low"
        exit 0
    }
    mkdir -p "$REC_DIR" "$VITRUM_CACHE_DIR"

    local mode="${1:-menu}"
    if [[ "$mode" == "menu" ]]; then
        local pick
        pick="$(printf "󰹑  Record Full Screen\n󰩭  Record Selected Region\n" | \
            rofi -dmenu -i -p "󰑊 Record" -mesg "Press Super+Alt+R again anytime to stop" \
            -theme-str 'window { width: 420px; } listview { lines: 2; }')" || exit 0
        case "$pick" in
            *Region*) mode="region" ;;
            *Full*)   mode="full" ;;
            *)        exit 0 ;;
        esac
    fi

    local out="$REC_DIR/vitrum-$(date +%Y%m%d-%H%M%S).mp4"
    printf "%s" "$out" > "$OUT_FILE_STATE"

    if [[ "$mode" == "region" ]]; then
        local geom
        geom="$(slurp 2>/dev/null)" || exit 0
        [[ -n "$geom" ]] || exit 0
        wf-recorder -g "$geom" -f "$out" >/dev/null 2>&1 &
    else
        wf-recorder -f "$out" >/dev/null 2>&1 &
    fi

    echo $! > "$PID_FILE"
    refresh_waybar
    notify_user "Recording Started" "Press Super+Alt+R to stop"
}

status_json() {
    if is_recording; then
        printf '{"text":"󰑊 REC","tooltip":"Recording in progress (Click or Super+Alt+R to stop)","class":"recording"}\n'
    else
        printf '{"text":"","tooltip":"Recorder idle","class":"idle"}\n'
    fi
}

case "${1:-toggle}" in
    toggle)
        if is_recording; then
            stop_recording
        else
            start_recording "menu"
        fi
        ;;
    full)        is_recording && stop_recording || start_recording "full" ;;
    region)      is_recording && stop_recording || start_recording "region" ;;
    stop)        stop_recording ;;
    status-json) status_json ;;
    *)           die "Usage: recorder.sh [toggle|full|region|stop|status-json]" ;;
esac
