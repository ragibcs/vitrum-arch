# Vitrum OS — Premium Ultra-Light Liquid Glass Desktop for Arch Linux

**Vitrum OS (v2.1)** turns a fresh Arch Linux installation into a **flagship, macOS/visionOS-inspired Liquid Glass operating system** with **ultra-low CPU & RAM consumption (~100–135 MB idle)**, **HyDE-familiar + next-gen advanced shortcuts**, kernel-level responsiveness tuning, **12 curated themes**, **16 bespoke 2K/4K optical glass wallpapers**, a **Control Center**, **Spotlight Command Palette + Calculator**, and safe self-updating dotfiles.

---

## Why Vitrum OS Feels Like a $3,000 Workstation on Any Hardware

| Area | Vitrum OS v2.0 | Heavy Dotfile Suites / Full DEs |
|---|---|---|
| **Idle Desktop RAM** | **~100–135 MB** (zero Python/GTK tray applets!) | 450–900+ MB (`blueman`, `nm-applet`, Electron/Python daemons) |
| **Idle CPU & Latency** | **Near 0%** (zero-poll Waybar signals, DBus MPRIS, VFR, Direct Scanout, ZRAM + BBR sysctl) | Constant 1s shell loops & unoptimized swap |
| **GPU Efficiency** | 2-pass optical blur (~35% less GPU) + **4-Tier Live Switcher** (`Super + Shift + P`) | Fixed heavy blur & always-on shadows |
| **OS Polish** | Retina `fontconfig`, First-Boot Welcome, Control Center (`Super+D`), Spotlight (`Super+K`), Zen Mode (`Super+Z`), Caffeine (`Super+Alt+C`), Night Light (`Super+Alt+N`), 3 Bar Layouts | Basic WM + launcher |
| **Visual Richness** | **12 Modern Themes**, Visual Theme Gallery, **16 2K/4K Optical Glass Wallpapers** + Matugen dynamic mode | Small static set or bloated 200 MB repos |
| **Update Safety** | XDG core vs `~/.config/vitrum/user/` separation + auto-backups (`vitrum update`) | Fragile manual merges |

---

## Quick Install (Fresh Arch Linux)

Run on a fresh Arch Linux installation as your **normal user** (not root):

```bash
git clone <your-repo-url> ~/vitrum
cd ~/vitrum
./install.sh
```

### Installer Flags

```bash
./install.sh --dry-run                       # Preview every action safely
./install.sh --4k                            # Pre-render all 16 wallpapers in crisp 4K (3840x2160)
./install.sh --theme midnight-cobalt --perf glass
./install.sh --minimal --no-greeter          # Minimal core without extras/greeter
./install.sh --no-tune --no-zram             # Skip kernel sysctl / ZRAM swap tuning
./install.sh --yes                           # Unattended install
```

After installation, reboot into the custom **Vitrum OS** `greetd + tuigreet` greeter (~2 MB RAM) or run `Hyprland` from TTY. On first login, the sleek **Vitrum Welcome Card** lets you pick your favorite theme, bar layout, and performance tier in seconds.

---

## Safe Updates (Never Breaks Your Personal Configs!)

Vitrum OS separates **managed core configs** from **your personal overrides**:

- **Managed core (updated cleanly):** `~/.config/hypr/core/*`, `~/.config/waybar/*`, `~/.config/rofi/*`, `~/.config/foot/*`, `~/.config/mako/*`, `~/.config/fontconfig/fonts.conf`
- **Your personal overrides (NEVER touched by updates):**
  - `~/.config/vitrum/user/monitors.conf`
  - `~/.config/vitrum/user/hypr-user.conf`
  - `~/.config/vitrum/user/binds-user.conf`
  - `~/.config/vitrum/user/autostart-user.conf`
  - `~/.config/vitrum/user/waybar-user.css`

Update anytime via CLI, script, or shortcut **`Super + Shift + U`**:

