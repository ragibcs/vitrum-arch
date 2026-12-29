#!/usr/bin/env bash
# Vitrum — Atomic Liquid Glass Theme Engine
# Renders all UI templates from a single theme.conf using pure bash/awk (0ms Python overhead).
set -euo pipefail

THEME_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$THEME_LIB_DIR/common.sh"

# Render a template file replacing every {{KEY}} token with its shell variable value
render_template() {
    local tmpl="$1"
    local out="$2"
    mkdir -p "$(dirname "$out")"

    awk '
    {
        line = $0
        while (match(line, /\{\{[A-Z0-9_]+\}\}/)) {
            token = substr(line, RSTART + 2, RLENGTH - 4)
            val = ENVIRON[token]
            line = substr(line, 1, RSTART - 1) val substr(line, RSTART + RLENGTH)
        }
        print line
    }' "$tmpl" > "${out}.tmp"
    mv -f "${out}.tmp" "$out"
}

list_themes() {
    local repo_root
    repo_root="$(resolve_repo_root)"
    local dir
    for dir in "$repo_root/themes"/*; do
        [[ -f "$dir/theme.conf" ]] || continue
        basename "$dir"
    done
    if [[ -d "$VITRUM_CONFIG_DIR/themes" ]]; then
        for dir in "$VITRUM_CONFIG_DIR/themes"/*; do
            [[ -f "$dir/theme.conf" ]] || continue
            basename "$dir"
        done
    fi
}

find_theme_file() {
    local name="$1"
    local repo_root
    repo_root="$(resolve_repo_root)"
    if [[ -f "$VITRUM_CONFIG_DIR/themes/$name/theme.conf" ]]; then
        printf "%s" "$VITRUM_CONFIG_DIR/themes/$name/theme.conf"
    elif [[ -f "$repo_root/themes/$name/theme.conf" ]]; then
        printf "%s" "$repo_root/themes/$name/theme.conf"
    else
        return 1
    fi
}

apply_gtk_theme() {
    local color_scheme="${GTK_COLOR_SCHEME:-prefer-dark}"
    local gtk_theme="${GTK_THEME_NAME:-adw-gtk3-dark}"
    local icon_theme="${ICON_THEME_NAME:-Papirus-Dark}"

    mkdir -p "$XDG_CONFIG_HOME/gtk-3.0" "$XDG_CONFIG_HOME/gtk-4.0" \
             "$XDG_CONFIG_HOME/qt5ct" "$XDG_CONFIG_HOME/qt6ct"

    local prefer_dark=1
    [[ "$color_scheme" == "prefer-light" ]] && prefer_dark=0

    cat > "$XDG_CONFIG_HOME/gtk-3.0/settings.ini" <<EOF
[Settings]
gtk-theme-name=$gtk_theme
gtk-icon-theme-name=$icon_theme
gtk-font-name=Inter Medium 11
gtk-application-prefer-dark-theme=$prefer_dark
gtk-cursor-theme-size=24
EOF

    cat > "$XDG_CONFIG_HOME/gtk-4.0/settings.ini" <<EOF
[Settings]
gtk-theme-name=$gtk_theme
gtk-icon-theme-name=$icon_theme
gtk-font-name=Inter Medium 11
gtk-application-prefer-dark-theme=$prefer_dark
EOF

    local qt_cfg
    for qt_cfg in "$XDG_CONFIG_HOME/qt5ct/qt5ct.conf" "$XDG_CONFIG_HOME/qt6ct/qt6ct.conf"; do
        cat > "$qt_cfg" <<EOF
[Appearance]
icon_theme=$icon_theme
standard_dialogs=default
style=Fusion

[Fonts]
fixed="JetBrainsMono Nerd Font,11,-1,5,500,0,0,0,0,0,Medium"
general="Inter,11,-1,5,500,0,0,0,0,0,Medium"
EOF
    done

    if command -v gsettings >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
        gsettings set org.gnome.desktop.interface color-scheme "$color_scheme" >/dev/null 2>&1 || true
        gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme" >/dev/null 2>&1 || true
        gsettings set org.gnome.desktop.interface icon-theme "$icon_theme" >/dev/null 2>&1 || true
        gsettings set org.gnome.desktop.interface font-name "Inter Medium 11" >/dev/null 2>&1 || true
    fi
}

# Convert Hyprlang color / gradient string (e.g. "rgba(a) rgba(b) 45deg") into a Hyprland 0.57 Lua expression
hypr_lua_color() {
    local spec="$1"
    local tokens=()
    read -ra tokens <<< "$spec"
    local colors=()
    local angle=""
    local tok
    for tok in "${tokens[@]}"; do
        if [[ "$tok" =~ ^(-?[0-9]+)deg$ ]]; then
            angle="${BASH_REMATCH[1]}"
        elif [[ -n "$tok" ]]; then
            colors+=("\"$tok\"")
        fi
    done

    if [[ "${#colors[@]}" -le 1 ]]; then
        printf "%s" "${colors[0]:-\"rgba(ffffff24)\"}"
    else
        local joined
        joined="$(IFS=', '; printf "%s" "${colors[*]}")"
        if [[ -n "$angle" ]]; then
            printf "{ colors = { %s }, angle = %s }" "$joined" "$angle"
        else
            printf "{ colors = { %s } }" "$joined"
        fi
    fi
}

apply_theme() {
    local theme_name="$1"
    local skip_reload="${2:-0}"
    local skip_wallpaper="${3:-0}"

    local repo_root theme_file
    repo_root="$(resolve_repo_root)"
    theme_file="$(find_theme_file "$theme_name")" || die "Theme not found: $theme_name"

    ensure_vitrum_dirs

    # Load and export all variables from theme.conf
    set -a
    # shellcheck disable=SC1090
    source "$theme_file"
    set +a

    # 1. Hyprland 0.57+ Lua Theme Snippet (decoration, blur, shadow, border gradients, glass alpha)
    mkdir -p "$XDG_CONFIG_HOME/hypr"
    local lua_active_border lua_inactive_border lua_shadow_color lua_shadow_inactive
    lua_active_border="$(hypr_lua_color "${HYPR_ACTIVE_BORDER}")"
    lua_inactive_border="$(hypr_lua_color "${HYPR_INACTIVE_BORDER}")"
    lua_shadow_color="$(hypr_lua_color "${HYPR_SHADOW_COLOR}")"
    lua_shadow_inactive="$(hypr_lua_color "${HYPR_SHADOW_INACTIVE}")"

    cat > "$XDG_CONFIG_HOME/hypr/theme.lua" <<EOF
-- Auto-generated by Vitrum Theme Engine — Theme: ${THEME_DISPLAY_NAME:-$theme_name}
-- Do not edit manually; add overrides to ~/.config/vitrum/user/hypr-user.lua

hl.config({
    general = {
        border_size = ${HYPR_BORDER_SIZE:-2},
        col = {
            active_border   = ${lua_active_border},
            inactive_border = ${lua_inactive_border},
        },
    },

    decoration = {
        rounding         = ${HYPR_ROUNDING:-16},
        rounding_power   = ${HYPR_ROUNDING_POWER:-2.4},
        active_opacity   = ${HYPR_ACTIVE_OPACITY:-0.96},
        inactive_opacity = ${HYPR_INACTIVE_OPACITY:-0.88},

        shadow = {
            enabled        = ${HYPR_SHADOW_ENABLED:-true},
            range          = ${HYPR_SHADOW_RANGE:-22},
            render_power   = ${HYPR_SHADOW_POWER:-3},
            color          = ${lua_shadow_color},
            color_inactive = ${lua_shadow_inactive},
        },

        blur = {
            enabled           = true,
            size              = ${HYPR_BLUR_SIZE:-6},
            passes            = ${HYPR_BLUR_PASSES:-2},
            new_optimizations = true,
            xray              = false,
            ignore_opacity    = true,
            noise             = ${HYPR_BLUR_NOISE:-0.015},
            contrast          = ${HYPR_BLUR_CONTRAST:-0.98},
            brightness        = ${HYPR_BLUR_BRIGHTNESS:-1.02},
            vibrancy          = ${HYPR_BLUR_VIBRANCY:-0.22},
            vibrancy_darkness = ${HYPR_BLUR_VIBRANCY_DARKNESS:-0.08},
            popups            = true,
        },
    },

    -- Liquid Glass Tabbed Window Groups (Super + G)
    group = {
        col = {
            border_active   = ${lua_active_border},
            border_inactive = ${lua_inactive_border},
        },

        groupbar = {
            enabled          = true,
            font_family      = "Inter SemiBold",
            font_size        = 11,
            height           = 24,
            gradients        = true,
            rounding         = 10,
            indicator_height = 0,
            gaps_in          = 4,
            gaps_out         = 4,
            text_color       = "0xff${FOOT_FG}",
            col = {
                active   = "0xcc${FOOT_CURSOR_BG}",
                inactive = "0x88${FOOT_BG}",
            },
        },
    },
})
EOF

    # 2. Render Waybar, Rofi, Foot, Mako, Hyprlock, Starship templates
    render_template "$repo_root/configs/waybar/style.css.tmpl"   "$XDG_CONFIG_HOME/waybar/style.css"
    # Keep menu text readable over bright wallpaper and overlapping windows.
    export MENU_BG="${GLASS_BG%,*}, 0.96)"
    render_template "$repo_root/configs/rofi/theme.rasi.tmpl"    "$XDG_CONFIG_HOME/rofi/theme.rasi"
    render_template "$repo_root/configs/foot/foot.ini.tmpl"      "$XDG_CONFIG_HOME/foot/foot.ini"
    render_template "$repo_root/configs/mako/config.tmpl"        "$XDG_CONFIG_HOME/mako/config"
    export LOCK_ART="$repo_root/assets/boot/twilight.png"
    render_template "$repo_root/configs/hypr/hyprlock.conf.tmpl" "$XDG_CONFIG_HOME/hypr/hyprlock.conf"
    render_template "$repo_root/configs/starship/starship.toml.tmpl" "$XDG_CONFIG_HOME/starship.toml"

    # Keep Rofi icon theme aligned with dark/light theme preference
    if [[ -f "$XDG_CONFIG_HOME/rofi/config.rasi" && -n "${ICON_THEME_NAME:-}" ]]; then
        sed -i "s/icon-theme: \"[^\"]*\"/icon-theme: \"${ICON_THEME_NAME}\"/" "$XDG_CONFIG_HOME/rofi/config.rasi" 2>/dev/null || true
    fi

    # 3. Apply GTK / Desktop dark/light preference
    apply_gtk_theme

    # 4. Persist active theme state
    set_state "theme" "$theme_name"

    # 5. Apply matching wallpaper unless skipped
    if [[ "$skip_wallpaper" -eq 0 && -n "${THEME_WALLPAPER:-}" ]]; then
        local wall_path=""
        if [[ -f "$VITRUM_WALLPAPER_DIR/${THEME_WALLPAPER}.png" ]]; then
            wall_path="$VITRUM_WALLPAPER_DIR/${THEME_WALLPAPER}.png"
        elif [[ -f "$VITRUM_WALLPAPER_DIR/${THEME_WALLPAPER}.jpg" ]]; then
            wall_path="$VITRUM_WALLPAPER_DIR/${THEME_WALLPAPER}.jpg"
        elif [[ -f "$THEME_WALLPAPER" ]]; then
            wall_path="$THEME_WALLPAPER"
        fi
        if [[ -n "$wall_path" && -x "$repo_root/scripts/helpers/wallpaper.sh" ]]; then
            "$repo_root/scripts/helpers/wallpaper.sh" set "$wall_path" --quiet || true
        fi
    fi

    # 6. Hot-reload active Wayland session components cleanly
    if [[ "$skip_reload" -eq 0 && -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
        hyprctl reload >/dev/null 2>&1 || true

        # Waybar already watches style.css. Avoid rebuilding modules and
        # accidentally revealing a hidden panel when only the palette changes.
        "$repo_root/scripts/helpers/perf-mode.sh" restore

        # Reload Mako notifications cleanly
        if command -v makoctl >/dev/null 2>&1 && pgrep -x mako >/dev/null 2>&1; then
            makoctl reload >/dev/null 2>&1 || true
        fi

        notify_user "Theme Applied" "${THEME_DISPLAY_NAME:-$theme_name}"
    fi

    log_ok "Applied theme: ${THEME_DISPLAY_NAME:-$theme_name}"
}
