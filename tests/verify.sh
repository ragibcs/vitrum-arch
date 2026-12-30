#!/usr/bin/env bash
# Vitrum — Automated Repository, Theme & Live Binary Verification Suite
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

echo "==> 3. Checking boot artwork & Fontconfig XML validity..."
for svg in "$REPO_ROOT/assets/boot"/*.svg; do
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

unset WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE DISPLAY
export DBUS_SESSION_BUS_ADDRESS=unix:path="$SANDBOX/no-bus"
mkdir "$SANDBOX/bin"
printf '#!/bin/sh\nexit 1\n' > "$SANDBOX/bin/pkill"
chmod +x "$SANDBOX/bin/pkill"
export PATH="$SANDBOX/bin:$PATH"
export HOME="$SANDBOX/home"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_RUNTIME_DIR="$SANDBOX/run"
export VITRUM_SOURCE_ROOT="$REPO_ROOT"
mkdir -p "$HOME" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"

# Deploy core configs into sandbox
"$REPO_ROOT/scripts/vitrum" deploy-core >/dev/null

# Exercise Thunar's stock action replacement with and without a Foot server.
mkdir -p "$XDG_CONFIG_HOME/Thunar"
cat > "$XDG_CONFIG_HOME/Thunar/uca.xml" <<'XML'
<actions>
<action><command>exo-open --working-directory %f --launch TerminalEmulator</command></action>
<action><command>my-own-terminal %f</command></action>
</actions>
XML
bash "$REPO_ROOT/scripts/helpers/thunar-terminal.sh"
bash "$REPO_ROOT/scripts/helpers/thunar-terminal.sh"
if python3 - "$XDG_CONFIG_HOME/Thunar/uca.xml" "$SANDBOX" <<'PY'
import os, pathlib, shlex, subprocess, sys, xml.etree.ElementTree as ET
commands = [n.text for n in ET.parse(sys.argv[1]).iter('command')]
assert len(commands) == 2 and commands[1] == 'my-own-terminal %f'
root = pathlib.Path(sys.argv[2])
folder = root / "A user's folder & বাংলা $(echo test)"
folder.mkdir()
for cmd in ('footclient', 'foot'):
    binary = root / 'bin' / cmd
    binary.write_text('''#!/bin/sh
if [ "$1" = --no-wait ]; then
    [ "$SERVER" = yes ] || exit 1
    shift
fi
[ "$1" = -D ] && [ "$#" = 2 ] && cd "$2" || exit 1
printf "%s:%s" "${0##*/}" "$PWD"
''')
    binary.chmod(0o755)
args = shlex.split(commands[0].replace('%f', shlex.quote(str(folder))))
for server, expected in [('yes','footclient'),('no','foot')]:
    result = subprocess.check_output(args, env=dict(os.environ, SERVER=server), text=True)
    assert result == f'{expected}:{folder}', result
for cmd in ('footclient','foot'):
    (root / 'bin' / cmd).unlink()
PY
then
    ok "Thunar opens exact path with server and standalone Foot, preserving other actions"
else
    fail "Thunar terminal routing"
fi

# Verify user override files were seeded
for uf in monitors.lua hypr-user.lua binds-user.lua autostart-user.lua waybar-user.css; do
    if [[ -f "$XDG_CONFIG_HOME/vitrum/user/$uf" ]]; then
        ok "Seeded user override: $uf"
    else
        fail "Missing user override: $uf"
    fi
done

# Mark a custom user line and ensure `deploy-core` preserves it (simulating update!)
echo "-- user-custom-sentinel" >> "$XDG_CONFIG_HOME/vitrum/user/hypr-user.lua"
"$REPO_ROOT/scripts/vitrum" deploy-core >/dev/null
if grep -q -- "-- user-custom-sentinel" "$XDG_CONFIG_HOME/vitrum/user/hypr-user.lua"; then
    ok "User overrides preserved across core sync/update"
else
    fail "User override was overwritten!"
fi
if [[ -L "$XDG_CONFIG_HOME/systemd/user/graphical-session.target.wants/waybar.service" ]] &&
    ! grep -q 'exec waybar' "$XDG_CONFIG_HOME/hypr/core/autostart.lua"; then
    ok "Waybar starts from the supervised graphical-session service only"
else
    fail "Waybar session service integration"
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
        "$XDG_CONFIG_HOME/hypr/theme.lua"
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

echo "==> 5. Validating rendered configs against installed system binaries..."
if command -v Hyprland >/dev/null 2>&1; then
    hypr_out="$(Hyprland --verify-config 2>&1 || true)"
    if grep -q "config ok" <<< "$hypr_out"; then
        ok "Hyprland --verify-config passed (config ok)"
    else
        fail "Hyprland --verify-config failed: $(tail -n 5 <<< "$hypr_out")"
    fi
fi

if command -v foot >/dev/null 2>&1; then
    if foot --check-config --config="$XDG_CONFIG_HOME/foot/foot.ini" >/dev/null 2>&1; then
        ok "foot --check-config passed"
    else
        fail "foot --check-config failed"
    fi
fi

if command -v mako >/dev/null 2>&1; then
    mako_out="$(mako -c "$XDG_CONFIG_HOME/mako/config" 2>&1 || true)"
    if ! grep -q "Failed to parse" <<< "$mako_out"; then
        ok "mako config parsed cleanly"
    else
        fail "mako config parse failed: $mako_out"
    fi
fi

if command -v rofi >/dev/null 2>&1; then
    for rfile in theme.rasi launcher.rasi theme-picker.rasi wallpaper.rasi powermenu.rasi; do
        if rofi -dump-theme -config "$XDG_CONFIG_HOME/rofi/config.rasi" -theme "$XDG_CONFIG_HOME/rofi/$rfile" >/dev/null 2>&1; then
            ok "rofi theme valid: $rfile"
        else
            fail "rofi theme invalid: $rfile"
        fi
    done
fi

echo "==> 6. Testing install.sh --dry-run, GPU detection & input validation..."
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

# Verify detect_gpu does NOT misclassify 'Intel Corporation' as AMD ('ati' substring)
gpu_intel_check="$(
    # shellcheck source=../scripts/lib/common.sh
    source "$REPO_ROOT/scripts/lib/common.sh"
    lspci() { echo "00:02.0 VGA compatible controller [0300]: Intel Corporation Iris Xe Graphics [8086:9a49]"; }
    detect_gpu
)"
if [[ "$gpu_intel_check" == "intel" ]]; then
    ok "detect_gpu accurately identifies Intel Corporation GPUs"
else
    fail "detect_gpu misclassified Intel GPU as '$gpu_intel_check'"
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

echo "==> 7. Testing vitrum CLI, keybinds parser, 4-tier perf-mode, bar-style & nightlight..."
if "$REPO_ROOT/scripts/vitrum" theme list >/dev/null && "$REPO_ROOT/scripts/vitrum" version >/dev/null; then
    ok "vitrum CLI commands functional"
else
    fail "vitrum CLI command failed"
fi

kb_count="$("$REPO_ROOT/scripts/helpers/keybinds.sh" --list | wc -l)"
if [[ "$kb_count" -ge 45 ]]; then
    ok "keybinds.sh parsed $kb_count Lua shortcuts cleanly"
else
    fail "keybinds.sh parsed too few shortcuts ($kb_count)"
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

manifest="$REPO_ROOT/assets/wallpapers/collection.tsv"
while read -r name; do
    touch "$XDG_DATA_HOME/vitrum/wallpapers/$name.jpg"
done < <(cut -f1 "$manifest")
for theme in "$REPO_ROOT"/themes/*/theme.conf; do
    name="$(basename "$(dirname "$theme")")"
    photo="$(grep '^THEME_WALLPAPER=' "$theme" | cut -d'"' -f2)"
    if "$REPO_ROOT/scripts/vitrum" theme "$name" >/dev/null &&
        grep -Fxq "$XDG_DATA_HOME/vitrum/wallpapers/$photo.jpg" "$XDG_STATE_HOME/vitrum/wallpaper"; then
        ok "Theme selected matching wallpaper: $name"
    else
        fail "Wallpaper missing: $photo"
    fi
done

for bstyle in floating slim bottom; do
    "$REPO_ROOT/scripts/helpers/bar-style.sh" set "$bstyle" --quiet
    if jq -e --arg style "$bstyle" 'type == "object" and
        .position == (if $style == "bottom" then "bottom" else "top" end) and
        (."modules-right" | contains(["cpu","memory"]))' "$XDG_CONFIG_HOME/waybar/config.jsonc" >/dev/null; then
        ok "Single Waybar with CPU and RAM: $bstyle"
    else
        fail "Invalid panel layout: $bstyle"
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

echo "==> 8. Checking for duplicate/conflicting keybindings in keybinds.lua..."
if python3 - "$REPO_ROOT/configs/hypr/core/keybinds.lua" <<'PY'
import sys, re
path = sys.argv[1]
submap = "global"
seen = {}
dups = []
with open(path) as f:
    for lineno, raw in enumerate(f, 1):
        line = raw.split("--", 1)[0].strip()
        if not line:
            continue
        m_sub = re.match(r'^hl\.define_submap\(\s*"([^"]+)"', line)
        if m_sub:
            submap = m_sub.group(1)
            continue
        if submap != "global" and line == "end)":
            submap = "global"
            continue
        m_bind = re.match(r'^hl\.bind\(\s*([^,]+),', line)
        if not m_bind:
            continue
        expr = m_bind.group(1).strip()
        if ".." in expr and "key" in expr:
            # Workspace loop 1..10
            expanded = expr.replace('mainMod .. "', 'SUPER').replace('"', '').replace(' .. key', '')
            for i in range(10):
                parts = [p.strip().upper() for p in f"{expanded}{i}".split("+") if p.strip()]
                mods = " ".join(sorted(parts[:-1]))
                k = (submap, mods, parts[-1].lower())
                if k in seen:
                    dups.append((lineno, seen[k], k))
                else:
                    seen[k] = lineno
            continue
        normalized = expr.replace('mainMod .. "', 'SUPER').replace('"', '')
        parts = [p.strip().upper() for p in normalized.split("+") if p.strip()]
        if not parts:
            continue
        mods = " ".join(sorted(parts[:-1]))
        key = parts[-1].lower()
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

echo "==> 9. Checking startup behavior..."
cat > "$SANDBOX/bin/awww" <<'MOCK'
#!/usr/bin/env bash
case "$1" in
    query)
        if [[ ! -e "$HOME/ready" ]]; then touch "$HOME/ready"; exit 1; fi ;;
    img) printf '%s\n' "$*" > "$HOME/wallpaper-call" ;;
esac
MOCK
chmod +x "$SANDBOX/bin/awww"
ln -s /usr/bin/true "$SANDBOX/bin/pgrep"
touch "$HOME/example wallpaper.png"
echo "$HOME/example wallpaper.png" > "$XDG_STATE_HOME/vitrum/wallpaper"
if WAYLAND_DISPLAY=test "$REPO_ROOT/scripts/helpers/wallpaper.sh" restore &&
   grep -Fxq "img $HOME/example wallpaper.png --transition-type none" "$HOME/wallpaper-call"; then
    ok "Wallpaper restore waits for daemon readiness and skips the transition"
else
    fail "Wallpaper startup"
fi

if command -v sddm-greeter-qt6 && command -v ffmpeg && command -v rsvg-convert; then
    code=0
    QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_FORCE_STDERR_LOGGING=1 \
        timeout 2 "$REPO_ROOT/setup-boot.sh" --preview > "$SANDBOX/login.log" 2>&1 || code=$?
    if [[ $code == 124 ]] && grep -q 'Adding view' "$SANDBOX/login.log" &&
       ! grep -Ei 'Main.qml:[0-9]|failed to load|fallback theme' "$SANDBOX/login.log"; then
        ok "SDDM Qt6 loads the Vitrum greeter offscreen"
    else
        cat "$SANDBOX/login.log"
        fail "SDDM preview"
    fi
fi

echo "==> 10. Checking laptop audio profile selection..."
cat > "$SANDBOX/bin/pactl" <<'MOCK'
#!/usr/bin/env bash
case "$*" in
    get-default-sink) echo alsa_output.pci-test.headphones ;;
    "-f json list sinks")
        if [[ -e "$HOME/switched" ]]; then
            echo '[{"name":"alsa_output.pci-test.speaker","active_port":"[Out] Speaker"}]'
        else
            echo '[{"name":"alsa_output.pci-test.headphones","description":"Headphones"},{"name":"hdmi","active_port":"HDMI","ports":[{"name":"HDMI","availability":"not available"}]}]'
        fi ;;
    "-f json list cards")
        echo '[{"name":"alsa_card.pci-test","active_profile":"HiFi (Headphones, Mic1)","profiles":{"HiFi (Mic1, Speaker)":{"priority":100}},"ports":{"[Out] Speaker":{"description":"Speaker","availability":"availability unknown"}}}]' ;;
    "set-card-profile alsa_card.pci-test HiFi (Mic1, Speaker)") touch "$HOME/switched" ;;
    "set-default-sink alsa_output.pci-test.speaker") touch "$HOME/selected" ;;
    *) exit 1 ;;
esac
MOCK
cat > "$SANDBOX/bin/rofi" <<'MOCK'
#!/usr/bin/env bash
cat > "$HOME/outputs"
echo 1
MOCK
chmod +x "$SANDBOX/bin/"{pactl,rofi}
if "$REPO_ROOT/scripts/helpers/audio-menu.sh" && [[ -e "$HOME/selected" ]] &&
    grep -q '●  Headphones' "$HOME/outputs" && grep -q '○  Speaker' "$HOME/outputs" &&
    ! grep -qi hdmi "$HOME/outputs"; then
    ok "Laptop outputs include inactive speaker profile and skip disconnected HDMI"
else
    fail "Laptop output switching"
fi

echo "==> 11. Testing power menu with isolated action stubs..."
# Never call the session's real power controls.
power_bin="$SANDBOX/power-stubs"
mkdir -p "$power_bin"
ln -s "$(command -v bash)" "$power_bin/bash"
cat > "$power_bin/rofi" <<'MOCK'
#!/usr/bin/env bash
while read -r line; do :; done
case "$*" in
    *-selected-row*) echo "$CONFIRM" ;;
    *) echo "$BUTTON" ;;
esac
MOCK
for action in systemctl hyprlock hyprctl; do
    printf '#!/usr/bin/env bash\necho "${0##*/} ${1:-}"\n' > "$power_bin/$action"
    chmod +x "$power_bin/$action"
done
chmod +x "$power_bin/rofi"
power_result() {
    PATH="$power_bin" BUTTON="$1" CONFIRM="$2" "$REPO_ROOT/scripts/helpers/powermenu.sh"
}
if [[ "$(power_result 0 0)" == "hyprlock " &&
      "$(power_result 1 0)" == "systemctl suspend" &&
      "$(power_result 2 1)" == "hyprctl dispatch" &&
      "$(power_result 3 1)" == "systemctl reboot" &&
      "$(power_result 4 1)" == "systemctl poweroff" &&
      -z "$(power_result 2 0)" && -z "$(power_result 3 0)" && -z "$(power_result 4 0)" ]]; then
    ok "Power menu actions and cancellation"
else
    fail "Power menu action mapping"
fi
for icon in lock suspend logout reboot shutdown; do
    if [[ -s "$XDG_CONFIG_HOME/rofi/power-icons/$icon.svg" ]]; then
        ok "Power menu icon deployed: $icon"
    else
        fail "Power menu icon missing: $icon"
    fi
done

echo "==> 12. Checking session mode and recording regressions..."
if "$REPO_ROOT/scripts/helpers/nightlight.sh" restore; then
    ok "Disabled night light restores cleanly"
else
    fail "Disabled night light restore"
fi
if (
    export WAYLAND_DISPLAY=mock HYPRLAND_INSTANCE_SIGNATURE=mock
    function systemd-run() { echo "$*" >> "$HOME/session-events"; touch "$HOME/inhibited"; }
    function pgrep() { return 0; }
    function notify-send() { :; }
    function hyprctl() {
        if [[ "$*" == "-j monitors" ]]; then echo '[{"reserved":[0,0,0,0]}]'; fi
        return 0
    }
    function makoctl() { echo "$*" >> "$HOME/session-events"; }
    export -f systemd-run pgrep notify-send hyprctl makoctl
    function systemctl() {
        echo "$*" >> "$HOME/session-events"
        [[ "$*" != *is-active* || -f "$HOME/inhibited" ]]
    }
    export -f systemctl
    "$REPO_ROOT/scripts/helpers/caffeine.sh" on &&
    "$REPO_ROOT/scripts/helpers/caffeine.sh" off &&
    "$REPO_ROOT/scripts/helpers/zen-mode.sh" toggle &&
    "$REPO_ROOT/scripts/helpers/zen-mode.sh" toggle &&
    grep -q -- '--what=idle' "$HOME/session-events" &&
    grep -q 'stop vitrum-caffeine.service' "$HOME/session-events" &&
    grep -qx 'mode -r vitrum-zen' "$HOME/session-events" &&
    ! grep -q 'mode -r dnd' "$HOME/session-events"
); then
    ok "Keep Awake inhibits idle only and Zen preserves manual DND"
else
    fail "Session mode handling"
fi

mkdir -p "$XDG_CACHE_HOME/vitrum"
printf '%s' "$$" > "$XDG_CACHE_HOME/vitrum/recorder.pid"
printf '%s' "$HOME/Videos/Recordings/vitrum-stale.mp4" > "$XDG_CACHE_HOME/vitrum/recorder.last"
if "$REPO_ROOT/scripts/helpers/recorder.sh" status-json | grep -q '"class":"idle"'; then
    ok "Recorder ignores stale PID belonging to another process"
else
    fail "Stale recorder PID"
fi
rm -f "$XDG_CACHE_HOME/vitrum/recorder.pid"

echo "==> 13. Checking microphone picker..."
cat > "$SANDBOX/bin/pactl" <<'MOCK'
#!/usr/bin/env bash
case "$*" in
    get-default-source) echo internal ;;
    "-f json list sources")
        echo '[{"name":"speakers.monitor","description":"Monitor"},{"name":"internal","description":"Digital Microphone"},{"name":"headset","description":"External Mic","mute":true}]' ;;
    "set-default-source headset") touch "$HOME/mic-selected" ;;
    *) exit 1 ;;
esac
MOCK
if "$REPO_ROOT/scripts/helpers/microphone.sh" && [[ -f "$HOME/mic-selected" ]] &&
    grep -q '●  Built-in digital microphone' "$HOME/outputs" &&
    grep -q 'External Mic.*Muted' "$HOME/outputs" && ! grep -q Monitor "$HOME/outputs"; then
    ok "Microphone picker filters monitors and preserves mute state"
else
    fail "Microphone picker"
fi

echo "==> 14. Checking browser shortcuts with isolated launchers..."
browser_bin="$SANDBOX/browser-bin"
mkdir "$browser_bin"
ln -s "$(command -v bash)" "$browser_bin/bash"
printf '#!/usr/bin/env bash\necho firefox.desktop\n' > "$browser_bin/xdg-settings"
cat > "$browser_bin/gtk-launch" <<'MOCK'
#!/usr/bin/env bash
[[ "$1" == firefox.desktop && "$GTK_RESULT" == success ]] || exit 1
shift
printf 'default %s %s\n' "$#" "${1:-}"
MOCK
cat > "$browser_bin/firefox" <<'MOCK'
#!/usr/bin/env bash
printf 'fallback %s %s\n' "$#" "${1:-}"
MOCK
chmod +x "$browser_bin/"{gtk-launch,xdg-settings,firefox}
browser="$REPO_ROOT/scripts/helpers/launch-browser.sh"
url='https://example.invalid/?a=1&b=2'
if [[ "$(PATH="$browser_bin" GTK_RESULT=success "$browser" "$url")" == "default 1 $url" &&
      "$(PATH="$browser_bin" GTK_RESULT=fail "$browser" "$url")" == "fallback 1 $url" &&
      "$(PATH="$browser_bin" GTK_RESULT=fail "$browser")" == "fallback 0 " ]]; then
    ok "Browser launch and fallback preserve URLs and empty launches"
else
    fail "Browser launch routing"
fi
if [[ -s "$XDG_CONFIG_HOME/rofi/launcher.rasi" ]] &&
    jq -e '."custom/launcher"."on-click" | endswith("launcher.rasi")' "$XDG_CONFIG_HOME/waybar/config.jsonc" >/dev/null &&
    grep -q 'rofi -show drun -theme .*launcher.rasi' "$XDG_CONFIG_HOME/hypr/core/keybinds.lua"; then
    ok "Waybar and keyboard shortcuts use the same launcher"
else
    fail "App launcher integration"
fi

echo "==> 15. Checking laptop brightness floor and crisp font defaults..."
bright_bin="$SANDBOX/bright-bin"
mkdir "$bright_bin"
cat > "$bright_bin/brightnessctl" <<'MOCK'
#!/usr/bin/env bash
if [[ "$1" == max ]]; then
    echo 19200
elif [[ "$1" == -m ]]; then
    echo "intel_backlight,backlight,960,5%,19200"
else
    printf '%s\n' "$*" > "$HOME/bright-args"
fi
MOCK
chmod +x "$bright_bin/brightnessctl"
if PATH="$bright_bin:$PATH" "$REPO_ROOT/scripts/helpers/osd.sh" bright-down &&
    grep -Fxq -- '--min-value=960 set 5%-' "$HOME/bright-args"; then
    ok "Brightness down enforces a 5% minimum floor (prevents black screen)"
else
    fail "Brightness floor check failed"
fi
if grep -Fq 'gtk-font-name=Inter Medium 11' "$XDG_CONFIG_HOME/gtk-3.0/settings.ini" &&
    grep -Fq 'gtk-font-name=Inter Medium 11' "$XDG_CONFIG_HOME/gtk-4.0/settings.ini" &&
    grep -Fq 'font=JetBrainsMono Nerd Font:weight=medium:size=11.5' "$XDG_CONFIG_HOME/foot/foot.ini"; then
    ok "Crisp Medium laptop fonts configured for GTK and Foot"
else
    fail "Laptop font configuration check failed"
fi

if "$REPO_ROOT/scripts/helpers/power-tune.sh" status >/dev/null 2>&1; then
    ok "power-tune.sh status battery telemetry check passed"
else
    fail "power-tune.sh status failed"
fi

echo ""
printf "Verification Summary: %d passed, %d failed\n" "$PASS" "$FAIL"
[[ "$FAIL" -eq 0 ]]
