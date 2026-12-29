#!/usr/bin/env bash
# Vitrum OS — Ultra-Fast Interactive Keybindings Cheatsheet (Super+/ or Super+Ctrl+K)
# Pure Bash parsing (0 per-line sed forks — opens in <10ms!) + press Enter to run!
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

trim() {
    local s="$1"
    s="${s#"${s%%[![:space:]]*}"}"
    s="${s%"${s##*[![:space:]]}"}"
    printf "%s" "$s"
}

files=(
    "$XDG_CONFIG_HOME/hypr/core/keybinds.conf"
    "$VITRUM_USER_DIR/binds-user.conf"
)

declare -A CMD_MAP
entries=""

for f in "${files[@]}"; do
    [[ -f "$f" ]] || continue
    while IFS= read -r line; do
        [[ "$line" == *"# desc:"* ]] || continue
        [[ "$line" =~ ^[[:space:]]*# ]] && continue

        desc="$(trim "${line#*# desc:}")"
        lhs="${line%%# desc:*}"
        lhs="${lhs#*=}"

        IFS=',' read -r mods key dispatcher arg <<< "$lhs"
        mods="$(trim "${mods//\$mainMod/Super}")"
        # Collapse spaces between modifiers into " + "
        if [[ -n "$mods" ]]; then
            read -ra mod_arr <<< "$mods"
            mods="$(IFS=' '; printf '%s' "${mod_arr[*]}")"
            mods="${mods// / + }"
        fi
        key="$(trim "$key")"
        dispatcher="$(trim "$dispatcher")"
        arg="$(trim "$arg")"

        combo="${mods:+${mods} + }${key}"
        printf -v row "%-28s  │  %s" "$combo" "$desc"
        entries+="${row}"$'\n'

        if [[ "$dispatcher" == "exec" && -n "$arg" ]]; then
            expanded="${arg//\$scripts/$HOME/.local/share/vitrum/repo/scripts}"
            expanded="${expanded//\$browser/$HOME/.local/share/vitrum/repo/scripts/helpers/launch-browser.sh}"
            expanded="${expanded//\$termFallback/foot}"
            expanded="${expanded//\$term/footclient}"
            expanded="${expanded//\$files/thunar}"
            CMD_MAP["$row"]="$expanded"
        fi
    done < "$f"
done

choice="$(printf "%s" "$entries" | rofi -dmenu -i -p "󰌌 Keybinds" \
    -mesg "Filter by name or [Apps] [Glass UI] [Window] [Workspaces] [Capture] · Press Enter to run" \
    -theme-str 'window { width: 820px; } listview { lines: 15; }')" || exit 0

[[ -n "$choice" ]] || exit 0
if [[ -n "${CMD_MAP[$choice]:-}" ]]; then
    spawn_detached bash -c "${CMD_MAP[$choice]}"
fi
