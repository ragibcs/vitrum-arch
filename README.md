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
  <a href="https://hypr.land/"><img src="https://img.shields.io/badge/Hyprland-0.57+-58E1FF?style=for-the-badge&logo=hyprland&logoColor=0b1120" alt="Hyprland"/></a>
  <img src="https://img.shields.io/badge/Idle_RAM-~100--135_MB-34D399?style=for-the-badge" alt="Idle RAM"/>
  <img src="https://img.shields.io/badge/Themes-15_Liquid_Glass-A78BFA?style=for-the-badge" alt="15 Themes"/>
  <img src="https://img.shields.io/badge/Wallpapers-30_Local-F472B6?style=for-the-badge" alt="30 Wallpapers"/>
  <img src="https://img.shields.io/badge/AUR_Required-Zero-60A5FA?style=for-the-badge" alt="Zero AUR"/>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-FBBF24?style=for-the-badge" alt="MIT License"/></a>
</p>

[Showcase Video](#-showcase-video--visuals) · [Quick Install](#-one-command-fresh-arch-install) · [Speed & RAM](#-why-vitrum-beats-heavy-dotfile-suites) · [15 Themes](#-15-modern-themes--30-wallpapers) · [Shortcuts](#-hyde-familiar--next-gen-shortcuts) · [Safe Updates](#-safe-one-command-updates) · [CLI](#-vitrum-cli-reference)

</div>

---

## 🎬 Showcase Video & Visuals

<div align="center">
  <img src="assets/showcase/vitrum-showcase.gif" alt="Vitrum OS — 15 Liquid Glass Themes, Features & Performance Showcase" width="100%"/>
  <br/>
  <sub>
    <b>Touring all 15 Liquid Glass themes, built-in zero-bloat controls, and speed/RAM benchmarks</b> ·
    <a href="assets/showcase/vitrum-showcase.mp4"><b>▶ Watch / Download Full 720p 30fps MP4 Video</b></a>
  </sub>
</div>

---

## ⚡ One-Command Fresh Arch Install

Run this **single command** on a brand-new Arch Linux install as your **normal user** *(do NOT run as root — `sudo` will be prompted once)*:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/ragibcs/vitrum-arch/main/bootstrap.sh)
```

> **Everything is handled automatically from a barebones Arch install:** installs `git`, `pciutils`, `hyprland`, all UI/font packages from official Arch repos (zero slow AUR compilation!), auto-detects your GPU (NVIDIA DRM/GBM/modeset, AMD Vulkan/VAAPI, Intel iHD, or VM safe cursors), enables PipeWire + NetworkManager + Bluetooth + `zstd` ZRAM + kernel low-latency/BBR tuning + SSD `fstrim` + Retina `fontconfig`, downloads 30 HD wallpapers, configures the ~2 MB `greetd + tuigreet` Vitrum OS login screen, and backs up any existing configs.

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

<p align="center">
  <img src="assets/showcase/features-performance.png" alt="Vitrum OS Speed & Ultra-Low RAM Comparison" width="100%"/>
</p>

<p align="center">
  <img src="assets/showcase/features-overview.png" alt="Vitrum OS Built-In Features & Shortcuts Overview" width="100%"/>
</p>

| Metric / Feature | **Vitrum OS v2.3** | Heavy Hyprland Suites (HyDE, etc.) | Full DEs (GNOME / KDE) |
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

## 🎨 15 Modern Themes & 30 Wallpapers

Press **`Super + Shift + T`** to open the **Visual Theme Gallery** (live wallpaper thumbnail grid). Switching a theme atomically updates **Hyprland borders/blur/groupbars, Waybar specular glass pills, Rofi launcher, Foot 16-color ANSI palette, Mako notifications, Starship prompt, GTK/Qt dark/light mode, and Wallpaper** in **<0.4 seconds** — using pure Bash/AWK (zero Python runtime).

<p align="center">
  <img src="assets/showcase/themes-gallery.png" alt="Vitrum OS — All 15 Liquid Glass Themes Visual Gallery" width="100%"/>
</p>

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
| `alpine-ember` | **Alpine Ember** | Colorado dusk in warm amber & rose glass | ![#ffb483](https://img.shields.io/badge/-Amber_Dusk-ffb483?style=flat-square) ![#ff858c](https://img.shields.io/badge/-Rose-ff858c?style=flat-square) |
| `cloud-grove` | **Cloud Grove** | Mist and pine daylight theme with a pale sage desktop | ![#156559](https://img.shields.io/badge/-Pine-156559?style=flat-square) ![#396a86](https://img.shields.io/badge/-Mist_Blue-396a86?style=flat-square) |
| `pacific-silk` | **Pacific Silk** | Blue silk water with luminous pearl & peach highlights | ![#93d6ff](https://img.shields.io/badge/-Silk_Blue-93d6ff?style=flat-square) ![#ffcbac](https://img.shields.io/badge/-Pearl-ffcbac?style=flat-square) |

- **30 Curated HD/4K Wallpapers** ([assets/wallpapers/collection.tsv](assets/wallpapers/collection.tsv)) — downloaded once on install and cached locally (1920×1080 by default, or 4K with `--4k`) for instant offline switching.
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
| `Super + Shift + T` / `Super + Shift + W` | **Visual Theme Gallery (15)** / **Wallpaper Gallery (30+)** |
| `Super + Alt + Left / Right` | Previous / Next Wallpaper *(smooth `awww` transition)* |
| `Super + Alt + Up / Down` | Cycle **3 Status Bar Layouts** (`Floating Pills` ↔ `Slim Ribbon` ↔ `Bottom Bar`) |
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
- `monitors.lua` — monitor resolutions, positions & refresh rates
- `hypr-user.lua` — custom Hyprland rules, sensitivity, keyboard layout
- `binds-user.lua` — custom shortcuts *(add `desc = "[My] ..."` to appear in `Super + /`!)*
- `autostart-user.lua` — personal startup applications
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
vitrum doctor                                      # Live RAM, CPU, GPU & battery diagnostics
vitrum power-tune [status|apply|--restore]         # Optional zero-visual-loss laptop battery optimizer
vitrum backup / vitrum restore [backup-dir]        # Config snapshots & 1-command rollback
vitrum reload / vitrum uninstall                   # Hot-reload UI or clean uninstall
```

