#!/usr/bin/env bash
# Vitrum OS — Smart Default Browser Launcher (Super + B)
set -euo pipefail

# Respect user's configured default browser if set
if command -v xdg-settings >/dev/null 2>&1; then
    def="$(xdg-settings get default-web-browser 2>/dev/null || true)"
    if [[ -n "$def" ]]; then
        exec gtk-launch "$def" 2>/dev/null || xdg-open https:// >/dev/null 2>&1 &
        exit 0
    fi
fi

# Fallback detection across popular Wayland-ready browsers
for browser in firefox zen-browser brave chromium google-chrome-stable vivaldi librewolf floorp qutebrowser; do
    if command -v "$browser" >/dev/null 2>&1; then
        exec "$browser" "$@"
    fi
done

notify-send -a "Vitrum" "No Browser Found" "Install a browser, e.g.: sudo pacman -S firefox" >/dev/null 2>&1 || true
