#!/usr/bin/env bash
# Install only the stock Thunar terminal action. Preserve custom commands and IDs.
set -euo pipefail
dir="${XDG_CONFIG_HOME:-$HOME/.config}/Thunar"
file="$dir/uca.xml"
source_file="$file"
if [[ ! -f "$file" ]]; then
    source_file=/etc/xdg/Thunar/uca.xml
    [[ -f "$source_file" ]] || exit 0
fi
stock='<command>exo-open --working-directory %f --launch TerminalEmulator</command>'
grep -Fq "$stock" "$source_file" || exit 0
# Thunar supplies the selected path as an argument, never as shell code.
# Detach the client so an interactive shell exiting nonzero cannot launch Foot twice.
mkdir -p "$dir"
tmp="$(mktemp "$dir/.uca.XXXXXX")"
trap 'rm -f "$tmp"' EXIT
sed -f - "$source_file" > "$tmp" <<'SED'
s@<command>exo-open --working-directory %f --launch TerminalEmulator</command>@<command>sh -c 'footclient --no-wait -D "$1" || exec foot -D "$1"' vitrum %f</command>@
SED
if [[ -L "$file" ]]; then
    printf 'Thunar action file is symlinked. Leaving it unchanged.\n' >&2
    exit 0
fi
if [[ -f "$file" ]]; then
    backup="${XDG_STATE_HOME:-$HOME/.local/state}/vitrum/backups"
    mkdir -p "$backup"
    cp -p "$file" "$(mktemp "$backup/uca.xml.XXXXXX")"
fi
mv "$tmp" "$file"
