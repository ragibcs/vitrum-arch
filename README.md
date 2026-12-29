<div align="center">

```text
   ██╗   ██╗██╗████████╗██████╗ ██╗   ██╗███╗   ███╗
   ██║   ██║██║╚══██╔══╝██╔══██╗██║   ██║████╗ ████║
   ██║   ██║██║   ██║   ██████╔╝██║   ██║██╔████╔██║
   ╚██╗ ██╔╝██║   ██║   ██╔══██╗██║   ██║██║╚██╔╝██║
    ╚████╔╝ ██║   ██║   ██║  ██║╚██████╔╝██║ ╚═╝ ██║
     ╚═══╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝
```

### **Ultra-Light Liquid Glass Hyprland OS for Fresh Arch Linux**

*Premium macOS / visionOS-inspired Liquid Glass UI/UX · HyDE-Familiar + Advanced Shortcuts · ~100–135 MB Idle RAM · 100% Official Arch Repos · Safe Self-Updating*

<p>
  <a href="https://archlinux.org/"><img src="https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white" alt="Arch Linux"/></a>
  <a href="https://hypr.land/"><img src="https://img.shields.io/badge/Hyprland-0.53+-58E1FF?style=for-the-badge&logo=hyprland&logoColor=0b1120" alt="Hyprland"/></a>
  <img src="https://img.shields.io/badge/Idle_RAM-~100--135_MB-34D399?style=for-the-badge" alt="Idle RAM"/>
  <img src="https://img.shields.io/badge/Themes-12_Liquid_Glass-A78BFA?style=for-the-badge" alt="12 Themes"/>
  <img src="https://img.shields.io/badge/Wallpapers-16_2K%2F4K-F472B6?style=for-the-badge" alt="16 Wallpapers"/>
  <img src="https://img.shields.io/badge/AUR_Required-Zero-60A5FA?style=for-the-badge" alt="Zero AUR"/>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-FBBF24?style=for-the-badge" alt="MIT License"/></a>
</p>

