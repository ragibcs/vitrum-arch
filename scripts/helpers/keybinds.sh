#!/usr/bin/env bash
# Vitrum OS — Interactive Category-Badged Keybindings Cheatsheet (Super+/ or Super+Ctrl+K)
# Parses core + user binds live; selecting an exec shortcut RUNS it immediately!
set -euo pipefail

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
files=(
    "$XDG_CONFIG_HOME/hypr/core/keybinds.conf"
    "$XDG_CONFIG_HOME/vitrum/user/binds-user.conf"
)

declare -A CMD_MAP
entries=""

for f in "${files[@]}"; do
    [[ -f "$f" ]] || continue
    while IFS= read -r line; do
        [[ "$line" == *"# desc:"* ]] || continue
        [[ "$line" =~ ^[[:space:]]*# ]] && continue
        desc="${line#*# desc:}"
        desc="$(printf "%s" "$desc" | sed 's/^[[:space:]]*//')"
        lhs="${line%%# desc:*}"
        lhs="${lhs#*=}"
        IFS=',' read -r mods key dispatcher arg <<< "$lhs"
        mods="$(printf "%s" "$mods" | sed 's/\$mainMod/Super/g; s/^[[:space:]]*//; s/[[:space:]]*$//; s/[[:space:]]\+/ + /g')"
        key="$(printf "%s" "$key" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
        dispatcher="$(printf "%s" "$dispatcher" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
        arg="$(printf "%s" "$arg" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
        combo="${mods:+${mods} + }${key}"
        row="$(printf "%-28s  │  %s" "$combo" "$desc")"
        entries+="${row}"$'\n'
        if [[ "$dispatcher" == "exec" && -n "$arg" ]]; then
            expanded="${arg//\$scripts/$HOME/.local/share/vitrum/repo/scripts}"
            expanded="${expanded//\$termFallback/foot}"
            expanded="${expanded//\$term/footclient}"
            expanded="${expanded//\$files/thunar}"
            expanded="${expanded//\$browser/xdg-open https://}"
            CMD_MAP["$row"]="$expanded"
        fi
    done < "$f"
done

choice="$(printf "%s" "$entries" | rofi -dmenu -i -p "󰌌 Keybinds" \
    -mesg "Filter by name or [Apps] [Glass UI] [Window] [Workspaces] [Capture] · Press Enter to run" \
    -theme-str 'window { width: 820px; } listview { lines: 15; }')" || exit 0

[[ -n "$choice" ]] || exit 0
if [[ -n "${CMD_MAP[$choice]:-}" ]]; then
    nohup bash -c "${CMD_MAP[$choice]}" >/dev/null 2>&1 &
fi
