# Vitrum — Ultra-Light Liquid Glass Hyprland Environment for Arch Linux

**Vitrum** is a fast, modular, self-updating Arch Linux + Hyprland desktop environment inspired by [HyDE](https://github.com/HyDE-Project/HyDE), engineered from scratch for **dramatically lower RAM/CPU/GPU usage (~130–180 MB idle)** while delivering a flagship **Liquid Glass** UI/UX and 8 curated themes out of the box.

---

## Why Vitrum over heavier dotfile frameworks?

| Aspect | Vitrum | Typical Heavy Hyprland Suites |
|---|---|---|
| **Idle Desktop RAM** | **~130–180 MB** (`foot --server`, `mako`, native Waybar) | 450–800+ MB (Kitty/Electron/GTK4 daemons, Python loops) |
| **Package Sources** | **100% Official Arch Repos** (zero slow AUR builds required) | Heavy AUR dependency chains |
| **Theme Engine** | Pure Bash/AWK atomic template renderer (<0.4s switch) | Multi-script / Python / ImageMagick pipelines |
| **Visual Performance** | **3-Tier Live Switcher** (`Super + Shift + P`: Glass / Balanced / Eco) + VFR | Fixed heavy blur & polling scripts |
| **Update Safety** | Strict XDG core vs `~/.config/vitrum/user/` separation + auto-backups | Easy to break personal tweaks |
| **Wallpapers** | 8 bespoke 2K vector-rendered Liquid Glass wallpapers + **Matugen** dynamic mode | Heavy git repos (100+ MB binaries) |

---

## Quick Install (Fresh Arch Linux)

Run on a fresh Arch Linux installation as your **normal user** (not root):

```bash
git clone <your-repo-url> ~/vitrum
cd ~/vitrum
./install.sh
```

### Useful Install Flags

```bash
# Preview every action without changing anything
./install.sh --dry-run

# Pick a starting theme and balanced low-GPU tier
./install.sh --theme obsidian-aurora --perf balanced

# Minimal core-only setup (skip thunar/yazi/btop/fastfetch)
./install.sh --minimal --no-greeter

# Non-interactive unattended install
./install.sh --yes
```

After installation finishes, reboot (into the lightweight `greetd + tuigreet` greeter) or launch `Hyprland` directly from TTY.

---

## Safe Updates (Preserves All Personal Settings!)

Vitrum mirrors itself to `~/.local/share/vitrum/repo` and separates **managed core configs** from **your personal overrides**:

- **Managed core (safely updated):** `~/.config/hypr/core/*`, `~/.config/waybar/*`, `~/.config/rofi/*`, `~/.config/foot/*`, `~/.config/mako/*`
- **Your personal overrides (NEVER overwritten):**
  - `~/.config/vitrum/user/monitors.conf` — display layout & refresh rates
  - `~/.config/vitrum/user/hypr-user.conf` — personal Hyprland tweaks
  - `~/.config/vitrum/user/binds-user.conf` — custom shortcuts
  - `~/.config/vitrum/user/autostart-user.conf` — custom startup apps
  - `~/.config/vitrum/user/waybar-user.css` — custom bar CSS

Update anytime via CLI, wrapper script, or shortcut:

```bash
vitrum update              # Pull latest repo changes, backup, sync core, reload UI
vitrum update --with-pkgs  # Also reconcile any newly added Arch packages
./update.sh                # Equivalent wrapper from repo root
```
Or simply press **`Super + Shift + U`** inside Hyprland!

---

## Included Rich Themes (`Super + Shift + T`)

Every theme atomically updates **Hyprland borders/blur/shadows, Waybar glass islands, Rofi launcher, Foot terminal 16-color palette, Mako notifications, Hyprlock lock screen, Starship prompt, GTK dark/light preference, and Wallpaper**:

1. **`liquid-glass`** *(Default)* — Dark refractive frosted glass with icy specular edges
2. **`liquid-glass-light`** — Daylight pearlescent glass with prism highlights
3. **`obsidian-aurora`** — Pitch-black OLED glass with emerald & violet aurora rims
4. **`catppuccin-glass`** — Catppuccin Mocha pastels suspended in velvety lavender glass
5. **`tokyo-crystal`** — Electric cyan & deep indigo Tokyo Night crystal glass
6. **`rose-velvet`** — Warm Rosé Pine dusk glass with rose gold & iris tones
7. **`nordic-frost`** — Glacial Nord frost blues & arctic minimalism
8. **`ember-obsidian`** — Smoked volcanic charcoal with molten amber glow
9. **Dynamic Wallpaper Glass (`Super + Alt + W`)** — Synthesizes a Liquid Glass theme from *any* wallpaper image via `matugen`!

---

## Essential Shortcuts (Press `Super + /` for Live Searchable Menu)

See [KEYBINDINGS.md](KEYBINDINGS.md) for the full list. Highlights:

| Shortcut | Action |
|---|---|
| `Super + Return` / `Super + T` | Ultra-fast Foot terminal (<15ms spawn) |
| `Super + Space` / `Super + A` | Liquid Glass App Launcher (Rofi) |
| `Super + Shift + T` | Theme Switcher (8 rich themes) |
| `Super + W` / `Super + Shift + W` | Visual Wallpaper Grid / Next Wallpaper |
| `Super + Alt + W` | Dynamic Matugen Liquid Glass colors from wallpaper |
| `Super + Shift + P` | Cycle Performance Tier (**Glass → Balanced → Eco/Game**) |
| `Super + C` | Clipboard History (`cliphist`) |
| `Super + /` | Searchable Keybindings Cheatsheet |
| `Super + L` | Liquid Glass Lock Screen (`hyprlock`) |
| `Super + BackSpace` / `Super + X` | Power Menu |
| `Print` / `Super + Shift + S` | Region Screenshot + Annotate (`grim` + `slurp` + `satty`) |
| `Super + Shift + C` | Screen Color Picker (`hyprpicker`) |
| `Super + Shift + B` | Toggle Waybar (distraction-free mode) |
| `Super + Shift + U` | Update Vitrum in floating terminal |

---

## CLI Reference (`vitrum`)

```bash
vitrum theme [name|list|menu]          # Switch or list themes
vitrum wallpaper [menu|next|set|dynamic]
vitrum perf [glass|balanced|eco|toggle|status]
vitrum update [--with-pkgs]            # Self-update preserving user overrides
vitrum doctor                          # Live RAM footprint, GPU & component health check
vitrum backup                          # Snapshot ~/.config
vitrum restore [backup-dir]            # Restore previous config snapshot
vitrum reload                          # Hot-reload Hyprland + Waybar + Mako
vitrum uninstall                       # Clean removal with backup preservation
```

---

## License

MIT — see [LICENSE](LICENSE).
