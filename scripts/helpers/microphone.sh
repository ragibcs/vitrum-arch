#!/usr/bin/env bash
# Choose an input independently of the headphone/speaker profile.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/common.sh"

current="$(pactl get-default-source)" || { notify_user "Microphone" "PipeWire is unavailable"; exit 1; }
model=/sys/module/snd_sof_intel_hda_generic/parameters/hda_model
acer=no
if [[ -r "$model" && "$(<"$model")" == alc255-acer ]]; then acer=yes; fi
rows="$(pactl -f json list sources | jq -r --arg current "$current" --arg acer "$acer" '
    .[] | select(.name | endswith(".monitor") | not) |
    . as $s |
    ([.ports[]? | select(.name == $s.active_port)][0] // {}) as $port |
    select($port.availability != "not available") |
    (if $acer == "yes" and (.name | endswith("skl_hda_dsp_generic.HiFi__Mic2__source")) then "Headset microphone (3.5 mm)"
     elif .description | endswith("Digital Microphone") then "Built-in digital microphone"
     else .description end) as $label |
    [(if .name == $current then "●  " else "○  " end) + $label +
      (if .mute then "   ·   Muted" else "" end), .name] | @tsv')"
[[ -n "$rows" ]] || { notify_user "Microphone" "No microphone detected"; exit 1; }
mapfile -t items <<< "$rows"
index="$(printf '%s\n' "${items[@]}" | cut -f1 | rofi -dmenu -i -no-custom -no-show-icons -format i \
    -p "Microphone" -theme-str 'window { width: 560px; } listview { lines: 6; }')" || exit 0
[[ "$index" =~ ^[0-9]+$ ]] && ((index < ${#items[@]})) || exit 0
IFS=$'\t' read -r label source_name <<< "${items[index]}"
pactl set-default-source "$source_name"
notify_user "Default microphone" "${label:3}"
