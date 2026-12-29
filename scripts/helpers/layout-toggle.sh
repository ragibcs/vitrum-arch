#!/usr/bin/env bash
# Vitrum — Live Tiling Layout Switcher (Dwindle <-> Master)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

current="$(hyprctl getoption general:layout -j 2>/dev/null | jq -r '.str // "dwindle"')"

if [[ "$current" == "dwindle" ]]; then
    hyprctl keyword general:layout master >/dev/null 2>&1 || true
    set_state "layout" "master"
    notify_user "Layout Switched" "Master-Stack layout active"
else
    hyprctl keyword general:layout dwindle >/dev/null 2>&1 || true
    set_state "layout" "dwindle"
    notify_user "Layout Switched" "Dwindle spiral layout active"
fi
