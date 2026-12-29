#!/usr/bin/env bash
# Vitrum — Zero-Idle-RAM Liquid Glass Bluetooth Manager (bluetoothctl + Rofi)
# Replaces always-running blueman-applet (~45-55 MB Python/GTK RAM saved!)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

command -v bluetoothctl >/dev/null 2>&1 || die "bluez-utils (bluetoothctl) is not installed."

powered="no"
bluetoothctl show 2>/dev/null | grep -q "Powered: yes" && powered="yes"

toggle_line="󰂯  Turn Bluetooth On"
[[ "$powered" == "yes" ]] && toggle_line="󰂲  Turn Bluetooth Off"

devices=""
if [[ "$powered" == "yes" ]]; then
    while IFS= read -r line; do
        [[ -n "$line" ]] || continue
        mac="$(awk '{print $2}' <<< "$line")"
        name="$(cut -d' ' -f3- <<< "$line")"
        if bluetoothctl info "$mac" 2>/dev/null | grep -q "Connected: yes"; then
            devices+="✦ 󰂱  ${name}  [${mac}]"$'\n'
        else
            devices+="  󰂯  ${name}  [${mac}]"$'\n'
        fi
    done < <(bluetoothctl devices 2>/dev/null || true)
fi

menu="${toggle_line}"$'\n'"󰑐  Scan 5s for New Devices"
[[ -n "$devices" ]] && menu+=$'\n'"${devices%$'\n'}"

choice="$(printf "%s\n" "$menu" | rofi -dmenu -i -p "󰂯 Bluetooth" \
    -mesg "Click a device to toggle connect/disconnect (Zero-RAM menu)" \
    -theme-str 'window { width: 520px; } listview { lines: 10; }')" || exit 0

[[ -n "$choice" ]] || exit 0

case "$choice" in
    *"Turn Bluetooth Off"*)
        bluetoothctl power off >/dev/null 2>&1 || true
        notify_user "Bluetooth" "Bluetooth powered off"
        ;;
    *"Turn Bluetooth On"*)
        bluetoothctl power on >/dev/null 2>&1 || true
        notify_user "Bluetooth" "Bluetooth powered on"
        ;;
    *"Scan 5s"*)
        notify_user "Bluetooth" "Scanning for nearby devices (5s)..."
        bluetoothctl --timeout 5 scan on >/dev/null 2>&1 || true
        exec "$0"
        ;;
    *)
        mac="$(printf "%s" "$choice" | sed -n 's/.*\[\([0-9A-Fa-f:]*\)\].*/\1/p')"
        [[ -n "$mac" ]] || exit 0
        if bluetoothctl info "$mac" 2>/dev/null | grep -q "Connected: yes"; then
            bluetoothctl disconnect "$mac" >/dev/null 2>&1 && notify_user "Bluetooth" "Disconnected $mac"
        else
            bluetoothctl trust "$mac" >/dev/null 2>&1 || true
            if bluetoothctl connect "$mac" >/dev/null 2>&1; then
                notify_user "Bluetooth" "Connected to $mac"
            else
                notify_user "Bluetooth" "Failed to connect to $mac" "critical"
            fi
        fi
        ;;
esac
