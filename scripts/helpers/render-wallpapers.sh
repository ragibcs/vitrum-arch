#!/usr/bin/env bash
# Vitrum — Render Bundled Vector SVG Wallpapers to Crisp 2560x1440 PNGs
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

render_all_wallpapers() {
    local force="${1:-0}"
    local repo_root
    repo_root="$(resolve_repo_root)"
    ensure_vitrum_dirs

    local renderer=""
    if command -v rsvg-convert >/dev/null 2>&1; then
        renderer="rsvg"
    elif command -v magick >/dev/null 2>&1; then
        renderer="magick"
    else
        log_warn "Neither rsvg-convert (librsvg) nor magick found — skipping PNG wallpaper rendering."
        return 0
    fi

    local svg name out count=0
    for svg in "$repo_root/assets/wallpapers"/*.svg; do
        [[ -f "$svg" ]] || continue
        name="$(basename "$svg" .svg)"
        out="$VITRUM_WALLPAPER_DIR/${name}.png"
        if [[ "$force" -eq 0 && -f "$out" && "$out" -nt "$svg" ]]; then
            continue
        fi
        if [[ "$renderer" == "rsvg" ]]; then
            rsvg-convert -w 2560 -h 1440 "$svg" -o "$out"
        else
            magick -background none -density 150 "$svg" -resize 2560x1440! "$out"
        fi
        count=$((count + 1))
    done

    if [[ "$count" -gt 0 ]]; then
        log_ok "Rendered $count crisp 2K wallpapers to $VITRUM_WALLPAPER_DIR"
    fi
}

render_all_wallpapers "${1:-0}"
