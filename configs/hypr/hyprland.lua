-- ===========================================================================
-- Vitrum — Hyprland Entrypoint (Hyprland 0.57+ Native Lua Config)
-- Managed core lives in ~/.config/hypr/core/
-- Your personal edits belong in ~/.config/vitrum/user/ (preserved on updates!)
-- ===========================================================================

local home = os.getenv("HOME") or ""
local config_home = os.getenv("XDG_CONFIG_HOME") or (home .. "/.config")

local function load_if_exists(path)
    local f = io.open(path, "r")
    if f then
        f:close()
        dofile(path)
    end
end

-- Default monitor fallback (override per-monitor in ~/.config/vitrum/user/monitors.lua)
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
load_if_exists(config_home .. "/vitrum/user/monitors.lua")

-- Core Environment & Auto-detected GPU settings
load_if_exists(config_home .. "/hypr/core/env.lua")
load_if_exists(config_home .. "/hypr/gpu.lua")

-- Core Behavior, Input, Layout, Animations & Rules
load_if_exists(config_home .. "/hypr/core/input.lua")
load_if_exists(config_home .. "/hypr/core/layout.lua")
load_if_exists(config_home .. "/hypr/core/animations.lua")
load_if_exists(config_home .. "/hypr/core/rules.lua")

-- Active Theme (generated atomically by `vitrum theme <name>`)
load_if_exists(config_home .. "/hypr/theme.lua")

-- Shortcuts & Daemons
load_if_exists(config_home .. "/hypr/core/keybinds.lua")
load_if_exists(config_home .. "/hypr/core/autostart.lua")

-- Safe User Overrides (never touched by `vitrum update`)
load_if_exists(config_home .. "/vitrum/user/hypr-user.lua")
load_if_exists(config_home .. "/vitrum/user/binds-user.lua")
load_if_exists(config_home .. "/vitrum/user/autostart-user.lua")
