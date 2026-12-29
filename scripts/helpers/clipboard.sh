#!/usr/bin/env bash
# Vitrum — Clipboard History Manager (cliphist + Rofi)
set -euo pipefail

command -v cliphist >/dev/null 2>&1 || exit 1

selected="$(cliphist list | rofi -dmenu -i -p "󰅌 Clipboard" -mesg "Select entry to copy · Clear all via 'vitrum clip-clear'")" || exit 0
[[ -n "$selected" ]] || exit 0

printf "%s" "$selected" | cliphist decode | wl-copy
notify-send -a "Vitrum" "Clipboard" "Copied selection to clipboard" >/dev/null 2>&1 || true
