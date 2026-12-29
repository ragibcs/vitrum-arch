#!/usr/bin/env bash
# Vitrum OS — First-Boot Luxury Welcome & Quick Personalization Card
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

# When called with --first-boot, only run once
if [[ "${1:-}" == "--first-boot" ]]; then
    [[ "$(get_state "welcomed" "0")" == "1" ]] && exit 0
    set_state "welcomed" "1"
    sleep 1.2
fi

gpu="$(detect_gpu)"
theme_now="$(get_state "theme" "liquid-glass")"
perf_now="$(get_state "perf_mode" "glass")"
bar_now="$(get_state "bar_style" "floating")"

menu=$(cat <<EOF
✦  Start Using Vitrum OS (Close Welcome)
󰏘  Choose Theme Gallery (12 Modern Themes · Current: ${theme_now})
󰕮  Choose Status Bar Layout (Floating / Slim / Bottom · Current: ${bar_now})
󰌪  Choose Performance Tier (Ultra / Glass / Balanced / Eco · Current: ${perf_now})
󰌌  View All Keyboard Shortcuts (Super+/)
󰒓  Open Liquid Glass Control Center (Super+D)
EOF
)

choice="$(printf "%s\n" "$menu" | rofi -dmenu -i -p "󰣇 Welcome" \
    -mesg "Welcome to Vitrum OS v${VITRUM_VERSION}  ·  GPU: ${gpu}  ·  Press Super+K anytime for Spotlight" \
    -theme-str 'window { width: 660px; } listview { lines: 6; }')" || exit 0

case "$choice" in
    *"Theme Gallery"*)      exec "$SCRIPT_DIR/../vitrum" theme menu ;;
    *"Status Bar"*)         exec "$SCRIPT_DIR/bar-style.sh" toggle ;;
    *"Performance Tier"*)   exec "$SCRIPT_DIR/perf-mode.sh" toggle ;;
    *"Shortcuts"*)          exec "$SCRIPT_DIR/keybinds.sh" ;;
    *"Control Center"*)     exec "$SCRIPT_DIR/control-center.sh" ;;
    *)                      exit 0 ;;
esac