```bash
vitrum update              # Pull git updates, backup, refresh core & wallpapers, reload UI
vitrum update --with-pkgs  # Also reconcile any newly added Arch packages
./update.sh                # Wrapper from repo root
```

---

## 12 Modern Themes & 16 Optical Liquid Glass Wallpapers

Press **`Super + Shift + T`** for the **Visual Theme Gallery** (live wallpaper thumbnail grid), or **`Super + W`** for all 16 bundled wallpapers + your own images in `~/Pictures/Wallpapers`:

- **12 Full Themes:** `liquid-glass` *(default)*, `liquid-glass-light`, `obsidian-aurora`, `cyber-sakura`, `emerald-jade`, `midnight-cobalt`, `solar-prism`, `catppuccin-glass`, `tokyo-crystal`, `rose-velvet`, `nordic-frost`, `ember-obsidian`
- **4 Bonus Showcase Wallpapers:** `vitrum-prism-halo`, `vitrum-sapphire-dunes`, `vitrum-titanium-mono`, `vitrum-aqua-caustics`
- **Dynamic Matugen Mode (`Super + Alt + W`):** Extracts a custom Liquid Glass theme from *any* wallpaper image!

---

## Signature Shortcuts (Press `Super + /` for Live Searchable Cheatsheet)

See [KEYBINDINGS.md](KEYBINDINGS.md) for the complete reference.

| Shortcut | Action |
|---|---|
| `Super + A` / `Super + Space` | Liquid Glass App Launcher (HyDE `Super+A` + Apps/Run/Windows tabs) |
| `Super + K` | **Spotlight Command Palette & Instant Math Calculator** (`= 144 * 24`) |
| `Super + D` | **Liquid Glass Control Center** (Wi-Fi, Bluetooth, Audio, Themes, Bar, Perf) |
| `` Super + ` `` *(Grave)* | **Drop-Down Quake Glass Terminal** |
| `Super + V` | **Clipboard History** (`cliphist`, HyDE `Super+V`) |
| `Super + W` / `Super + G` | Toggle Floating (HyDE) / **Liquid Glass Tabbed Window Group** |
| `Super + R` | **Precision Resize Mode** (live glowing Waybar `RESIZE` pill) |
| `Super + Alt + 1..0` / `Super + Ctrl + Down` | **Silently Send Window to Workspace** / **Jump to First Empty Workspace** |
| `Super + Shift + T` / `Super + Shift + W` | **Visual Theme Gallery** (12 Themes) / **Wallpaper Gallery** (16+ Artworks) |
| `Super + Alt + Left/Right` / `Super + Ctrl + W` | Prev/Next Wallpaper / Dynamic Matugen Glass Colors |
| `Super + Alt + Up/Down` | Cycle 3 Bar Layouts (**Floating Pills ↔ Slim Ribbon ↔ Bottom Dock**) |
| `Super + Shift + P` / `Super + Z` | Cycle 4 Perf Tiers (**Ultra/Glass/Balanced/Eco**) / **Zen Focus Mode** |
| `Super + Alt + R` / `Print` | **Screen Recorder Toggle (MP4)** / Region Screenshot + Annotate |
| `Super + /` or `Super + Ctrl + K` | **Interactive Category Keybinds Cheatsheet** (press Enter to run!) |
| `Super + Shift + U` | Safe Self-Update (`vitrum update`) |

---

## CLI Reference (`vitrum`)

```bash
vitrum theme [name|list|menu]
vitrum wallpaper [menu|next|set|dynamic]
vitrum perf [ultra-glass|glass|balanced|eco|toggle]
vitrum bar [floating|slim|bottom|toggle]
vitrum control / vitrum spotlight / vitrum welcome
vitrum wifi / vitrum bluetooth / vitrum audio
vitrum nightlight / vitrum caffeine / vitrum zen
vitrum update [--with-pkgs]
vitrum doctor
vitrum backup / vitrum restore [dir]
vitrum reload / vitrum uninstall
```

---

## License

MIT — see [LICENSE](LICENSE).
