#!/usr/bin/env bash
# PipeWire exposes some laptop speakers and headphones in separate UCM profiles.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/common.sh"

outputs() {
    local current
    current="$(pactl get-default-sink)"
    pactl -f json list sinks | jq -r --arg current "$current" '
        .[] | select(.name != "auto_null") |
        . as $sink |
        ([.ports[]? | select(.name == $sink.active_port)][0] // {}) as $port |
        select($port.availability != "not available") |
        [(if .name == $current then "●  " else "○  " end) +
          (if .name | startswith("alsa_output.pci-") then ($port.description // .description) else .description end),
         "sink", .name] | @tsv'
    pactl -f json list cards | jq -r '
        .[] | select(.active_profile | startswith("HiFi (")) | . as $card |
        ["Speaker","Headphones"][] as $device |
        select($card.active_profile | contains($device) | not) |
        $card.ports["[Out] " + $device] as $port |
        select($port != null and $port.availability != "not available") |
        ([$card.profiles | to_entries[] |
          select(.key | startswith("HiFi (") and contains($device)) |
          select(.value.available != false)] | max_by(.value.priority)) as $profile |
        select($profile != null) |
        ["○  " + $port.description, "profile", $card.name, $profile.key, $device] | @tsv'
}

rows="$(outputs)" || { notify_user "Audio" "Cannot connect to PipeWire"; exit 1; }
if [[ -z "$rows" ]]; then
    notify_user "No audio output" "Check the sound card and firmware with vitrum doctor"
    exit 1
fi
mapfile -t items <<< "$rows"
if command -v pavucontrol >/dev/null; then items+=($'Open mixer\tmixer'); fi
index="$(printf '%s\n' "${items[@]}" | cut -f1 | rofi -dmenu -i -no-custom -format i -p "Audio output" \
    -theme-str 'window { width: 520px; } listview { lines: 7; }')" || exit 0
[[ "$index" =~ ^[0-9]+$ ]] || exit 0
IFS=$'\t' read -r label kind target profile device <<< "${items[index]}"
case "$kind" in
    mixer) exec pavucontrol ;;
    profile)
        pactl set-card-profile "$target" "$profile"
        prefix="alsa_output.${target#alsa_card.}."
        sink=""
        for ((i=0; i<30; i++)); do
            sink="$(pactl -f json list sinks | jq -r --arg prefix "$prefix" --arg port "[Out] $device" '
                [.[] | select((.name | startswith($prefix)) and .active_port == $port)][0].name // empty')"
            [[ -n "$sink" ]] && break
            sleep 0.1
        done
        [[ -n "$sink" ]] || { notify_user "Audio" "Output unavailable. Check the mixer."; exit 1; }
        target="$sink"
        ;;
esac
pactl set-default-sink "$target"
notify_user "Audio output" "${label:3}"
