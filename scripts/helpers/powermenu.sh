#!/usr/bin/env bash
set -euo pipefail

dir="${XDG_CONFIG_HOME:-$HOME/.config}/rofi"
labels=(Lock Suspend "Log out" Restart "Shut down")
icons=(lock suspend logout reboot shutdown)
uptime_str="$(uptime -p 2>/dev/null || true)"

entries() {
    for i in "${!labels[@]}"; do
        printf '%s\0icon\x1f%s/power-icons/%s.svg\n' "${labels[i]}" "$dir" "${icons[i]}"
    done
}

choice="$(entries | rofi -dmenu -no-custom -format i -show-icons \
    -mesg "${USER:-Vitrum}   ·   ${uptime_str:-Online}" -theme "$dir/powermenu.rasi")" || exit 0

case "$choice" in
    0) exec hyprlock ;;
    1) exec systemctl suspend ;;
    2|3|4)
        # A second selection protects unsaved work from a stray click.
        confirm="$(printf 'Cancel\n%s\n' "${labels[choice]}" | rofi -dmenu -no-custom \
            -format i -selected-row 0 -no-show-icons -theme "$dir/powermenu.rasi" \
            -mesg "Save your work first" \
            -theme-str "window { width: 464px; } textbox-title { str: \"${labels[choice]}?\"; } listview { columns: 2; } element { children: [ element-text ]; padding: 14px; }")" || exit 0
        [[ "$confirm" == 1 ]] || exit 0
        case "$choice" in
            2) exec hyprctl dispatch 'hl.dsp.exit()' ;;
            3) exec systemctl reboot ;;
            4) exec systemctl poweroff ;;
        esac ;;
esac
