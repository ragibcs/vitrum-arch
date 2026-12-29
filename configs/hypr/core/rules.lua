-- Vitrum — Modern Hyprland Window & Layer Rules (Hyprland 0.57+ Lua Syntax)

-- ---------------------------------------------------------------------------
-- Liquid Glass Layer Blur Rules (Waybar, Rofi, Mako, Logout/OSD)
-- ---------------------------------------------------------------------------
hl.layer_rule({
    name         = "vitrum-blur-waybar",
    match        = { namespace = "^(waybar|panel|dock)$" },
    blur         = true,
    ignore_alpha = 0.25,
})

hl.layer_rule({
    name         = "vitrum-blur-rofi",
    match        = { namespace = "^(rofi)$" },
    blur         = true,
    ignore_alpha = 0.20,
    dim_around   = true,
})

hl.layer_rule({
    name         = "vitrum-blur-mako",
    match        = { namespace = "^(notifications)$" },
    blur         = true,
    ignore_alpha = 0.20,
})

-- ---------------------------------------------------------------------------
-- Utility & Dialog Floating Windows
-- ---------------------------------------------------------------------------
hl.window_rule({
    name   = "vitrum-float-utils",
    match  = { class = "^(org\\.pulseaudio\\.pavucontrol|blueman-manager|nm-connection-editor|nwg-look|qt5ct|qt6ct|kvantummanager|hyprland-share-picker)$" },
    float  = true,
    center = true,
    size   = "860 580",
})

hl.window_rule({
    name   = "vitrum-float-vitrum-term",
    match  = { class = "^(vitrum-float)$" },
    float  = true,
    center = true,
    size   = "960 620",
})

hl.window_rule({
    name      = "vitrum-quake-terminal",
    match     = { class = "^(vitrum-quake)$" },
    float     = true,
    workspace = "special:quake silent",
    size      = "76% 52%",
    move      = "12% 6%",
})

hl.window_rule({
    name   = "vitrum-float-file-dialogs",
    match  = { title = "^(Open File|Save File|Choose Files|File Operation Progress|Confirm to replace files|Rename.*)$" },
    float  = true,
    center = true,
})

hl.window_rule({
    name   = "vitrum-float-media-tools",
    match  = { class = "^(imv|com\\.gabm\\.satty)$" },
    float  = true,
    center = true,
})

hl.window_rule({
    name              = "vitrum-pip",
    match             = { title = "^(Picture-in-Picture)$" },
    float             = true,
    pin               = true,
    keep_aspect_ratio = true,
})

-- Keep large application surfaces opaque for clarity & lower GPU composition cost
hl.window_rule({
    name   = "vitrum-opaque-apps",
    match  = { class = "^(mpv|vlc|imv|gimp|blender|firefox|thunar)$" },
    opaque = true,
})

-- Prevent idle suspend while watching fullscreen video or gaming
hl.window_rule({
    name         = "vitrum-inhibit-fullscreen",
    match        = { fullscreen = true },
    idle_inhibit = "fullscreen",
})