---

<details>
<summary><b>📋 All Fresh-Arch Auto-Fixes Included Out of the Box</b></summary>

- **GPU Auto-Configuration**: Automatically installs & configures **NVIDIA** (`nvidia-utils`, `egl-wayland`, `libva-nvidia-driver`, `/etc/modprobe.d/nvidia-vitrum.conf` with `modeset=1 fbdev=1`, GBM env vars), **AMD** (`mesa`, `vulkan-radeon`, `libva-mesa-driver`), **Intel** (`mesa`, `vulkan-intel`, `intel-media-driver`), or **VM** software-safe cursors.
- **Arch Kernel Low-Latency + ZRAM + BBR**: Configures `zstd` compressed ZRAM swap (up to 4 GB) paired with Arch Wiki optimal VM sysctl parameters (`vm.swappiness=180`, `vm.page-cluster=0`, `fs.inotify.max_user_watches=524288`), TCP **BBR** congestion control, and weekly SSD `fstrim.timer`.
- **Retina Font Rendering**: Deploys `~/.config/fontconfig/fonts.conf` with slight hinting, RGB subpixel antialiasing, LCD filtering, and Inter + JetBrainsMono Nerd Font defaults.
- **Laptop & Audio Ready**: Adds your user to `video` & `input` groups for rootless `brightnessctl` (with a 5% minimum brightness floor), enables PipeWire + WirePlumber user services, NetworkManager, Bluetooth, XDG user directories, and `hypridle` dim → lock → DPMS → suspend power saving.
- **Optional Laptop Battery Optimizer (`vitrum power-tune`)**: On laptops, check battery health and power use with `vitrum power-tune status`. Run `sudo vitrum power-tune apply` (or let `install.sh` configure it unless `--no-tune` is set) to enable TLP, Intel `thermald`, PCIe runtime power management and low wakeup sysctls. The profile keeps mounted HDDs spinning and audio power saving off to avoid disk delays and sound interruptions. Roll back with `sudo vitrum power-tune --restore`.
- **Low-memory guard**: Vitrum enables `earlyoom` alongside zram. It acts only when both available RAM and free swap are nearly exhausted, reducing the chance that one runaway app freezes the whole desktop. Its service restarts automatically if it exits, and `vitrum doctor` reports its status. Closing a memory-hungry app can lose unsaved work; the guard does not fix CPU hardware faults or overheating.
- **Zero-Bloat Login Manager**: Configures `greetd + tuigreet` (~2 MB RAM) with Vitrum OS styling unless another display manager (`sddm`/`gdm`/`lightdm`/`ly`) is already enabled.

</details>

<details>
<summary><b>⚙️ Full Installer Options & Verification Suite</b></summary>

