-- Vitrum — Wayland & Toolkit Environment Variables

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Prefer native Wayland backends (zero XWayland overhead where supported)
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Cursor & Scaling
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Safely prepend Vitrum CLI & helper paths without clobbering system PATH
local home = os.getenv("HOME") or ""
local current_path = os.getenv("PATH") or "/usr/local/sbin:/usr/local/bin:/usr/bin"
if home ~= "" then
    local local_bin = home .. "/.local/bin"
    local repo_scripts = home .. "/.local/share/vitrum/repo/scripts"
    local new_path = current_path
    if not string.find(new_path, repo_scripts, 1, true) then
        new_path = repo_scripts .. ":" .. new_path
    end
    if not string.find(new_path, local_bin, 1, true) then
        new_path = local_bin .. ":" .. new_path
    end
    hl.env("PATH", new_path)
end
