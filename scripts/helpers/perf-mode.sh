#!/usr/bin/env bash
# Vitrum — 4-Tier Performance & Visual Switcher (Ultra-Glass / Glass / Balanced / Eco)
# Dynamically adjusts blur passes, shadows & animations on the fly with ZERO restart!
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

apply_mode() {
    local mode="$1"
    local quiet="${2:-}"
    ensure_vitrum_dirs

    case "$mode" in
        ultra-glass|ultra)
            mode="ultra-glass"
            if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
                hyprctl --batch "\
                    keyword animations:enabled 1;\
                    keyword decoration:blur:enabled 1;\
                    keyword decoration:blur:passes 3;\
                    keyword decoration:blur:size 8;\
                    keyword decoration:shadow:enabled 1;\
                    keyword general:gaps_in 6;\
                    keyword general:gaps_out 12" >/dev/null 2>&1 || true
            fi
            set_state "perf_mode" "ultra-glass"
            [[ "$quiet" == "--quiet" ]] || notify_user "Visual Mode: Ultra Glass" "Maximum 3-pass refractive frosted blur & soft shadows"
            ;;
        glass)
            if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
                hyprctl --batch "\
                    keyword animations:enabled 1;\
                    keyword decoration:blur:enabled 1;\
                    keyword decoration:blur:passes 2;\
                    keyword decoration:blur:size 6;\
                    keyword decoration:shadow:enabled 1;\
                    keyword general:gaps_in 6;\
                    keyword general:gaps_out 12" >/dev/null 2>&1 || true
            fi
            set_state "perf_mode" "glass"
            [[ "$quiet" == "--quiet" ]] || notify_user "Visual Mode: Liquid Glass" "Optimized 2-pass glass (~35% less GPU) + spring physics"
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
            [[ "$quiet" == "--quiet" ]] || notify_user "Visual Mode: Balanced" "1-pass ultra-fast blur, shadows off — low GPU/CPU load"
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
            [[ "$quiet" == "--quiet" ]] || notify_user "Visual Mode: Eco / Game" "Blur & animations off — max FPS & battery life"
            ;;
        *)
            die "Unknown performance mode: $mode (use: ultra-glass | glass | balanced | eco)"
            ;;
    esac

    # Signal Waybar custom/perf module to refresh (zero polling!)
    pkill -RTMIN+8 waybar >/dev/null 2>&1 || true
}

toggle_mode() {
    local current
    current="$(get_state "perf_mode" "glass")"
    case "$current" in
        glass)       apply_mode "balanced" ;;
        balanced)    apply_mode "eco" ;;
        eco)         apply_mode "ultra-glass" ;;
        ultra-glass) apply_mode "glass" ;;
        *)           apply_mode "glass" ;;
    esac
}

status_json() {
    local current
    current="$(get_state "perf_mode" "glass")"
    case "$current" in
        ultra-glass)
            printf '{"text":"󰖲+","tooltip":"Mode: Ultra Glass (3-pass blur · Click or Super+Shift+P)","class":"ultra-glass"}\n'
            ;;
        glass)
            printf '{"text":"󰖲","tooltip":"Mode: Liquid Glass (2-pass GPU-optimized · Click or Super+Shift+P)","class":"glass"}\n'
            ;;
        balanced)
            printf '{"text":"󰾆","tooltip":"Mode: Balanced Low-GPU (1-pass blur · Click or Super+Shift+P)","class":"balanced"}\n'
            ;;
        eco)
            printf '{"text":"󰌪","tooltip":"Mode: Eco / Game Max-Perf (0-pass · Click or Super+Shift+P)","class":"eco"}\n'
            ;;
    esac
}

case "${1:-status}" in
    set)         shift; apply_mode "$@" ;;
    toggle)      toggle_mode ;;
    restore)     apply_mode "$(get_state "perf_mode" "glass")" --quiet ;;
    status)      get_state "perf_mode" "glass"; echo "" ;;
    status-json) status_json ;;
    *)           die "Usage: perf-mode.sh [set <ultra-glass|glass|balanced|eco>|toggle|restore|status|status-json]" ;;
esac
