#!/usr/bin/env bash
# Vitrum — Unified Wallpaper Manager (awww / swww / hyprpaper + Rofi Grid + Matugen Dynamic Glass)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"
# shellcheck source=../lib/theme-engine.sh
source "$SCRIPT_DIR/../lib/theme-engine.sh"

detect_backend() {
    if command -v awww >/dev/null 2>&1; then
        echo "awww"
    elif command -v swww >/dev/null 2>&1; then
        echo "swww"
    elif command -v hyprpaper >/dev/null 2>&1; then
        echo "hyprpaper"
    else
        echo "none"
    fi
}

ensure_daemon() {
    local backend
    backend="$(detect_backend)"
    case "$backend" in
        awww|swww)
            "$backend" query >/dev/null 2>&1 && return 0
            if ! pgrep -u "$UID" -x "$backend-daemon" >/dev/null; then
                spawn_detached "$backend-daemon"
            fi
            local attempt
            for ((attempt=0; attempt<60; attempt++)); do
                sleep 0.05
                "$backend" query >/dev/null 2>&1 && return 0
            done
            die "$backend daemon did not become ready"
            ;;
        hyprpaper)
            if ! pgrep -x hyprpaper >/dev/null 2>&1; then
                spawn_detached hyprpaper
                sleep 0.4
            fi
            ;;
    esac
}

list_all_wallpapers() {
    local dirs=("$VITRUM_WALLPAPER_DIR" "$VITRUM_USER_WALLPAPER_DIR")
    local d
    for d in "${dirs[@]}"; do
        [[ -d "$d" ]] || continue
        find "$d" -maxdepth 2 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null
    done | sort -u
}

set_wallpaper() {
    local img="$1"
    local quiet="${2:-}"
    [[ -f "$img" ]] || die "Wallpaper file not found: $img"

    ensure_vitrum_dirs
    local backend
    backend="$(detect_backend)"

    if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
        ensure_daemon
        case "$backend" in
            awww|swww)
                if [[ "${3:-}" == restore || "$(get_state perf_mode glass)" == eco ]]; then
                    "$backend" img "$img" --transition-type none
                else
                    "$backend" img "$img" --transition-type fade --transition-duration 0.4 --transition-fps 30
                fi
                ;;
            hyprpaper)
                hyprctl hyprpaper preload "$img" >/dev/null 2>&1 || true
                hyprctl hyprpaper wallpaper ",$img" >/dev/null 2>&1 || true
                ;;
        esac
    fi

    set_state "wallpaper" "$img"
    if [[ "$quiet" != "--quiet" ]]; then
        notify_user "Wallpaper Updated" "$(basename "$img")"
    fi
}

restore_wallpaper() {
    local saved
    saved="$(get_state "wallpaper" "")"
    if [[ -n "$saved" && -f "$saved" ]]; then
        set_wallpaper "$saved" --quiet restore
        return 0
    fi
    local theme
    theme="$(get_state "theme" "liquid-glass")"
    local ext file
    if file="$(find_theme_file "$theme")"; then
        source "$file"
        theme="${THEME_WALLPAPER:-$theme}"
    fi
    if [[ -f "$theme" ]]; then
        set_wallpaper "$theme" --quiet restore
        return
    fi
    for ext in jpg png; do
        if [[ -f "$VITRUM_WALLPAPER_DIR/$theme.$ext" ]]; then
            set_wallpaper "$VITRUM_WALLPAPER_DIR/$theme.$ext" --quiet restore
            return
        fi
    done
}

