#!/usr/bin/env bash
# Vitrum — Zero-Idle-RAM Liquid Glass Wi-Fi Manager (nmcli + Rofi)
# Handles SSIDs with spaces or colons cleanly! Saves ~35-45 MB RAM vs nm-applet.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

command -v nmcli >/dev/null 2>&1 || die "NetworkManager (nmcli) is not installed."

wifi_enabled="$(nmcli -fields WIFI g | tail -n 1 | xargs)"
toggle_line="󰖩  Enable Wi-Fi"
[[ "$wifi_enabled" == "enabled" ]] && toggle_line="󰖪  Disable Wi-Fi"

networks=""
if [[ "$wifi_enabled" == "enabled" ]]; then
    # Parse terse nmcli output preserving colons inside SSIDs
    networks="$(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan auto 2>/dev/null | \
        awk -F: 'NF>=4 {
            ssid = $4
            for (i=5; i<=NF; i++) ssid = ssid ":" $i
            gsub(/\\:/, ":", ssid)
            if (ssid == "" || seen[ssid]++) next
            mark = ($1 == "*") ? "✦" : " "
            sec  = ($3 == "" || $3 == "--") ? "󰿆" : "󰌾"
            printf "%s %s %3s%%  %s\n", mark, sec, $2, ssid
        }')"
fi

menu="${toggle_line}"$'\n'"󰑐  Rescan Networks"
[[ -n "$networks" ]] && menu+=$'\n'"$networks"

choice="$(printf "%s\n" "$menu" | rofi -dmenu -i -p "󰖩 Wi-Fi" \
    -mesg "Select a network to connect (Zero-RAM nmcli menu)" \
    -theme-str 'window { width: 520px; } listview { lines: 10; }')" || exit 0

[[ -n "$choice" ]] || exit 0

case "$choice" in
    *"Disable Wi-Fi"*)
        nmcli radio wifi off
        notify_user "Wi-Fi" "Wi-Fi radio disabled"
        ;;
    *"Enable Wi-Fi"*)
        nmcli radio wifi on
        notify_user "Wi-Fi" "Wi-Fi radio enabled"
        ;;
    *"Rescan Networks"*)
        nmcli device wifi rescan >/dev/null 2>&1 || true
        exec "$0"
        ;;
    *)
        ssid="$(printf "%s" "$choice" | sed -E 's/^.*[0-9]+%[[:space:]]+//')"
        [[ -n "$ssid" ]] || exit 0
        if nmcli -g NAME connection show | grep -Fxq "$ssid"; then
            if nmcli connection up id "$ssid" >/dev/null 2>&1; then
                notify_user "Wi-Fi Connected" "Connected to $ssid"
                exit 0
            fi
        fi
        if nmcli device wifi connect "$ssid" >/dev/null 2>&1; then
            notify_user "Wi-Fi Connected" "Connected to $ssid"
        else
            pass="$(rofi -dmenu -password -p "󰌾 Password" -mesg "Enter Wi-Fi password for: $ssid")" || exit 0
            [[ -n "$pass" ]] || exit 0
            if nmcli device wifi connect "$ssid" password "$pass" >/dev/null 2>&1; then
                notify_user "Wi-Fi Connected" "Connected to $ssid"
            else
                notify_user "Wi-Fi Error" "Failed to connect to $ssid" "critical"
            fi
        fi
        ;;
esac
