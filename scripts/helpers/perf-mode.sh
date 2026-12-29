#!/usr/bin/env bash
# Vitrum — 3-Tier Performance Switcher (Glass / Balanced / Eco-Game)
# Dynamically adjusts blur, shadows, animations & opacity on the fly with zero restart!
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

apply_mode() {
    local mode="$1"
    local quiet="${2:-}"
    ensure_vitrum_dirs

    case "$mode" in
        glass)
            if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
                hyprctl --batch "\
                    keyword animations:enabled 1;\
                    keyword decoration:blur:enabled 1;\
                    keyword decoration:blur:passes 3;\
                    keyword decoration:blur:size 7;\
                    keyword decoration:shadow:enabled 1;\
                    keyword general:gaps_in 6;\
                    keyword general:gaps_out 12" >/dev/null 2>&1 || true
            fi
            set_state "perf_mode" "glass"
            [[ "$quiet" == "--quiet" ]] || notify_user "Visual Mode: Liquid Glass" "Full 3-pass refractive blur & spring physics"
            ;;
        balanced)
            if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
                hyprctl --batch "\
                    keyword animations:enabled 1;\
                    keyword decoration:blur:enabled 1;\
                    keyword decoration:blur:passes 1;\
                    keyword decoration:blur:size 4;\
                    keyword decoration:shadow:enabled 0;\
                    keyword general:gaps_in 5;\
                    keyword general:gaps_out 10" >/dev/null 2>&1 || true
            fi
            set_state "perf_mode" "balanced"
            [[ "$quiet" == "--quiet" ]] || notify_user "Visual Mode: Balanced" "1-pass fast blur, shadows off — low GPU load"
            ;;
        eco|game)
            mode="eco"
            if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
                hyprctl --batch "\
                    keyword animations:enabled 0;\
                    keyword decoration:blur:enabled 0;\
                    keyword decoration:shadow:enabled 0;\
                    keyword general:gaps_in 2;\
                    keyword general:gaps_out 4" >/dev/null 2>&1 || true
            fi
            set_state "perf_mode" "eco"
            [[ "$quiet" == "--quiet" ]] || notify_user "Visual Mode: Eco / Game" "Blur & animations off — max FPS & battery"
            ;;
        *)
            die "Unknown performance mode: $mode (use: glass | balanced | eco)"
            ;;
    esac

    # Signal Waybar custom/perf module to refresh instantly
    pkill -RTMIN+8 waybar >/dev/null 2>&1 || true
}

toggle_mode() {
    local current
    current="$(get_state "perf_mode" "glass")"
    case "$current" in
        glass)    apply_mode "balanced" ;;
        balanced) apply_mode "eco" ;;
        *)        apply_mode "glass" ;;
    esac
}

status_json() {
    local current
    current="$(get_state "perf_mode" "glass")"
    case "$current" in
        glass)
            printf '{"text":"󰖲","tooltip":"Mode: Liquid Glass (Click or Super+Shift+P to cycle)","class":"glass"}\n'
            ;;
        balanced)
            printf '{"text":"󰾆","tooltip":"Mode: Balanced Low-GPU (Click or Super+Shift+P to cycle)","class":"balanced"}\n'
            ;;
        eco)
            printf '{"text":"󰌪","tooltip":"Mode: Eco / Game Max-Perf (Click or Super+Shift+P to cycle)","class":"eco"}\n'
            ;;
    esac
}

case "${1:-status}" in
    set)         shift; apply_mode "$@" ;;
    toggle)      toggle_mode ;;
    restore)     apply_mode "$(get_state "perf_mode" "glass")" --quiet ;;
    status)      get_state "perf_mode" "glass"; echo "" ;;
    status-json) status_json ;;
    *)           die "Usage: perf-mode.sh [set <glass|balanced|eco>|toggle|restore|status|status-json]" ;;
esac
