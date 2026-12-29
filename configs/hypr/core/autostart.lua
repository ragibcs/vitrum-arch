-- Vitrum — Ultra-Light Autostart Daemons (~100-135 MB Total Idle RAM!)
-- Notice: Zero Python/GTK tray bloat (nm-applet & blueman-applet replaced by
-- 0 MB idle on-demand Liquid Glass Rofi menus in Control Center / Waybar!).

local home = os.getenv("HOME") or ""
local scripts = home .. "/.local/share/vitrum/repo/scripts"

hl.on("hyprland.start", function()
    -- Start the agent only after its service has the compositor environment.
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprpolkitagent || /usr/lib/hyprpolkitagent")

    -- Foot terminal server (instant <15ms terminal spawns at ~6 MB RAM)
    hl.exec_cmd("foot --server")

    -- Wallpaper daemon (awww / swww / hyprpaper unified restore)
    hl.exec_cmd(scripts .. "/helpers/wallpaper.sh restore")

    -- Liquid Glass Status Bar & Ultra-Light C Notifications (~16 MB + ~3 MB)
    -- Clear stale indicators before Waybar reads them.
    hl.exec_cmd("sh -c 'mkdir -p ~/.local/state/vitrum && printf \"off\\n\" > ~/.local/state/vitrum/zen_mode && printf \"off\\n\" > ~/.local/state/vitrum/caffeine && rm -f ~/.cache/vitrum/recorder.pid'; exec waybar")
    hl.exec_cmd("mako")

    -- Battery & OLED-friendly Idle Manager (~4 MB)
    hl.exec_cmd("hypridle")

    -- Event-driven clipboard history watcher (0% idle CPU)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Restore saved performance tier & night-light state (instant one-shot, 0 MB idle)
    hl.exec_cmd(scripts .. "/helpers/perf-mode.sh restore")
    hl.exec_cmd(scripts .. "/helpers/nightlight.sh restore")

    -- First-boot luxury welcome card (runs once only)
    hl.exec_cmd(scripts .. "/helpers/welcome.sh --first-boot")
end)
