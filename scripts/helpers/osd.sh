#!/usr/bin/env bash
# Vitrum — Lightweight Mako Progress-Bar OSD (Volume, Brightness, Mic, DND)
# Zero background daemon RAM — invoked on hardware key events only!
set -euo pipefail

send_osd() {
    local title="$1"
    local body="$2"
    local pct="${3:-}"
    if [[ -n "$pct" ]]; then
        notify-send -a "vitrum-osd" -h "int:value:${pct}" -h "string:x-canonical-private-synchronous:vitrum-osd" "$title" "$body" >/dev/null 2>&1 || true
    else
        notify-send -a "vitrum-osd" -h "string:x-canonical-private-synchronous:vitrum-osd" "$title" "$body" >/dev/null 2>&1 || true
    fi
}

get_volume_pct() {
    wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{printf "%d", ($2 * 100) + 0.5}'
}

is_muted() {
    wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | grep -q '\[MUTED\]'
}

case "${1:-}" in
    vol-up)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
        wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+
        pct="$(get_volume_pct)"
        send_osd "󰕾  Volume" "${pct}%" "$pct"
        ;;
    vol-down)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
        wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
        pct="$(get_volume_pct)"
        send_osd "󰖀  Volume" "${pct}%" "$pct"
        ;;
    vol-mute)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
        if is_muted; then
            send_osd "󰝟  Audio Muted" "Output muted" 0
        else
            pct="$(get_volume_pct)"
            send_osd "󰕾  Audio Unmuted" "${pct}%" "$pct"
        fi
        ;;
    mic-mute)
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -q '\[MUTED\]'; then
            send_osd "󰍭  Microphone" "Muted" 0
        else
            send_osd "󰍬  Microphone" "Active" 100
        fi
        ;;
    bright-up)
        brightnessctl set +5% >/dev/null 2>&1 || exit 0
        pct="$(brightnessctl -m | cut -d, -f4 | tr -d '%')"
        send_osd "󰃠  Brightness" "${pct}%" "$pct"
        ;;
    bright-down)
        max_b="$(brightnessctl max 2>/dev/null || echo 100)"
        [[ "$max_b" =~ ^[0-9]+$ && "$max_b" -gt 0 ]] || max_b=100
        min_b=$(( (max_b * 5 + 99) / 100 ))
        (( min_b < 1 )) && min_b=1
        brightnessctl --min-value="$min_b" set 5%- >/dev/null 2>&1 || exit 0
        pct="$(brightnessctl -m | cut -d, -f4 | tr -d '%')"
        send_osd "󰃞  Brightness" "${pct}%" "$pct"
        ;;
    dnd-toggle)
        if makoctl mode 2>/dev/null | grep -qx "dnd"; then
            makoctl mode -r dnd >/dev/null 2>&1 || true
            send_osd "󰂚  Notifications" "Do Not Disturb disabled"
        else
            send_osd "󰂛  Notifications" "Do Not Disturb enabled"
            sleep 0.4
            makoctl mode -a dnd >/dev/null 2>&1 || true
        fi
        ;;
    *)
        echo "Usage: osd.sh [vol-up|vol-down|vol-mute|mic-mute|bright-up|bright-down|dnd-toggle]" >&2
        exit 1
        ;;
esac
