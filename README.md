# Vitrum — Ultra-Light Liquid Glass Hyprland Environment for Arch Linux

**Vitrum (v1.1)** is a fast, modular, self-updating Arch Linux + Hyprland desktop environment inspired by [HyDE](https://github.com/HyDE-Project/HyDE), engineered from the ground up for **ultra-low CPU & RAM consumption (~100–135 MB idle)** while delivering a flagship **Liquid Glass** UI/UX, a **Control Center**, **zero-RAM Wi-Fi/Bluetooth menus**, **3 live Waybar layouts**, and **12 modern themes** out of the box.

---

## Why Vitrum Uses Far Less CPU & RAM While Looking Richer

| Aspect | Vitrum v1.1 | Typical Heavy Hyprland Suites |
|---|---|---|
| **Idle Desktop RAM** | **~100–135 MB** (zero Python/GTK tray applets!) | 450–800+ MB (`blueman`, `nm-applet`, Electron/Python daemons) |
| **Idle CPU Wakeups** | **Near 0%** (event-driven MPRIS, zero-poll Waybar signals, VFR + direct scanout) | Constant 1s shell-script polling loops |
| **GPU Efficiency** | Optimized 2-pass blur (~35% less GPU) + **4-Tier Live Switcher** (`Super + Shift + P`) | Fixed heavy blur & always-on shadows |
| **Package Sources** | **100% Official Arch Repos** (zero slow AUR builds required) | Heavy AUR dependency chains |
| **UI Richness** | **12 Modern Themes**, Visual Theme Gallery, Control Center (`Super+D`), 3 Bar Layouts, Night Light, Matugen | Fixed layout & heavier components |
| **Update Safety** | Strict XDG core vs `~/.config/vitrum/user/` separation + auto-backups | Easy to overwrite personal tweaks |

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
# Preview every action without modifying the system
./install.sh --dry-run

# Pick a starting theme and balanced low-GPU tier
./install.sh --theme cyber-sakura --perf balanced

# Minimal core-only setup (skip thunar/yazi/btop/fastfetch)
./install.sh --minimal --no-greeter

# Non-interactive unattended install
./install.sh --yes
```

After installation finishes, reboot (into the lightweight `greetd + tuigreet` greeter) or launch `Hyprland` directly from TTY.

---

## Safe Updates (Preserves All Personal Settings!)

Vitrum mirrors itself to `~/.local/share/vitrum/repo` and strictly separates **managed core configs** from **your personal overrides**:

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

## 12 Modern Rich Themes (`Super + Shift + T` Visual Gallery)

Press **`Super + Shift + T`** to open the **Visual Theme Gallery** with live 2K wallpaper card previews. Every theme atomically updates **Hyprland, Waybar, Rofi, Foot (16-color ANSI), Mako, Hyprlock, Starship, GTK, and Wallpaper**:

| Theme | Aesthetic |
|---|---|
| **`liquid-glass`** *(Default)* | Dark refractive frosted glass with icy specular edges |
| **`liquid-glass-light`** | Daylight pearlescent glass with prism highlights |
| **`obsidian-aurora`** | Pitch-black OLED glass with emerald & violet aurora rims |
| **`cyber-sakura`** | Midnight cherry blossom glass with sakura pink & electric cyan rims |
| **`emerald-jade`** | Luxury smoked malachite glass with jade & champagne gold accents |
| **`midnight-cobalt`** | Crisp deep-space sapphire glass with platinum-silver borders |
| **`solar-prism`** | Twilight violet-indigo glass with coral, magenta & golden prism light |
| **`catppuccin-glass`** | Catppuccin Mocha pastels suspended in velvety lavender glass |
| **`tokyo-crystal`** | Electric cyan & deep indigo Tokyo Night crystal glass |
| **`rose-velvet`** | Warm Rosé Pine dusk glass with rose gold & iris tones |
| **`nordic-frost`** | Glacial Nord frost blues & arctic minimalism |
| **`ember-obsidian`** | Smoked volcanic charcoal with molten amber glow |
| **Dynamic Glass (`Super + Alt + W`)** | Synthesizes a Liquid Glass theme from *any* custom wallpaper via `matugen` |

---

## Essential Shortcuts (Press `Super + /` for Live Searchable Menu)

See [KEYBINDINGS.md](KEYBINDINGS.md) for the full list. Highlights:

| Shortcut | Action |
|---|---|
| `Super + Return` / `Super + T` | Ultra-fast Foot terminal (<15ms spawn) |
| `Super + Space` / `Super + A` | Liquid Glass App Launcher (Rofi with Apps/Run/Windows tabs) |
| `Super + D` | **Liquid Glass Control Center** (Wi-Fi, Bluetooth, Night Light, Themes, Bar, Perf) |
| `Super + Shift + Space` | Window Switcher Overview across all workspaces |
| `Super + Shift + T` | **Visual Theme Gallery** (12 modern themes with thumbnail previews) |
| `Super + W` / `Super + Shift + W` | Visual Wallpaper Grid / Next Wallpaper |
| `Super + Alt + W` | Dynamic Matugen Liquid Glass colors from active wallpaper |
| `Super + Shift + P` | Cycle 4 Performance Tiers (**Ultra-Glass → Glass → Balanced → Eco/Game**) |
| `Super + Alt + B` | Cycle 3 Status Bar Layouts (**Floating Pills → Slim Ribbon → Bottom Dock**) |
| `Super + Alt + N` | Toggle **Night Light** eye-care blue-light filter (`hyprsunset` 4200K) |
| `Super + C` | Clipboard History (`cliphist`) |
| `Super + /` | Searchable Keybindings Cheatsheet |
| `Super + L` | Liquid Glass Lock Screen (`hyprlock`) |
| `Super + BackSpace` / `Super + X` | Horizontal Glass Power Menu |
| `Print` / `Super + Shift + S` | Region Screenshot + Annotate (`grim` + `slurp` + `satty`) |
| `Super + Shift + U` | Update Vitrum in floating terminal |

---

## CLI Reference (`vitrum`)

```bash
vitrum theme [name|list|menu]                 # Visual Theme Gallery or instant switch
vitrum wallpaper [menu|next|set|dynamic]      # Wallpapers & Matugen dynamic glass
vitrum perf [ultra-glass|glass|balanced|eco|toggle]
vitrum bar [floating|slim|bottom|toggle]      # Live Waybar layout switcher
vitrum control                                # Liquid Glass Control Center
vitrum wifi / vitrum bluetooth                # Zero-RAM network & Bluetooth menus
vitrum nightlight [on|off|toggle]             # Eye-care warm screen filter
vitrum update [--with-pkgs]                   # Self-update preserving user overrides
vitrum doctor                                 # Live RAM footprint, CPU & GPU report
vitrum backup / vitrum restore [dir]          # Snapshot & restore configs
vitrum reload                                 # Hot-reload Hyprland + Waybar + Mako
vitrum uninstall                              # Clean removal with backup preservation
```

---

## License

MIT — see [LICENSE](LICENSE).
