#!/usr/bin/env bash
# Vitrum — Automated Repository & Theme Verification Suite
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
FAIL=0

ok()   { printf "  \033[32m✓\033[0m %s\n" "$*"; PASS=$((PASS + 1)); }
fail() { printf "  \033[31m✗\033[0m %s\n" "$*" >&2; FAIL=$((FAIL + 1)); }

echo "==> 1. Checking Bash syntax for all scripts..."
while IFS= read -r script; do
    if bash -n "$script"; then
        ok "Syntax valid: ${script#"$REPO_ROOT"/}"
    else
        fail "Syntax error: ${script#"$REPO_ROOT"/}"
    fi
done < <(find "$REPO_ROOT" -type f \( -name '*.sh' -o -path '*/scripts/vitrum' \) | sort)

echo "==> 2. Checking JSONC config files..."
for jf in "$REPO_ROOT/configs/waybar/config.jsonc" "$REPO_ROOT/configs/fastfetch/config.jsonc"; do
    if python3 -c "import json, sys; json.load(open(sys.argv[1]))" "$jf" 2>/dev/null; then
        ok "Valid JSON: ${jf#"$REPO_ROOT"/}"
    else
        fail "Invalid JSON: ${jf#"$REPO_ROOT"/}"
    fi
done

echo "==> 3. Checking SVG wallpapers & Fontconfig XML validity..."
for svg in "$REPO_ROOT/assets/wallpapers"/*.svg; do
    if python3 -c "import xml.etree.ElementTree as ET, sys; ET.parse(sys.argv[1])" "$svg" 2>/dev/null; then
        ok "Valid SVG: $(basename "$svg")"
    else
        fail "Invalid SVG: $(basename "$svg")"
    fi
done
if python3 -c "import xml.etree.ElementTree as ET, sys; ET.parse(sys.argv[1])" "$REPO_ROOT/configs/fontconfig/fonts.conf" 2>/dev/null; then
    ok "Valid XML: configs/fontconfig/fonts.conf"
else
    fail "Invalid XML: configs/fontconfig/fonts.conf"
fi

echo "==> 4. Smoke-testing atomic theme rendering for ALL themes in isolated sandbox..."
SANDBOX="$(mktemp -d)"
trap 'rm -rf "$SANDBOX"' EXIT

export HOME="$SANDBOX/home"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"
export VITRUM_SOURCE_ROOT="$REPO_ROOT"
mkdir -p "$HOME"

# Deploy core configs into sandbox
"$REPO_ROOT/scripts/vitrum" deploy-core >/dev/null

# Verify user override files were seeded
for uf in monitors.conf hypr-user.conf binds-user.conf autostart-user.conf waybar-user.css; do
    if [[ -f "$XDG_CONFIG_HOME/vitrum/user/$uf" ]]; then
        ok "Seeded user override: $uf"
    else
        fail "Missing user override: $uf"
    fi
done

# Mark a custom user line and ensure `deploy-core` preserves it (simulating update!)
echo "# user-custom-sentinel" >> "$XDG_CONFIG_HOME/vitrum/user/hypr-user.conf"
"$REPO_ROOT/scripts/vitrum" deploy-core >/dev/null
if grep -q "# user-custom-sentinel" "$XDG_CONFIG_HOME/vitrum/user/hypr-user.conf"; then
    ok "User overrides preserved across core sync/update"
else
    fail "User override was overwritten!"
fi

# Render every theme and check zero unresolved {{PLACEHOLDER}} tokens remain
for theme_dir in "$REPO_ROOT/themes"/*; do
    [[ -f "$theme_dir/theme.conf" ]] || continue
    tname="$(basename "$theme_dir")"
    (
        # shellcheck source=../scripts/lib/theme-engine.sh
        source "$REPO_ROOT/scripts/lib/theme-engine.sh"
        apply_theme "$tname" 1 1 >/dev/null
    )
    rendered=(
        "$XDG_CONFIG_HOME/hypr/theme.conf"
        "$XDG_CONFIG_HOME/waybar/style.css"
        "$XDG_CONFIG_HOME/rofi/theme.rasi"
        "$XDG_CONFIG_HOME/foot/foot.ini"
        "$XDG_CONFIG_HOME/mako/config"
        "$XDG_CONFIG_HOME/hypr/hyprlock.conf"
        "$XDG_CONFIG_HOME/starship.toml"
    )
    unresolved=0
    for rf in "${rendered[@]}"; do
        if [[ ! -s "$rf" ]] || grep -q '{{[A-Z0-9_]*}}' "$rf"; then
            unresolved=1
            fail "Theme '$tname' has missing or unresolved tokens in $(basename "$rf")"
        fi
    done
    if [[ "$unresolved" -eq 0 ]]; then
        ok "Rendered theme cleanly: $tname (all 7 configs verified)"
    fi
done

echo "==> 5. Testing install.sh --dry-run & input validation..."
if "$REPO_ROOT/install.sh" --dry-run --yes >/dev/null; then
    ok "install.sh --dry-run completed cleanly"
else
    fail "install.sh --dry-run failed"
fi
if ! "$REPO_ROOT/install.sh" --dry-run --perf invalid-tier >/dev/null 2>&1; then
    ok "install.sh rejects invalid --perf tier early"
else
    fail "install.sh accepted invalid --perf tier"
fi

# Verify Rofi icon-theme syncs with light/dark themes
(
    # shellcheck source=../scripts/lib/theme-engine.sh
    source "$REPO_ROOT/scripts/lib/theme-engine.sh"
    apply_theme "liquid-glass-light" 1 1 >/dev/null
)
if grep -q 'icon-theme: "Papirus-Light"' "$XDG_CONFIG_HOME/rofi/config.rasi"; then
    ok "Rofi icon-theme syncs with Light/Dark theme switch"
else
    fail "Rofi icon-theme did not update for liquid-glass-light"
fi

# Verify backup rotation keeps at most 5 snapshots
for i in 1 2 3 4 5 6 7; do
    mkdir -p "$XDG_STATE_HOME/vitrum/backups/20260101-00000${i}"
done
"$REPO_ROOT/scripts/vitrum" backup >/dev/null
bcount="$(find "$XDG_STATE_HOME/vitrum/backups" -mindepth 1 -maxdepth 1 -type d | wc -l)"
if [[ "$bcount" -le 5 ]]; then
    ok "Backup rotation bounded to $bcount snapshots (<=5)"
else
    fail "Backup rotation failed ($bcount snapshots present)"
fi

echo "==> 6. Testing vitrum CLI, 4-tier perf-mode, bar-style & nightlight..."
if "$REPO_ROOT/scripts/vitrum" theme list >/dev/null && "$REPO_ROOT/scripts/vitrum" version >/dev/null; then
    ok "vitrum CLI commands functional"
else
    fail "vitrum CLI command failed"
fi

for tier in ultra-glass glass balanced eco; do
    "$REPO_ROOT/scripts/helpers/perf-mode.sh" set "$tier" --quiet
    status_out="$("$REPO_ROOT/scripts/helpers/perf-mode.sh" status-json)"
    if python3 -c "import json, sys; d=json.loads(sys.argv[1]); assert d['class']=='$tier'" "$status_out" 2>/dev/null; then
        ok "Perf tier verified: $tier"
    else
        fail "Perf tier failed: $tier"
    fi
done

for bstyle in floating slim bottom; do
    "$REPO_ROOT/scripts/helpers/bar-style.sh" set "$bstyle" --quiet
    if python3 -c "import json, sys; json.load(open(sys.argv[1]))" "$XDG_CONFIG_HOME/waybar/config.jsonc" 2>/dev/null; then
        ok "Waybar layout valid JSON: $bstyle"
    else
        fail "Waybar layout broke JSON: $bstyle"
    fi
done

"$REPO_ROOT/scripts/helpers/nightlight.sh" off >/dev/null 2>&1 || true
if [[ "$("$REPO_ROOT/scripts/helpers/nightlight.sh" status | tr -d '\n')" == "off" ]]; then
    ok "Night Light state management verified"
else
    fail "Night Light state check failed"
fi

"$REPO_ROOT/scripts/helpers/caffeine.sh" on >/dev/null 2>&1
caf_on="$("$REPO_ROOT/scripts/helpers/caffeine.sh" status-json)"
"$REPO_ROOT/scripts/helpers/caffeine.sh" off >/dev/null 2>&1
caf_off="$("$REPO_ROOT/scripts/helpers/caffeine.sh" status-json)"
if python3 -c "import json, sys; a=json.loads(sys.argv[1]); b=json.loads(sys.argv[2]); assert a['class']=='active' and b['text']==''" "$caf_on" "$caf_off" 2>/dev/null; then
    ok "Caffeine state & zero-poll Waybar JSON verified"
else
    fail "Caffeine JSON verification failed"
fi

"$REPO_ROOT/scripts/helpers/zen-mode.sh" toggle >/dev/null 2>&1
zen_on="$("$REPO_ROOT/scripts/helpers/zen-mode.sh" status | tr -d '\n')"
"$REPO_ROOT/scripts/helpers/zen-mode.sh" toggle >/dev/null 2>&1
zen_off="$("$REPO_ROOT/scripts/helpers/zen-mode.sh" status | tr -d '\n')"
if [[ "$zen_on" == "on" && "$zen_off" == "off" ]]; then
    ok "Zen Focus Mode toggle cycle verified"
else
    fail "Zen Focus Mode toggle failed ($zen_on / $zen_off)"
fi

if [[ -f "$XDG_CONFIG_HOME/fontconfig/fonts.conf" && -f "$XDG_CONFIG_HOME/fastfetch/logo.txt" ]]; then
    ok "Retina fontconfig & Vitrum OS fastfetch emblem deployed"
else
    fail "Missing fontconfig or fastfetch logo deployment"
fi

rec_json="$("$REPO_ROOT/scripts/helpers/recorder.sh" status-json)"
if python3 -c "import json, sys; d=json.loads(sys.argv[1]); assert d['class']=='idle' and d['text']==''" "$rec_json" 2>/dev/null; then
    ok "Screen recorder idle Waybar JSON verified"
else
    fail "Screen recorder JSON check failed"
fi

echo "==> 7. Checking for duplicate/conflicting keybindings in keybinds.conf..."
if python3 - "$REPO_ROOT/configs/hypr/core/keybinds.conf" <<'PY'
import sys, re
path = sys.argv[1]
submap = "global"
seen = {}
dups = []
with open(path) as f:
    for lineno, raw in enumerate(f, 1):
        line = raw.split("#", 1)[0].strip()
        if not line:
            continue
        m_sub = re.match(r'^submap\s*=\s*(\S+)', line)
        if m_sub:
            submap = "global" if m_sub.group(1) == "reset" else m_sub.group(1)
            continue
        m_bind = re.match(r'^bind[a-z]*\s*=\s*(.*)', line)
        if not m_bind:
            continue
        parts = [p.strip() for p in m_bind.group(1).split(",")]
        if len(parts) < 2:
            continue
        mods = " ".join(sorted(parts[0].upper().split()))
        key = parts[1].lower()
        k = (submap, mods, key)
        if k in seen:
            dups.append((lineno, seen[k], k))
        else:
            seen[k] = lineno
if dups:
    for cur, prev, k in dups:
        print(f"Duplicate keybind {k} at line {cur} (first at line {prev})", file=sys.stderr)
    sys.exit(1)
PY
then
    ok "Zero keybinding conflicts across all submaps"
else
    fail "Duplicate/conflicting keybindings detected"
fi

echo ""
printf "Verification Summary: %d passed, %d failed\n" "$PASS" "$FAIL"
[[ "$FAIL" -eq 0 ]]
