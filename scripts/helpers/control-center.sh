#!/usr/bin/env bash
# Vitrum — Liquid Glass Quick Control Center (0 MB Idle RAM!)
# Triggered via Super+D or clicking the Waybar Control Center pill.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

theme_now="$(get_state "theme" "liquid-glass")"
perf_now="$(get_state "perf_mode" "glass")"
bar_now="$(get_state "bar_style" "floating")"
nl_now="$(get_state "nightlight" "off")"
caf_now="$(get_state "caffeine" "off")"
zen_now="$(get_state "zen_mode" "off")"

wifi_state="Disconnected"
if command -v nmcli >/dev/null 2>&1; then
    ssid="$(nmcli -t -f active,ssid dev wifi 2>/dev/null | awk -F: '$1=="yes"{print $2; exit}')"
    [[ -n "$ssid" ]] && wifi_state="$ssid"
fi

bt_state="Off"
if command -v bluetoothctl >/dev/null 2>&1; then
    bluetoothctl show 2>/dev/null | grep -q "Powered: yes" && bt_state="On"
fi

dnd_state="Off"
if command -v makoctl >/dev/null 2>&1 && makoctl mode 2>/dev/null | grep -qx "dnd"; then
    dnd_state="On"
fi

ram_used="$(free -h | awk '/^Mem:/ {print $3 " / " $2}')"

menu=$(cat <<EOF
󰖩  Wi-Fi  ·  ${wifi_state}
󰂯  Bluetooth  ·  ${bt_state}
󰕾  Audio Output Switcher (PipeWire)
󰏘  Theme Gallery (12 Themes)  ·  ${theme_now}
󰸉  Wallpaper Picker (16+ Artworks)
󰆟  Dynamic Glass Colors from Wallpaper (Matugen)
󰌪  Performance Tier  ·  ${perf_now}
󰕮  Status Bar Layout  ·  ${bar_now}
󰖔  Night Light (4200K)  ·  ${nl_now}
󰅶  Caffeine / Keep Awake  ·  ${caf_now}
󰚀  Zen Focus Mode  ·  ${zen_now}
󰂛  Do Not Disturb  ·  ${dnd_state}
󰑐  Update Vitrum OS
󰋼  System Health & RAM Report
EOF
)

choice="$(printf "%s\n" "$menu" | rofi -dmenu -i -p "󰒓 Control" \
    -mesg "Vitrum OS Control Center  ·  RAM: ${ram_used}  ·  Zero Idle Bloat" \
    -theme-str 'window { width: 560px; } listview { lines: 14; }')" || exit 0

[[ -n "$choice" ]] || exit 0

case "$choice" in
    *"Wi-Fi"*)              exec "$SCRIPT_DIR/wifi-menu.sh" ;;
    *"Bluetooth"*)          exec "$SCRIPT_DIR/bluetooth-menu.sh" ;;
    *"Audio Output"*)       exec "$SCRIPT_DIR/audio-menu.sh" ;;
    *"Theme Gallery"*)      exec "$SCRIPT_DIR/../vitrum" theme menu ;;
    *"Wallpaper Picker"*)   exec "$SCRIPT_DIR/wallpaper.sh" menu ;;
    *"Dynamic Glass"*)      exec "$SCRIPT_DIR/wallpaper.sh" dynamic ;;
    *"Performance Tier"*)   exec "$SCRIPT_DIR/perf-mode.sh" toggle ;;
    *"Status Bar Layout"*)  exec "$SCRIPT_DIR/bar-style.sh" toggle ;;
    *"Night Light"*)        exec "$SCRIPT_DIR/nightlight.sh" toggle ;;
    *"Caffeine"*)           exec "$SCRIPT_DIR/caffeine.sh" toggle ;;
    *"Zen Focus"*)          exec "$SCRIPT_DIR/zen-mode.sh" toggle ;;
    *"Do Not Disturb"*)     exec "$SCRIPT_DIR/osd.sh" dnd-toggle ;;
    *"Update Vitrum"*)      exec footclient --app-id=vitrum-float -e sh -c 'vitrum update; read -n 1 -p "Press any key to close..."' ;;
    *"System Health"*)      exec footclient --app-id=vitrum-float -e sh -c 'vitrum doctor; read -n 1 -p "Press any key to close..."' ;;
esac
