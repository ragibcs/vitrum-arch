#!/usr/bin/env bash
# Vitrum — Spotlight Quick Actions & Instant Math Calculator (Super+K)
# Type a math expression like `= (1920 * 1080) / 1000` or pick any OS action!
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

actions=$(cat <<'EOF'
󰒓  Open Control Center (Super+D)
󰏘  Switch Theme — 12 Liquid Glass Themes (Super+Shift+T)
󰸉  Pick Wallpaper — 16 Artworks + Custom (Super+W)
󰆟  Dynamic Matugen Colors from Wallpaper (Super+Alt+W)
󰌪  Cycle Performance Tier — Ultra/Glass/Balanced/Eco (Super+Shift+P)
󰕮  Cycle Bar Layout — Floating/Slim/Bottom (Super+Alt+B)
󰚀  Toggle Zen Focus Mode (Super+Z)
󰅶  Toggle Caffeine / Keep Awake (Super+Alt+C)
󰖔  Toggle Night Light 4200K (Super+Alt+N)
󰖩  Wi-Fi Networks Menu
󰂯  Bluetooth Devices Menu
󰕾  Audio Output Device Switcher
󰄀  Screenshot Region & Annotate (Print)
󰈋  Screen Color Picker (Super+Shift+C)
󰑊  Screen Recorder Toggle MP4 (Super+Alt+R)
󰆍  Drop-Down Quake Glass Terminal (Super+\`)
󰙀  Toggle Tiling Layout — Dwindle / Master (Super+Alt+L)
󰅌  Clipboard History (Super+V)
󰌌  Interactive Keybindings Cheatsheet (Super+/ or Super+Ctrl+K)
󰑐  Update Vitrum OS (Super+Shift+U)
󰋼  System Health & Live RAM Report (vitrum doctor)
EOF
)

choice="$(printf "%s\n" "$actions" | rofi -dmenu -i -p "󰍉 Spotlight" \
    -mesg "Pick an OS command OR type '= 256 * 144' for instant calculation" \
    -theme-str 'window { width: 620px; } listview { lines: 11; }')" || exit 0

[[ -n "$choice" ]] || exit 0

# Instant Calculator Mode when prefixed with `=`
if [[ "$choice" == =* ]]; then
    expr="${choice#=}"
    result="$(printf "scale=4; %s\n" "$expr" | bc -l 2>/dev/null | sed 's/\.0000$//; s/\(\.[0-9]*[1-9]\)0*$/\1/')" || result=""
    if [[ -n "$result" ]]; then
        printf "%s" "$result" | wl-copy 2>/dev/null || true
        notify_user "Calculator" "${expr} = ${result}  (copied)"
    else
        notify_user "Calculator" "Invalid expression: ${expr}" "low"
    fi
    exit 0
fi

case "$choice" in
    *"Control Center"*)     exec "$SCRIPT_DIR/control-center.sh" ;;
    *"Switch Theme"*)       exec "$SCRIPT_DIR/../vitrum" theme menu ;;
    *"Pick Wallpaper"*)     exec "$SCRIPT_DIR/wallpaper.sh" menu ;;
    *"Dynamic Matugen"*)    exec "$SCRIPT_DIR/wallpaper.sh" dynamic ;;
    *"Performance Tier"*)   exec "$SCRIPT_DIR/perf-mode.sh" toggle ;;
    *"Bar Layout"*)         exec "$SCRIPT_DIR/bar-style.sh" toggle ;;
    *"Zen Focus"*)          exec "$SCRIPT_DIR/zen-mode.sh" toggle ;;
    *"Caffeine"*)           exec "$SCRIPT_DIR/caffeine.sh" toggle ;;
    *"Night Light"*)        exec "$SCRIPT_DIR/nightlight.sh" toggle ;;
    *"Wi-Fi"*)              exec "$SCRIPT_DIR/wifi-menu.sh" ;;
    *"Bluetooth"*)          exec "$SCRIPT_DIR/bluetooth-menu.sh" ;;
    *"Audio Output"*)       exec "$SCRIPT_DIR/audio-menu.sh" ;;
    *"Screenshot"*)         exec "$SCRIPT_DIR/screenshot.sh" region ;;
    *"Color Picker"*)       exec "$SCRIPT_DIR/colorpicker.sh" ;;
    *"Screen Recorder"*)    exec "$SCRIPT_DIR/recorder.sh" toggle ;;
    *"Quake Glass"*)        exec "$SCRIPT_DIR/quake-term.sh" ;;
    *"Tiling Layout"*)      exec "$SCRIPT_DIR/layout-toggle.sh" ;;
    *"Clipboard"*)          exec "$SCRIPT_DIR/clipboard.sh" ;;
    *"Keybindings"*)        exec "$SCRIPT_DIR/keybinds.sh" ;;
    *"Update Vitrum"*)      exec footclient --app-id=vitrum-float -e sh -c 'vitrum update; read -n 1 -p "Press any key to close..."' ;;
    *"System Health"*)      exec footclient --app-id=vitrum-float -e sh -c 'vitrum doctor; read -n 1 -p "Press any key to close..."' ;;
esac