```bash
./install.sh --theme <name>   # Choose starting theme (default: liquid-glass)
./install.sh --perf <tier>    # ultra-glass | glass | balanced | eco (default: glass)
./install.sh --4k             # Cache the wallpaper collection in 3840x2160 4K
./install.sh --minimal        # Core packages only (skip extras like firefox/yazi/fastfetch)
./install.sh --no-greeter     # Keep TTY login (skip greetd + tuigreet)
./install.sh --no-zram        # Skip ZRAM swap setup
./install.sh --no-tune        # Skip kernel sysctl BBR/VM tuning
./install.sh --dry-run        # Preview every step without touching your system
./install.sh --yes            # Unattended non-interactive install

# Run the built-in 125-check automated verification suite anytime:
./tests/verify.sh
```

</details>

---

## 📄 License

Released under the [MIT License](LICENSE) · Maintained by [@ragibcs](https://github.com/ragibcs).

## Vitrum boot and login on Arch

For an Arch PC with SDDM 6, a separate mounted `/boot`, Secure Boot disabled,
and the stock single-image `linux.preset` targeting
`/boot/EFI/Linux/arch-linux.efi`, preview the Twilight Lake greeter as
your regular user. Close the preview before installing.

```bash
./setup-boot.sh --preview
sudo ./setup-boot.sh
```

This uses rsvg-convert, ffmpeg, binutils and mkinitcpio. It replaces the Arch
bitmap in the unified kernel image and selects Vitrum for SDDM on the next
boot. The login and lock screens share the Twilight Lake artwork across desktop themes.
Press Super + L to lock. The lock screen uses a local image and keeps window
contents and media titles private. Select the account name at login to switch
users, or choose a session at the bottom left.

Running the installer again refreshes the artwork. It preserves the initial
backup and saves the previous Vitrum appearance under a separate
`previous.*` directory in `/var/backups/vitrum-boot`.

The installer stages a new image and compares its embedded command line
and splash before replacing the active image. The original image, kernel
and preset are saved in `/var/backups/vitrum-boot`. Before a kernel update,
run `sudo ./setup-boot.sh --restore` to undo the change. After a kernel
update, remove the Vitrum SDDM selection in `/etc/sddm.conf.d/99-vitrum.conf`,
revert the splash path in `/etc/mkinitcpio.d/linux.preset` to
`/usr/share/systemd/bootctl/splash-arch.bmp` and rebuild with
`sudo mkinitcpio -p linux` to keep the current kernel.

On the Acer Aspire A315-58 with GRUB and a working Vitrum UKI, run
`sudo ./brand-boot.sh` to add a Vitrum graphical recovery menu, hide the
menu during normal boot with a one-second timeout, and rebuild the UKI
with quiet boot arguments.
The script verifies the staged UKI and GRUB configuration before replacing
the active files. It stores the previous UKI, GRUB configuration and kernel
command line in `/var/backups/vitrum-grub-brand`. Run
`sudo ./brand-boot.sh --restore` before a kernel update if you need to
restore that boot path. The Acer firmware logo appears before GRUB starts
and cannot be replaced by this OS theme. Critical boot errors may still
show text so the machine remains diagnosable.

For a graphical boot transition through the kernel startup, install Plymouth
and the Vitrum theme:

```bash
sudo pacman -S --needed plymouth
sudo ./setup-plymouth.sh
```

The script stages and verifies a new UKI with the Plymouth hook before
installing it. It saves the previous UKI and hook configuration in
`/var/backups/vitrum-plymouth`. Run `sudo ./setup-plymouth.sh --restore`
before a kernel update if this splash setup needs to be undone.

### Waybar and wallpaper gallery

The top bar shows CPU and RAM usage every ten seconds. Click either reading to open btop.

The [wallpaper collection](assets/wallpapers/collection.tsv) lists the Wallhaven source page for each image. Artwork belongs to the respective creators. The installer downloads JPEG or PNG originals and caches 1920×1080 JPEGs locally. Run `scripts/helpers/render-wallpapers.sh` to retry missing downloads. Use Super + Shift + W to browse offline.

### Acer Aspire A315-58 boot recovery

This laptop uses the Arch Linux unified kernel image on a separate EFI partition.
The original udev initramfs deferred TPM setup until after the initrd phase.
The machine-specific `repair-boot.sh` switches the stock hooks to systemd
and sd-vconsole, preserving the kernel, command line and Vitrum splash.
The change takes effect on the next boot. Run `vitrum doctor` after restarting.
For details, use `journalctl -b -u systemd-tpm2-setup-early.service`.

The previous bootable image is at `/boot/EFI/Vitrum/previous.efi`.
If needed, from the GRUB command line on this laptop run

```grub
search --file --set=root /EFI/Vitrum/previous.efi
chainloader /EFI/Vitrum/previous.efi
boot
```

Before any subsequent kernel or mkinitcpio configuration changes,
`sudo ./repair-boot.sh --restore` restores the previous image and hook
configuration from `/var/backups/vitrum-initrd`. Do not restore a stale image
after a kernel update. Rebuild with the current kernel instead.
