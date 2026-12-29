# Vitrum Keybindings Reference

Press **`Super + /`** anytime inside Hyprland to open the live, searchable keybinding cheatsheet (automatically includes your custom shortcuts in `~/.config/vitrum/user/binds-user.conf` tagged with `# desc: ...`).

## Applications

| Shortcut | Action |
|---|---|
| `Super + Return` or `Super + T` | Open Terminal (`footclient`) |
| `Super + Shift + Return` | Open Floating Terminal |
| `Super + Space` or `Super + A` | App Launcher (Rofi Liquid Glass with Apps/Run/Windows tabs) |
| `Super + Shift + Space` | Window Switcher Overview |
| `Super + E` | GUI File Manager (`thunar`) |
| `Super + Shift + E` | Fast TUI File Manager (`yazi`) |
| `Super + B` | Default Web Browser |
| `Super + Escape` | System Resource Monitor (`btop`) |

## Rich UI/UX, Control Center, Themes & System (0 MB Idle RAM)

| Shortcut | Action |
|---|---|
| `Super + D` | **Liquid Glass Control Center** (Wi-Fi, Bluetooth, Night Light, Themes, Bar, Perf) |
| `Super + Shift + T` | **Visual Theme Gallery** (12 Modern Liquid Glass Themes with previews) |
| `Super + W` | Visual Wallpaper Picker Grid |
| `Super + Shift + W` | Cycle Next Wallpaper |
| `Super + Alt + W` | Generate Dynamic Liquid Glass Theme from Wallpaper (`matugen`) |
| `Super + Shift + P` | Cycle 4 Performance Tiers (`Ultra-Glass` → `Glass` → `Balanced` → `Eco/Game`) |
| `Super + Alt + B` | Cycle 3 Status Bar Layouts (`Floating` → `Slim` → `Bottom Dock`) |
| `Super + Alt + N` | Toggle Night Light Eye-Care Filter (`hyprsunset` 4200K) |
| `Super + C` | Clipboard History (`cliphist`) |
| `Super + .` | Emoji & Symbol Picker |
| `Super + /` | Searchable Keybinds Cheatsheet |
| `Super + Shift + C` | Screen Color Picker (`hyprpicker`) |
| `Super + L` | Liquid Glass Lock Screen (`hyprlock`) |
| `Super + BackSpace` or `Super + X` | Horizontal Glass Power Menu |
| `Super + Shift + B` | Hide / Show Status Bar (Waybar) |
| `Super + N` / `Super + Shift + N` | Dismiss Notifications / Toggle Do Not Disturb |
| `Super + Shift + R` | Hot-Reload Hyprland, Waybar & Mako |
| `Super + Shift + U` | Run `vitrum update` in Floating Terminal |

## Screenshots

| Shortcut | Action |
|---|---|
| `Print` or `Super + Shift + S` | Region Screenshot → Annotate (`satty`) & Copy |
| `Shift + Print` | Fullscreen Screenshot → Save & Copy |
| `Alt + Print` | Active Window Screenshot → Save & Copy |

## Window & Workspace Management

| Shortcut | Action |
|---|---|
| `Super + Q` or `Alt + F4` | Close Active Window |
| `Super + F` / `Super + Shift + F` | True Fullscreen / Maximize (Keep Bar) |
| `Super + V` / `Super + Shift + V` | Toggle Floating / Center Floating Window |
| `Super + P` / `Super + G` | Pseudo-Tile / Toggle Split Orientation |
| `Super + O` | Pin Floating Window Across Workspaces |
| `Super + Arrows` (or `Super + Alt + H/J/K/L`) | Move Focus |
| `Super + Shift + Arrows` (or `H/J/K/L`) | Move / Swap Window |
| `Super + Ctrl + Arrows` (or `H/J/K/L`) | Smooth Resize Window |
| `Alt + Tab` / `Alt + Shift + Tab` | Cycle Windows |
| `Super + 1..9, 0` | Switch Workspace 1..10 |
| `Super + Shift + 1..9, 0` | Move Window to Workspace 1..10 |
| `Super + S` / `Super + Alt + S` | Toggle Scratchpad / Send Window to Scratchpad |
| `Super + Tab` / `Super + Mouse Scroll` | Next / Previous Workspace |
| `Super + Left/Right Mouse Drag` | Move / Resize Window |

## Hardware Media & OSD

| Key | Action |
|---|---|
| `Volume Up / Down / Mute` | PipeWire Volume + Mako Progress OSD |
| `Mic Mute` | Toggle Microphone Mute + OSD |
| `Brightness Up / Down` | Backlight Control + Mako Progress OSD |
| `Media Play/Pause / Next / Prev` | `playerctl` Media Control (plus live MPRIS Waybar pill) |
