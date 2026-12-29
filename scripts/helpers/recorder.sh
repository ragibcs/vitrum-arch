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
    [[ -s "$PID_FILE" && -s "$OUT_FILE_STATE" ]] || return 1
    local pid out
    pid="$(<"$PID_FILE")"
    out="$(<"$OUT_FILE_STATE")"
    [[ "$pid" =~ ^[1-9][0-9]*$ && -r "/proc/$pid/cmdline" &&
       "$out" == "$REC_DIR"/vitrum-*.mp4 && "/proc/$pid/exe" -ef "$(command -v wf-recorder)" ]] &&
        grep -Fzxq -- "$out" "/proc/$pid/cmdline" 2>/dev/null
}

stop_recording() {
    if ! is_recording; then
        rm -f "$PID_FILE"
        refresh_waybar
        return 0
    fi
    local pid last attempt
    pid="$(<"$PID_FILE")"
    last="$(<"$OUT_FILE_STATE")"
    kill -INT "$pid" 2>/dev/null || true
    for ((attempt=0; attempt<100; attempt++)); do
        is_recording || break
        sleep 0.05
    done
    if is_recording; then
        notify_user "Recording" "Still finishing the video. Try stopping again shortly."
        return 1
    fi
    rm -f "$PID_FILE"
    refresh_waybar
    if [[ -s "$last" ]] && ffprobe -v error -select_streams v:0 -show_entries stream=codec_type \
        -of csv=p=0 "$last" 2>/dev/null | grep -qx video; then
        printf "%s" "$last" | wl-copy 2>/dev/null || true
        notify_user "Recording Saved" "$(basename "$last") (path copied)"
    else
        notify_user "Recording incomplete" "No playable video was found. Check the recording folder." critical
        return 1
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

    local out="$REC_DIR/vitrum-$(date +%Y%m%d-%H%M%S-%N).mp4"
    local -a args=()
    if [[ "$mode" == region ]]; then
        local geom
        geom="$(slurp 2>/dev/null)" || exit 0
        [[ -n "$geom" ]] || exit 0
        args=(-g "$geom")
    fi
    printf "%s" "$out" > "$OUT_FILE_STATE"
    env --default-signal=INT wf-recorder "${args[@]}" -f "$out" >/dev/null 2>&1 &
    echo $! > "$PID_FILE"
    sleep 0.3
    if ! is_recording; then
        rm -f "$PID_FILE"
        notify_user "Recording failed" "Could not start wf-recorder." critical
        return 1
    fi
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
    full|region) if is_recording; then stop_recording; else start_recording "$1"; fi ;;
    stop)        stop_recording ;;
    status-json) status_json ;;
    *)           die "Usage: recorder.sh [toggle|full|region|stop|status-json]" ;;
esac
