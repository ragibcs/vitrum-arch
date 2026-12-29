#!/usr/bin/env bash
# Vitrum — Liquid Glass Horizontal Power Menu
set -euo pipefail

uptime_str="$(uptime -p | sed 's/^up //')"
choice="$(printf "󰌾\nLock\x00\n󰤄\nSuspend\x00\n󰍃\nLogout\x00\n󰜉\nReboot\x00\n⏻\nShutdown" | \
    awk 'BEGIN{RS="\0"; ORS="\n"} {gsub(/\n/,"  "); if (NF) print}' | \
    rofi -dmenu -i -mesg "Uptime: ${uptime_str}  ·  ${USER}@$(hostname)" \
        -theme "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/powermenu.rasi")" || exit 0

case "$choice" in
    *Lock*)     hyprlock ;;
    *Suspend*)  systemctl suspend ;;
    *Logout*)   hyprctl dispatch exit ;;
    *Reboot*)   systemctl reboot ;;
    *Shutdown*) systemctl poweroff ;;
esac
