#!/usr/bin/env bash
# Vitrum — Smart Code Editor Launcher (Super + C)
# Launches the best installed editor cleanly without bloat.
set -euo pipefail

for ed in code codium zeditor cursor subl; do
    if command -v "$ed" >/dev/null 2>&1; then
        exec "$ed" "$@"
    fi
done

# Fallback to ultra-fast terminal editor in Foot
for tui in nvim vim hx nano; do
    if command -v "$tui" >/dev/null 2>&1; then
        exec footclient -e "$tui" "$@"
    fi
done

exec footclient
