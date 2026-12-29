#!/usr/bin/env bash
# Vitrum — Drop-Down Quake Glass Terminal (Super + `)
# Uses Hyprland special:quake workspace: instant toggle, launches footclient only when needed!
set -euo pipefail

if ! hyprctl clients -j 2>/dev/null | jq -e '.[] | select(.class == "vitrum-quake")' >/dev/null 2>&1; then
    footclient --app-id=vitrum-quake >/dev/null 2>&1 &
    sleep 0.15
fi

hyprctl dispatch togglespecialworkspace quake >/dev/null 2>&1 || true
