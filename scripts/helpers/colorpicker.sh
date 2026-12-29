#!/usr/bin/env bash
# Vitrum — Screen Color Picker (hyprpicker)
set -euo pipefail

command -v hyprpicker >/dev/null 2>&1 || exit 1
color="$(hyprpicker -a 2>/dev/null)" || exit 0
[[ -n "$color" ]] || exit 0

notify-send -a "Vitrum" "Color Picked" "${color} copied to clipboard" >/dev/null 2>&1 || true
