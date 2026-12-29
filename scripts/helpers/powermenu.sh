#!/usr/bin/env bash
# Vitrum — Liquid Glass Horizontal Power Menu (Zero external hostname dependency)
set -euo pipefail

uptime_str="$(uptime -p 2>/dev/null | sed 's/^up //' || echo "active")"
host_name="${HOSTNAME:-$(cat /etc/hostname 2>/dev/null || echo arch)}"

choice="$(printf "󰌾  Lock\n󰤄  Suspend\n󰍃  Logout\n󰜉  Reboot\n⏻  Shutdown\n" | \
    rofi -dmenu -i -mesg "Uptime: ${uptime_str}  ·  ${USER}@${host_name}" \
        -theme "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/powermenu.rasi")" || exit 0

case "$choice" in
    *Lock*)     hyprlock ;;
    *Suspend*)  systemctl suspend ;;
    *Logout*)   hyprctl dispatch exit ;;
    *Reboot*)   systemctl reboot ;;
    *Shutdown*) systemctl poweroff ;;
esac
