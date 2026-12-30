#!/usr/bin/env bash
# One-shot cleanup of indicators that must not survive a new login.
set -euo pipefail
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/vitrum"
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/vitrum"
mkdir -p "$state_dir"
printf 'off\n' > "$state_dir/zen_mode"
printf 'off\n' > "$state_dir/caffeine"
rm -f "$cache_dir/recorder.pid"
