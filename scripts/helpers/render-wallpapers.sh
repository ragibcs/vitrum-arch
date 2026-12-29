#!/usr/bin/env bash
# Cache the selected desktop artwork once. Login and switching work offline.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/common.sh"
ensure_vitrum_dirs
root="$(resolve_repo_root)"
size=1920:1080
force=0
for arg in "$@"; do
    case "$arg" in
        1|--force) force=1 ;;
        --4k) size=3840:2160; force=1 ;;
        --1080p) force=1 ;;
    esac
done
work="$(mktemp -d "$VITRUM_WALLPAPER_DIR/.import.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
failed=0
while IFS=$'\t' read -r name url credit; do
    [[ "$name" =~ ^[a-z0-9-]+$ && "$url" == https://w.wallhaven.cc/full/* ]] || die "Invalid wallpaper entry"
    out="$VITRUM_WALLPAPER_DIR/$name.jpg"
    if [[ -s "$out" && $force == 0 ]]; then continue; fi
    if [[ -n "${VITRUM_WALLPAPER_CACHE:-}" && -s "$VITRUM_WALLPAPER_CACHE/$name" ]]; then
        input="$VITRUM_WALLPAPER_CACHE/$name"
    else
        input="$work/original"
        if ! curl -fsS --retry 2 --max-time 60 "$url" -o "$input"; then
            log_warn "Could not download $credit"
            failed=1
            continue
        fi
    fi
    if ffmpeg -nostdin -v error -y -i "$input" -frames:v 1 -map_metadata -1 \
        -vf "scale=$size:force_original_aspect_ratio=increase,crop=$size" \
        -q:v 3 "$work/image.jpg" && [[ -s "$work/image.jpg" ]]; then
        mv "$work/image.jpg" "$out"
    else
        log_warn "Cannot decode $name"
        failed=1
    fi
done < "$root/assets/wallpapers/collection.tsv"
exit "$failed"
