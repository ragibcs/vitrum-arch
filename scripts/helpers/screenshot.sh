#!/usr/bin/env bash
# Vitrum — Screenshot Utility (grim + slurp + satty)
set -euo pipefail

SHOT_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SHOT_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$SHOT_DIR/vitrum-${STAMP}.png"

mode="${1:-region}"

case "$mode" in
    region)
        geom="$(slurp 2>/dev/null)" || exit 0
        [[ -n "$geom" ]] || exit 0
        if command -v satty >/dev/null 2>&1; then
            grim -g "$geom" - | satty --filename - --output-filename "$OUT" --copy-command wl-copy --early-exit
        else
            grim -g "$geom" "$OUT"
            wl-copy < "$OUT"
        fi
        ;;
    full)
        grim "$OUT"
        wl-copy < "$OUT"
        ;;
    window)
        geom="$(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')"
        grim -g "$geom" "$OUT"
        wl-copy < "$OUT"
        ;;
    *)
        echo "Usage: screenshot.sh [region|full|window]" >&2
        exit 1
        ;;
esac

if [[ -f "$OUT" ]]; then
    notify-send -a "Vitrum" -i "$OUT" "Screenshot Saved" "$(basename "$OUT") (copied to clipboard)" >/dev/null 2>&1 || true
fi