next_wallpaper() {
    mapfile -t walls < <(list_all_wallpapers)
    [[ "${#walls[@]}" -gt 0 ]] || die "No wallpapers found in $VITRUM_WALLPAPER_DIR or $VITRUM_USER_WALLPAPER_DIR"
    local current
    current="$(get_state "wallpaper" "")"
    local idx=0 i
    for i in "${!walls[@]}"; do
        if [[ "${walls[$i]}" == "$current" ]]; then
            idx=$(( (i + 1) % ${#walls[@]} ))
            break
        fi
    done
    set_wallpaper "${walls[$idx]}"
}

prev_wallpaper() {
    mapfile -t walls < <(list_all_wallpapers)
    [[ "${#walls[@]}" -gt 0 ]] || die "No wallpapers found in $VITRUM_WALLPAPER_DIR or $VITRUM_USER_WALLPAPER_DIR"
    local current
    current="$(get_state "wallpaper" "")"
    local n="${#walls[@]}"
    local idx=$((n - 1)) i
    for i in "${!walls[@]}"; do
        if [[ "${walls[$i]}" == "$current" ]]; then
            idx=$(( (i - 1 + n) % n ))
            break
        fi
    done
    set_wallpaper "${walls[$idx]}"
}

menu_wallpaper() {
    mapfile -t walls < <(list_all_wallpapers)
    [[ "${#walls[@]}" -gt 0 ]] || die "No wallpapers found."

    local choice label w current
    current="$(get_state wallpaper "")"
    choice="$(
        for w in "${walls[@]}"; do
            label="${w##*/}"
            label="${label%.*}"
            label="${label#anime-}"
            label="${label//[-_]/ }"
            label="${label^}"
            [[ "$w" == "$current" ]] && label="✓  $label"
            printf '%s\0icon\x1f%s\n' "$label" "$w"
        done | rofi -dmenu -i -no-custom -format i -show-icons -p "Wallpapers" \
            -theme "$XDG_CONFIG_HOME/rofi/wallpaper.rasi"
    )" || exit 0
    [[ "$choice" =~ ^[0-9]+$ ]] && ((choice < ${#walls[@]})) || exit 0
    set_wallpaper "${walls[choice]}"
}

# Dynamic Liquid Glass Theme Generation from Current Wallpaper (powered by Rust matugen)
dynamic_theme_from_wallpaper() {
    local img="${1:-$(get_state "wallpaper" "")}"
    [[ -f "$img" ]] || die "No active wallpaper found. Set a wallpaper first."
    command -v matugen >/dev/null 2>&1 || die "matugen is not installed. Run: sudo pacman -S matugen"
    command -v jq >/dev/null 2>&1 || die "jq is not installed. Run: sudo pacman -S jq"

    local json
    json="$(matugen image "$img" --source-color-index 0 --json hex --mode dark 2>/dev/null)" || die "matugen failed to extract palette from $img"

    local primary secondary bg fg surface outline err
    # Support matugen v2 & v3 JSON schemas with safe Liquid Glass fallbacks
    primary="$(jq -r '.colors.dark.primary // .colors.primary.dark.color // .colors.primary.dark // "#7dd3fc"' <<< "$json")"
    secondary="$(jq -r '.colors.dark.tertiary // .colors.tertiary.dark.color // .colors.tertiary.dark // "#a78bfa"' <<< "$json")"
    bg="$(jq -r '.colors.dark.surface // .colors.surface.dark.color // .colors.surface.dark // "#0e1525"' <<< "$json")"
    fg="$(jq -r '.colors.dark.on_surface // .colors.on_surface.dark.color // .colors.on_surface.dark // "#f8fafc"' <<< "$json")"
    surface="$(jq -r '.colors.dark.surface_container // .colors.surface_container.dark.color // .colors.surface_container.dark // "#1e293b"' <<< "$json")"
    outline="$(jq -r '.colors.dark.outline // .colors.outline.dark.color // .colors.outline.dark // "#64748b"' <<< "$json")"
    err="$(jq -r '.colors.dark.error // .colors.error.dark.color // .colors.error.dark // "#fb7185"' <<< "$json")"

    # Normalize & validate 6-char hex values before RGB conversion
    local p_hex="${primary#\#}"
    local s_hex="${secondary#\#}"
    local bg_hex="${bg#\#}"
    local fg_hex="${fg#\#}"
    [[ "$p_hex"  =~ ^[0-9a-fA-F]{6}$ ]] || { p_hex="7dd3fc"; primary="#7dd3fc"; }
    [[ "$s_hex"  =~ ^[0-9a-fA-F]{6}$ ]] || { s_hex="a78bfa"; secondary="#a78bfa"; }
    [[ "$bg_hex" =~ ^[0-9a-fA-F]{6}$ ]] || { bg_hex="0e1525"; bg="#0e1525"; }
    [[ "$fg_hex" =~ ^[0-9a-fA-F]{6}$ ]] || { fg_hex="f8fafc"; fg="#f8fafc"; }

    # Convert hex bg to r, g, b for frosted glass rgba()
    local r=$((16#${bg_hex:0:2}))
    local g=$((16#${bg_hex:2:2}))
    local b=$((16#${bg_hex:4:2}))
    local pr=$((16#${p_hex:0:2}))
    local pg=$((16#${p_hex:2:2}))
    local pb=$((16#${p_hex:4:2}))

    local out_dir="$VITRUM_CONFIG_DIR/themes/dynamic-glass"
    mkdir -p "$out_dir"
    cat > "$out_dir/theme.conf" <<EOF
# Dynamic Liquid Glass
THEME_DISPLAY_NAME=$(printf '%q' "Dynamic Glass ($(basename "$img"))")
THEME_DESCRIPTION="Matugen dynamic Liquid Glass palette extracted from active wallpaper"
THEME_WALLPAPER=$(printf '%q' "$img")

GTK_COLOR_SCHEME="prefer-dark"
GTK_THEME_NAME="adw-gtk3-dark"
ICON_THEME_NAME="Papirus-Dark"

HYPR_BORDER_SIZE="2"
HYPR_ROUNDING="16"
HYPR_ROUNDING_POWER="2.4"
HYPR_ACTIVE_OPACITY="0.98"
HYPR_INACTIVE_OPACITY="0.94"
HYPR_ACTIVE_BORDER="rgba(${p_hex}ee) rgba(${s_hex}ee) 45deg"
HYPR_INACTIVE_BORDER="rgba(ffffff24)"
HYPR_SHADOW_ENABLED="true"
HYPR_SHADOW_RANGE="24"
HYPR_SHADOW_POWER="3"
HYPR_SHADOW_COLOR="rgba(00000088)"
HYPR_SHADOW_INACTIVE="rgba(00000044)"
HYPR_BLUR_SIZE="6"
HYPR_BLUR_PASSES="2"
HYPR_BLUR_NOISE="0.015"
HYPR_BLUR_CONTRAST="0.98"
HYPR_BLUR_BRIGHTNESS="1.03"
HYPR_BLUR_VIBRANCY="0.24"
HYPR_BLUR_VIBRANCY_DARKNESS="0.08"

GLASS_BG="rgba(${r}, ${g}, ${b}, 0.81)"
GLASS_SURFACE="rgba(255, 255, 255, 0.08)"
GLASS_SURFACE_HOVER="rgba(${pr}, ${pg}, ${pb}, 0.18)"
GLASS_BORDER="rgba(${pr}, ${pg}, ${pb}, 0.28)"
GLASS_SPECULAR="rgba(255, 255, 255, 0.38)"
GLASS_SHADOW="rgba(0, 0, 0, 0.54)"

ACCENT_PRIMARY="${primary}"
ACCENT_SECONDARY="${secondary}"
ACCENT_SOFT="rgba(${pr}, ${pg}, ${pb}, 0.22)"
ACCENT_TEXT="#0b1120"

TEXT_PRIMARY="${fg}"
TEXT_MUTED="#cbd5e1"
TEXT_SUBTLE="${outline}"

STATUS_GOOD="#6ee7b7"
STATUS_WARN="#fcd34d"
STATUS_CRIT="${err}"

MAKO_BG="#${bg_hex}d8"
MAKO_FG="#${fg_hex}ff"
MAKO_BORDER="#${p_hex}99"
MAKO_PROGRESS="#${p_hex}55"
MAKO_CRIT_BORDER="#${err#\#}cc"

LOCK_BG="rgba(${r}, ${g}, ${b}, 0.76)"
LOCK_CARD="rgba(255, 255, 255, 0.08)"
LOCK_BORDER="rgba(${pr}, ${pg}, ${pb}, 0.50)"
LOCK_TEXT="rgba(248, 250, 252, 0.96)"
LOCK_MUTED="rgba(203, 213, 225, 0.78)"
LOCK_ACCENT="rgba(${pr}, ${pg}, ${pb}, 0.95)"
LOCK_FAIL="rgba(251, 113, 133, 0.95)"

FOOT_ALPHA="0.80"
FOOT_BG="${bg_hex}"
FOOT_FG="${fg_hex}"
FOOT_CURSOR_BG="${p_hex}"
FOOT_CURSOR_FG="${bg_hex}"
FOOT_C0="${surface#\#}"
FOOT_C1="${err#\#}"
FOOT_C2="6ee7b7"
FOOT_C3="fcd34d"
FOOT_C4="${p_hex}"
FOOT_C5="${s_hex}"
FOOT_C6="67e8f9"
FOOT_C7="e2e8f0"
FOOT_C8="475569"
FOOT_C9="fda4af"
FOOT_C10="a7f3d0"
FOOT_C11="fde68a"
FOOT_C12="${p_hex}"
FOOT_C13="${s_hex}"
FOOT_C14="a5f3fc"
FOOT_C15="ffffff"
EOF

    set_state dynamic_wallpaper "$img"
    apply_theme "dynamic-glass" 0 1
}

case "${1:-menu}" in
    set)     shift; set_wallpaper "$@" ;;
    restore) restore_wallpaper ;;
    next)    next_wallpaper ;;
    prev)    prev_wallpaper ;;
    menu)    menu_wallpaper ;;
    dynamic) shift; dynamic_theme_from_wallpaper "$@" ;;
    list)    list_all_wallpapers ;;
    *)       die "Usage: wallpaper.sh [set <path>|restore|next|prev|menu|dynamic [path]|list]" ;;
esac
