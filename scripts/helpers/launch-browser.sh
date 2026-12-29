#!/usr/bin/env bash
# Launch the desktop default with its supplied URLs, then try installed browsers.
set -euo pipefail

if command -v xdg-settings >/dev/null && command -v gtk-launch >/dev/null; then
    desktop="$(xdg-settings get default-web-browser 2>/dev/null || true)"
    if [[ -n "$desktop" ]] && gtk-launch "$desktop" "$@" 2>/dev/null; then
        exit 0
    fi
fi

for browser in firefox zen-browser brave chromium google-chrome-stable vivaldi librewolf floorp qutebrowser; do
    if command -v "$browser" >/dev/null 2>&1; then
        exec "$browser" "$@"
    fi
done
notify-send -a Vitrum "Browser unavailable" "Set a default browser or install Firefox." 2>/dev/null || true
exit 1
