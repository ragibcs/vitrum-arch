#!/usr/bin/env bash
# Vitrum OS — Ultra-Fast Interactive Keybindings Cheatsheet (Super+/ or Super+Ctrl+K)
# Parses Hyprland 0.57+ Lua keybinds (`desc = "[Category] ..."` & `-- bind-doc:`) + press Enter to run!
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
    "$XDG_CONFIG_HOME/hypr/core/keybinds.lua"
    "$VITRUM_USER_DIR/binds-user.lua"
)

declare -A CMD_MAP
entries=""

for f in "${files[@]}"; do
    [[ -f "$f" ]] || continue
    while IFS= read -r line; do
        # 1. Explicit documentation lines (e.g. workspace loops)
        if [[ "$line" =~ ^[[:space:]]*--[[:space:]]*bind-doc:[[:space:]]*([^|]+)\|(.+)$ ]]; then
            combo="$(trim "${BASH_REMATCH[1]}")"
            desc="$(trim "${BASH_REMATCH[2]}")"
            printf -v row "%-28s  │  %s" "$combo" "$desc"
            entries+="${row}"$'\n'
            continue
        fi

        # 2. Standard hl.bind(...) lines with desc = "..."
        [[ "$line" == *"hl.bind("* && "$line" == *'desc = "'* ]] || continue
        [[ "$line" =~ ^[[:space:]]*-- ]] && continue

        # Extract desc = "..."
        desc="${line#*desc = \"}"
        desc="${desc%%\"*}"

        # Extract key combo expression (first argument of hl.bind)
        after_bind="${line#*hl.bind(}"
        combo_raw="${after_bind%%,*}"
        combo="${combo_raw//mainMod .. \"/Super}"
        combo="${combo//\"/}"
        combo="${combo//SUPER/Super}"
        combo="${combo//SHIFT/Shift}"
        combo="${combo//CTRL/Ctrl}"
        combo="${combo//ALT/Alt}"
        combo="$(trim "$combo")"

        printf -v row "%-28s  │  %s" "$combo" "$desc"
        entries+="${row}"$'\n'

        # Extract executable command if bound to hl.dsp.exec_cmd(...)
        if [[ "$line" == *"hl.dsp.exec_cmd("* ]]; then
            cmd_expr="${line#*hl.dsp.exec_cmd(}"
            cmd_expr="${cmd_expr%%),*}"
            cmd_expr="${cmd_expr%%)*}"
            cmd_expr="${cmd_expr//scripts .. \"/$HOME/.local/share/vitrum/repo/scripts}"
            cmd_expr="${cmd_expr//termFallback .. \"/foot}"
            cmd_expr="${cmd_expr//term .. \"/footclient --no-wait}"
            cmd_expr="${cmd_expr//\" .. termFallback/foot}"
            cmd_expr="${cmd_expr//\" .. /}"
            cmd_expr="${cmd_expr// .. \"/}"
            cmd_expr="${cmd_expr//\\\"/\"}"
            if [[ "$cmd_expr" == "files" ]]; then
                cmd_expr="thunar"
            elif [[ "$cmd_expr" == "browser" ]]; then
                cmd_expr="$HOME/.local/share/vitrum/repo/scripts/helpers/launch-browser.sh"
            fi
            cmd_expr="${cmd_expr#\"}"
            cmd_expr="${cmd_expr%\"}"
            cmd_expr="$(trim "$cmd_expr")"
            [[ -n "$cmd_expr" ]] && CMD_MAP["$row"]="$cmd_expr"
        fi
    done < "$f"
done

if [[ "${1:-}" == "--list" ]]; then
    printf "%s" "$entries"
    exit 0
fi

choice="$(printf "%s" "$entries" | rofi -dmenu -i -no-show-icons -p "󰌌 Keybinds" \
    -mesg "Search by shortcut or action" \
    -theme-str 'window { width: 820px; } listview { lines: 11; scrollbar: true; }')" || exit 0

[[ -n "$choice" ]] || exit 0
if [[ -n "${CMD_MAP[$choice]:-}" ]]; then
    spawn_detached bash -c "${CMD_MAP[$choice]}"
fi
