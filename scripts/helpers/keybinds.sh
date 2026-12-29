#!/usr/bin/env bash
# Vitrum — Live Searchable Keybindings Cheatsheet (parses core + user binds)
set -euo pipefail

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
files=(
    "$XDG_CONFIG_HOME/hypr/core/keybinds.conf"
    "$XDG_CONFIG_HOME/vitrum/user/binds-user.conf"
)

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
        IFS=',' read -r mods key _ <<< "$lhs"
        mods="$(printf "%s" "$mods" | sed 's/\$mainMod/Super/g; s/^[[:space:]]*//; s/[[:space:]]*$//; s/[[:space:]]\+/ + /g')"
        key="$(printf "%s" "$key" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
        combo="${mods:+${mods} + }${key}"
        entries+="$(printf "%-28s  │  %s\n" "$combo" "$desc")"$'\n'
    done < "$f"
done

printf "%s" "$entries" | rofi -dmenu -i -p "󰌌 Keybinds" \
    -mesg "Vitrum Shortcuts (Core + ~/.config/vitrum/user/binds-user.conf)" \
    -theme-str 'window { width: 740px; } listview { lines: 14; }' >/dev/null || true