[Quick 1-Command Install](#-one-command-fresh-arch-install) · [Why Vitrum?](#-why-vitrum-beats-heavy-dotfile-suites) · [12 Themes](#-12-modern-themes--16-optical-glass-wallpapers) · [Shortcuts](#-hyde-familiar--next-gen-shortcuts) · [Safe Updates](#-safe-one-command-updates) · [CLI Reference](#-vitrum-cli-reference)

</div>

---

## ⚡ One-Command Fresh Arch Install

Run this **single command** on a brand-new Arch Linux install as your **normal user** *(do NOT run as root — `sudo` will be prompted once)*:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/ragibcs/vitrum-arch/main/bootstrap.sh)
```

> **Everything is handled automatically from a barebones Arch install:** installs `git`, `pciutils`, `hyprland`, all UI/font packages from official Arch repos (zero slow AUR compilation!), auto-detects your GPU (NVIDIA DRM/GBM/modeset, AMD Vulkan/VAAPI, Intel iHD, or VM safe cursors), enables PipeWire + NetworkManager + Bluetooth + `zstd` ZRAM + kernel low-latency/BBR tuning + SSD `fstrim` + Retina `fontconfig`, renders all 16 crisp 2K wallpapers, configures the ~2 MB `greetd + tuigreet` Vitrum OS login screen, and backs up any existing configs.

### One-Command Presets

```bash
# Unattended instant install (no prompts)
bash <(curl -fsSL https://raw.githubusercontent.com/ragibcs/vitrum-arch/main/bootstrap.sh) --yes

# Crisp 4K (3840x2160) wallpapers + Obsidian Aurora OLED theme
bash <(curl -fsSL https://raw.githubusercontent.com/ragibcs/vitrum-arch/main/bootstrap.sh) --4k --theme obsidian-aurora

# Ultra-minimal low-spec PC setup (core only, balanced GPU mode, no greeter)
bash <(curl -fsSL https://raw.githubusercontent.com/ragibcs/vitrum-arch/main/bootstrap.sh) --minimal --perf balanced --no-greeter

# Manual clone & preview safely with --dry-run
git clone https://github.com/ragibcs/vitrum-arch.git ~/vitrum-arch && cd ~/vitrum-arch && ./install.sh --dry-run
```

After rebooting, log into **Vitrum OS** — on first login, the sleek **Welcome Card** lets you pick your favorite theme, bar layout, and performance tier in seconds!

---

## 🚀 Why Vitrum Beats Heavy Dotfile Suites

Vitrum is inspired by [HyDE](https://github.com/HyDE-Project/HyDE), rebuilt from the ground up to deliver a **richer, modern Liquid Glass OS** at **a fraction of the CPU, RAM, and GPU cost**:

| Metric / Feature | **Vitrum OS v2.2** | Heavy Hyprland Suites (HyDE, etc.) | Full DEs (GNOME / KDE) |
| :--- | :--- | :--- | :--- |
| **Idle Desktop RAM** | **~100–135 MB** *(zero Python/GTK tray applets!)* | 450–750 MB | 800 MB – 1.4 GB |
| **Idle CPU Wakeups** | **Near 0%** *(signal-driven Waybar, DBus MPRIS, VFR)* | Frequent 1s shell polling loops | Background indexers & services |
| **GPU & Gaming** | 2-pass blur (~35% less GPU) + `direct_scanout=2` + **4 Live Tiers** | Heavy fixed blur & shadows | Heavy full-screen compositing |
| **Terminal Speed** | `foot --server` (**~6 MB RAM, <15ms spawn**) | Kitty (~50–80 MB / window) | Konsole / GNOME Terminal |
| **Notifications & OSD** | `mako` (**~3 MB C daemon** + progress bar OSD) | SwayNC / Dunst + SwayOSD (~40 MB) | Heavy shell notifications |
| **Wi-Fi / BT / Audio UI** | **0 MB idle** on-demand Liquid Glass Rofi pickers | Always-on `nm-applet` + `blueman` (~85 MB!) | Always-on settings daemons |
| **Package Ecosystem** | **100% Official Arch Repos** *(fast, zero AUR breaks)* | Large AUR dependency chains | Official repos |
| **Update Safety** | XDG core vs `~/.config/vitrum/user/` + auto-backups | Easy to break user edits | Distro-managed |

---

## 🎨 12 Modern Themes & 16 Optical Glass Wallpapers

Press **`Super + Shift + T`** to open the **Visual Theme Gallery** (4×3 live wallpaper thumbnail grid). Switching a theme atomically updates **Hyprland borders/blur/groupbars, Waybar specular glass pills, Rofi launcher, Foot 16-color ANSI palette, Mako notifications, Hyprlock lock screen, Starship prompt, GTK dark/light mode, and Wallpaper** in **<0.4 seconds** — using pure Bash/AWK (zero Python runtime).

| Theme ID | Display Name | Palette Vibe | Accent |
| :--- | :--- | :--- | :--- |
| `liquid-glass` *(default)* | **Liquid Glass** | Apple-inspired dark refractive frost with icy specular rims | ![#7dd3fc](https://img.shields.io/badge/-Ice_Cyan-7dd3fc?style=flat-square) ![#a78bfa](https://img.shields.io/badge/-Prism_Violet-a78bfa?style=flat-square) |
| `liquid-glass-light` | **Liquid Glass Light** | Daylight pearlescent glass with luminous white rims | ![#0284c7](https://img.shields.io/badge/-Sky_Blue-0284c7?style=flat-square) ![#7c3aed](https://img.shields.io/badge/-Iris-7c3aed?style=flat-square) |
| `obsidian-aurora` | **Obsidian Aurora** | Pitch-black OLED power-saving glass with Northern Lights | ![#34d399](https://img.shields.io/badge/-Aurora_Mint-34d399?style=flat-square) ![#a78bfa](https://img.shields.io/badge/-Violet-a78bfa?style=flat-square) |
| `cyber-sakura` | **Cyber Sakura** | Midnight plum-obsidian with cherry blossom & electric cyan | ![#f472b6](https://img.shields.io/badge/-Sakura_Pink-f472b6?style=flat-square) ![#38bdf8](https://img.shields.io/badge/-Neon_Cyan-38bdf8?style=flat-square) |
| `emerald-jade` | **Emerald Jade** | Luxury smoked malachite glass with champagne gold highlights | ![#10b981](https://img.shields.io/badge/-Jade-10b981?style=flat-square) ![#eab308](https://img.shields.io/badge/-Champagne-eab308?style=flat-square) |
| `midnight-cobalt` | **Midnight Cobalt** | Razor-sharp deep-space sapphire coding glass & platinum | ![#60a5fa](https://img.shields.io/badge/-Cobalt-60a5fa?style=flat-square) ![#e2e8f0](https://img.shields.io/badge/-Platinum-e2e8f0?style=flat-square) |
| `solar-prism` | **Solar Prism** | Twilight violet-indigo bathed in coral & golden-hour prism | ![#fb7185](https://img.shields.io/badge/-Coral-fb7185?style=flat-square) ![#fbbf24](https://img.shields.io/badge/-Solar_Gold-fbbf24?style=flat-square) |
| `catppuccin-glass` | **Catppuccin Glass** | Catppuccin Mocha pastels suspended in velvety lavender | ![#cba6f7](https://img.shields.io/badge/-Mauve-cba6f7?style=flat-square) ![#89b4fa](https://img.shields.io/badge/-Blue-89b4fa?style=flat-square) |
| `tokyo-crystal` | **Tokyo Crystal** | Electric indigo & cyan Tokyo Night crystalline panes | ![#7aa2f7](https://img.shields.io/badge/-Indigo-7aa2f7?style=flat-square) ![#7dcfff](https://img.shields.io/badge/-Crystal-7dcfff?style=flat-square) |
| `rose-velvet` | **Rose Velvet** | Warm Rosé Pine dusk glass with rose gold & muted iris | ![#ebbcba](https://img.shields.io/badge/-Rose_Gold-ebbcba?style=flat-square) ![#c4a7e7](https://img.shields.io/badge/-Iris-c4a7e7?style=flat-square) |
| `nordic-frost` | **Nordic Frost** | Calm arctic polar frost blues & glacial minimalism | ![#88c0d0](https://img.shields.io/badge/-Frost-88c0d0?style=flat-square) ![#81a1c1](https://img.shields.io/badge/-Glacier-81a1c1?style=flat-square) |
| `ember-obsidian` | **Ember Obsidian** | Smoked volcanic charcoal with molten amber & copper glow | ![#f59e0b](https://img.shields.io/badge/-Amber-f59e0b?style=flat-square) ![#fb923c](https://img.shields.io/badge/-Copper-fb923c?style=flat-square) |

- **+4 Bonus Optical Showcase Wallpapers** (`vitrum-prism-halo`, `vitrum-sapphire-dunes`, `vitrum-titanium-mono`, `vitrum-aqua-caustics`) — all shipped as lightweight vector SVGs rendered to razor-sharp **2K or 4K PNGs** on install!
- **Dynamic Matugen Liquid Glass (`Super + Ctrl + W`)**: Drop any wallpaper into `~/Pictures/Wallpapers`, pick it with `Super + Shift + W`, and press `Super + Ctrl + W` to synthesize a matching Liquid Glass theme automatically via Rust `matugen`.

---

## ⌨️ HyDE-Familiar + Next-Gen Shortcuts

Press **`Super + /`** or **`Super + Ctrl + K`** anytime for the **Interactive Category-Badged Cheatsheet** (filter by `[Apps]`, `[Glass UI]`, `[Window]`, `[Workspaces]`, `[Capture]` and press **Enter** to execute!). See [KEYBINDINGS.md](KEYBINDINGS.md) for the complete table.

| Shortcut | Action |
| :--- | :--- |
| `Super + Return` / `Super + T` | Ultra-fast Foot Terminal (<15ms spawn) |
| `` Super + ` `` *(Grave)* | **Drop-Down Quake Glass Terminal** |
| `Super + A` / `Super + Space` | Liquid Glass App Launcher *(Apps / Run / Windows tabs)* |
| `Super + K` | **Spotlight Command Palette & Instant Math Calculator** (`= 144 * 24`) |
| `Super + D` | **Liquid Glass Control Center** *(Wi-Fi, BT, Audio, Themes, Bar, Perf, NightLight, Caffeine, Zen)* |
| `Super + V` | **Clipboard History** (`cliphist`, HyDE `Super+V`) |
| `Super + W` / `Super + M` / `Super + J` | Toggle Floating / Maximize Monocle / Split Toggle *(HyDE muscle memory)* |
| `Super + G` / `Super + Tab` | **Liquid Glass Tabbed Window Group** / Cycle Group Tabs |
| `Super + R` | **Precision Resize Mode** *(live glowing Waybar `RESIZE` pill, `Esc` to exit)* |
| `Super + Alt + 1..0` / `Super + Ctrl + Down` | **Silently Move Window to Workspace** / **Jump to First Empty Workspace** |
| `Super + Shift + T` / `Super + Shift + W` | **Visual Theme Gallery (12)** / **Wallpaper Gallery (16+)** |
| `Super + Alt + Left / Right` | Previous / Next Wallpaper *(smooth `awww` transition)* |
| `Super + Alt + Up / Down` | Cycle **3 Status Bar Layouts** (`Floating Pills` ↔ `Slim Ribbon` ↔ `Bottom Dock`) |
| `Super + Shift + P` | Cycle **4 Performance Tiers** (`Ultra-Glass` → `Glass` → `Balanced` → `Eco/Game`) |
| `Super + Z` / `Super + Alt + C` / `Super + Alt + N` | **Zen Focus Mode** / **Caffeine Keep-Awake** / **Night Light 4200K** |
| `Super + Alt + R` / `Print` | **Screen Recorder Toggle (MP4)** / Region Screenshot + Annotate (`satty`) |
| `Super + L` / `Super + BackSpace` | Liquid Glass Lock Screen / Horizontal Glass Power Menu |
| `Super + Shift + U` | **Safe Self-Update (`vitrum update`)** |

---

## 🔄 Safe One-Command Updates

Vitrum keeps **upstream managed core configs** strictly separated from **your personal overrides**, so updating never destroys your custom monitor layout, shortcuts, or CSS tweaks:

```mermaid
flowchart LR
    Repo["GitHub: ragibcs/vitrum-arch"] -->|vitrum update| Local["~/.local/share/vitrum/repo"]
    Local -->|auto-backup| Snap["~/.local/state/vitrum/backups/"]
    Local -->|sync core| Core["~/.config/hypr/core, waybar, rofi, foot, mako"]
    User["~/.config/vitrum/user/* (NEVER overwritten)"] -->|sourced last| Hypr["Live Hyprland + Waybar + Mako"]
    Core -->|re-render active theme| Hypr
```

Update anytime with a single command or **`Super + Shift + U`**:

```bash
vitrum update              # Pull latest upstream, snapshot backup, sync core, reload UI
vitrum update --with-pkgs  # Also install any newly added official Arch packages
```

Put all your personal customizations inside **`~/.config/vitrum/user/`**:
- `monitors.conf` — monitor resolutions, positions & refresh rates
- `hypr-user.conf` — custom Hyprland rules, sensitivity, keyboard layout
- `binds-user.conf` — custom shortcuts *(add `# desc: [My] ...` to appear in `Super + /`!)*
- `autostart-user.conf` — personal startup applications
- `waybar-user.css` — custom Waybar CSS overrides

---

## 🛠️ `vitrum` CLI Reference

```bash
vitrum update [--with-pkgs]                        # Safe self-update preserving user overrides
vitrum theme [name|list|menu]                      # Visual Theme Gallery or instant switch
vitrum wallpaper [menu|next|prev|set|dynamic]      # Wallpapers & Matugen dynamic glass
vitrum perf [ultra-glass|glass|balanced|eco|toggle]# 4-tier live GPU/visual switcher
vitrum bar [floating|slim|bottom|toggle]           # 3 live Waybar layouts
vitrum control / vitrum spotlight / vitrum welcome # Control Center, Spotlight, Welcome Card
vitrum wifi / vitrum bluetooth / vitrum audio      # Zero-RAM Wi-Fi, BT & PipeWire pickers
vitrum nightlight / vitrum caffeine / vitrum zen   # Eye-Care 4200K, Keep-Awake, Zen Focus
vitrum record / vitrum layout / vitrum quake       # MP4 Recorder, Dwindle/Master, Quake Term
vitrum doctor                                      # Live RAM footprint, CPU & GPU diagnostics
vitrum backup / vitrum restore [backup-dir]        # Config snapshots & 1-command rollback
vitrum reload / vitrum uninstall                   # Hot-reload UI or clean uninstall
```

---

<details>
<summary><b>📋 All Fresh-Arch Auto-Fixes Included Out of the Box</b></summary>

- **GPU Auto-Configuration**: Automatically installs & configures **NVIDIA** (`nvidia-utils`, `egl-wayland`, `libva-nvidia-driver`, `/etc/modprobe.d/nvidia-vitrum.conf` with `modeset=1 fbdev=1`, GBM env vars), **AMD** (`mesa`, `vulkan-radeon`, `libva-mesa-driver`), **Intel** (`mesa`, `vulkan-intel`, `intel-media-driver`), or **VM** software-safe cursors.
- **Arch Kernel Low-Latency + ZRAM + BBR**: Configures `zstd` compressed ZRAM swap (up to 4 GB) paired with Arch Wiki optimal VM sysctl parameters (`vm.swappiness=180`, `vm.page-cluster=0`, `fs.inotify.max_user_watches=524288`), TCP **BBR** congestion control, and weekly SSD `fstrim.timer`.
- **Retina Font Rendering**: Deploys `~/.config/fontconfig/fonts.conf` with slight hinting, RGB subpixel antialiasing, LCD filtering, and Inter + JetBrainsMono Nerd Font defaults.
- **Laptop & Audio Ready**: Adds your user to `video` & `input` groups for rootless `brightnessctl`, enables PipeWire + WirePlumber user services, NetworkManager, Bluetooth, XDG user directories, and `hypridle` dim → lock → DPMS → suspend power saving.
- **Zero-Bloat Login Manager**: Configures `greetd + tuigreet` (~2 MB RAM) with Vitrum OS styling unless another display manager (`sddm`/`gdm`/`lightdm`/`ly`) is already enabled.

</details>

<details>
<summary><b>⚙️ Full Installer Options & Verification Suite</b></summary>

```bash
./install.sh --theme <name>   # Choose starting theme (default: liquid-glass)
./install.sh --perf <tier>    # ultra-glass | glass | balanced | eco (default: glass)
./install.sh --4k             # Render all 16 wallpapers in 3840x2160 4K
./install.sh --minimal        # Core packages only (skip extras like firefox/thunar/yazi/btop)
./install.sh --no-greeter     # Keep TTY login (skip greetd + tuigreet)
./install.sh --no-zram        # Skip ZRAM swap setup
./install.sh --no-tune        # Skip kernel sysctl BBR/VM tuning
./install.sh --dry-run        # Preview every step without touching your system
./install.sh --yes            # Unattended non-interactive install

# Run the built-in 82-check automated verification suite anytime:
./tests/verify.sh
```

</details>

---

## 📄 License

Released under the [MIT License](LICENSE) · Maintained by [@ragibcs](https://github.com/ragibcs).
