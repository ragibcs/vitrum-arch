#!/usr/bin/env bash
# Vitrum — Zero-Idle-RAM Liquid Glass Audio Output Switcher (wpctl + Rofi)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

command -v wpctl >/dev/null 2>&1 || die "wireplumber (wpctl) is not installed."

# Extract human-readable PipeWire audio sinks cleanly from `wpctl status`
sinks="$(wpctl status 2>/dev/null | awk '
    /├─ Sinks:/ || /└─ Sinks:/ { in_sinks=1; next }
    in_sinks && /(├─|└─)/ { in_sinks=0 }
    in_sinks {
        line = $0
        sub(/^[^0-9*]*/, "", line)
        active = (line ~ /^\*/) ? "✦ " : "  "
        sub(/^\*[[:space:]]*/, "", line)
        if (match(line, /^([0-9]+)\.[[:space:]]+(.+)[[:space:]]+\[vol:/, m)) {
            name = m[2]
            sub(/[[:space:]]+$/, "", name)
            printf "%s󰕾  %s  [%s]\n", active, name, m[1]
        }
    }
')"

[[ -n "$sinks" ]] || { notify_user "Audio Output" "No PipeWire audio sinks found"; exit 0; }

choice="$(printf "%s\n󰓃  Open Full Mixer (pavucontrol)\n" "$sinks" | rofi -dmenu -i -p "󰕾 Output" \
    -mesg "Select default audio output device (PipeWire)" \
    -theme-str 'window { width: 560px; } listview { lines: 8; }')" || exit 0

[[ -n "$choice" ]] || exit 0

if [[ "$choice" == *"pavucontrol"* ]]; then
    exec pavucontrol
fi

sink_id="$(printf "%s" "$choice" | sed -n 's/.*\[\([0-9]\+\)\].*/\1/p')"
if [[ -n "$sink_id" ]]; then
    wpctl set-default "$sink_id"
    sink_name="$(printf "%s" "$choice" | sed -E 's/^[^󰕾]*󰕾[[:space:]]+//; s/[[:space:]]+\[[0-9]+\]$//')"
    notify_user "Audio Output Switched" "$sink_name"
fi
