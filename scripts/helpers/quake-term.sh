#!/usr/bin/env bash
# Vitrum — Drop-Down Quake Glass Terminal (Super + `)
# Uses Hyprland special:quake workspace: instant toggle, launches footclient only when needed!
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

if ! hyprctl clients -j 2>/dev/null | jq -e '.[] | select(.class == "vitrum-quake")' >/dev/null 2>&1; then
    spawn_detached sh -c 'footclient --no-wait --app-id=vitrum-quake || foot --app-id=vitrum-quake'
    sleep 0.15
fi

hyprctl dispatch 'hl.dsp.workspace.toggle_special("quake")' >/dev/null 2>&1 || true
